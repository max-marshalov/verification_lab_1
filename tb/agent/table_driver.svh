class table_driver extends uvm_driver#(table_item);
  `uvm_component_utils(table_driver)
  virtual table_if v;
  bit saw_busy;
  function new(string n, uvm_component p); super.new(n,p); endfunction
  function void build_phase(uvm_phase p);
    super.build_phase(p);
    if (!uvm_config_db#(virtual table_if)::get(this,"","vif",v)) `uvm_fatal("CONFIG","missing interface")
  endfunction
  task wait_ready();
    for (int t=0;t<5000;t++) begin
      @(negedge v.clock);
      if (!v.busy) return;
    end
    `uvm_error("TIMEOUT", $sformatf("reset busy timeout at %0t",$time))
  endtask
  task reset_dut(bit sw);
    @(negedge v.clock);
    v.valid=0; v.enc_valid=0; v.dec_valid=0;
    if (sw) v.config_reset=1; else v.reset=1;
    repeat (4) @(negedge v.clock);
    v.reset=0; v.config_reset=0;
    wait_ready();
  endtask
  task send_packet(table_item req, output bit completed);
    int pos, count, timeout;
    bit [63:0] word_data;
    pos=0; saw_busy=0; completed=0;
    while (pos < req.bytes.size()) begin
      if (pos>0) repeat ((pos/8)%3 + req.extra_input_cycles) @(negedge v.clock);
      count = ((req.bytes.size()-pos)>8) ? 8 : req.bytes.size()-pos;
      word_data=0;
      for (int i=0;i<count;i++) word_data[63-i*8 -: 8]=req.bytes[pos+i];
      @(negedge v.clock);
      v.valid=1; v.data=word_data; v.bcnt=count*8-1; v.cnt=count;
      v.last=(pos+count == req.bytes.size());
      timeout=0;
      do begin
        @(posedge v.clock);
        if (v.busy) saw_busy=1;
        if (++timeout>5000) begin
          `uvm_error("TIMEOUT",$sformatf("input handshake stalled pos=%0d busy=%0b ready=%0b at %0t",pos,v.busy,v.ready,$time))
          @(negedge v.clock); v.valid=0; return;
        end
      end while (!v.ready);
      pos+=count;
      @(negedge v.clock); v.valid=0;
    end
    for (int t=0;t<50000;t++) begin
      @(negedge v.clock);
      if (v.busy) saw_busy=1;
      if (saw_busy && !v.busy) begin completed=1; return; end
      // Diagnostic escape: state 6 is the RTL's completed state.  A broken
      // busy output would otherwise mask every table defect.  Reads after
      // this escape are explicitly labelled as diagnostic, not protocol PASS.
      if (saw_busy && v.debug_state == 3'h6) begin
        if (req.probe_kind == PROBE_TABLE)
          `uvm_warning("DIAGNOSTIC","table-only probe reads selected entries after internal completion; busy completion is tested separately")
        else begin
          `uvm_error("BUSY_STUCK",$sformatf("t=%0t internal state=6 (done) but busy=%0b",$time,v.busy))
          `uvm_warning("DIAGNOSTIC","reading tables after internal completion despite busy; public completion contract failed")
        end
        completed=1;
        return;
      end
    end
    `uvm_error("TIMEOUT",$sformatf("build did not finish busy=%0b saw_busy=%0b at %0t",v.busy,saw_busy,$time))
  endtask
  task read_word(bit dec, int idx, int extra_cycles);
    int timeout;
    repeat (extra_cycles) @(negedge v.clock);
    @(negedge v.clock);
    if (dec) begin v.dec_addr=idx*8; v.dec_valid=1; end
    else begin v.enc_addr=idx*8; v.enc_valid=1; end
    timeout=0;
    do begin
      @(posedge v.clock);
      if (++timeout>100) begin
        `uvm_error("TIMEOUT",$sformatf("%s read index %0d timed out at %0t",dec?"decode":"encode",idx,$time))
        break;
      end
    end while (dec ? !v.dec_ready : !v.enc_ready);
    @(negedge v.clock);
    v.dec_valid=0; v.enc_valid=0;
    // Slave returns to idle after completion; do not repeat a held request.
    @(negedge v.clock);
  endtask
  task check_reset(bit software);
    bit saw_busy;
    @(negedge v.clock);
    v.valid=0;
    if (software) v.config_reset=1; else v.reset=1;
    repeat (4) @(negedge v.clock);
    if (!v.busy) `uvm_error("RESET", "busy must be high during reset")
    v.reset=0; v.config_reset=0; saw_busy=0;
    for (int t=0;t<1000;t++) begin
      @(negedge v.clock);
      if (v.busy) saw_busy=1;
      if (saw_busy && !v.busy) begin
        if (!v.ready) `uvm_error("RESET", "input not ready after reset")
        `uvm_info("RESET",$sformatf("%s reset: busy asserted and cleared; input ready", software ? "software" : "hardware"),UVM_LOW)
        return;
      end
    end
    `uvm_error("RESET",$sformatf("%s reset did not complete",software ? "software" : "hardware"))
  endtask
  task interrupt_reset(int target_state, bit software);
    bit reached;
    @(negedge v.clock);
    v.data=64'h0102030401020304; v.bcnt=63; v.cnt=8;
    v.last=(target_state!=2); v.valid=1;
    for (int t=0;t<1000;t++) begin
      @(posedge v.clock);
      if (v.ready) begin reached=1; break; end
    end
    if (!reached) begin `uvm_error("RESET_TEST","input handshake timeout") return; end
    @(negedge v.clock); v.valid=0; reached=0;
    for (int t=0;t<5000;t++) begin
      if (v.debug_state==target_state) begin reached=1; break; end
      @(negedge v.clock);
    end
    if (!reached) begin `uvm_error("RESET_TEST",$sformatf("state %0d was not reached",target_state)) return; end
    `uvm_info("RESET_TEST",$sformatf("reset requested in state %0d",target_state),UVM_LOW)
    check_reset(software);
  endtask

  task check_busy_start();
    bit reached;
    @(negedge v.clock);
    v.data=64'h6100000000000000; v.bcnt=7; v.cnt=1; v.last=1; v.valid=1;
    for (int t=0;t<5000;t++) begin
      @(posedge v.clock);
      if (v.ready) begin reached=1; break; end
    end
    @(negedge v.clock); v.valid=0;
    if (!reached) begin
      `uvm_error("BUSY_START","input handshake timeout")
      check_reset(0);
      return;
    end
    reached=0;
    for (int t=0;t<1000;t++) begin
      if (v.busy) begin reached=1; break; end
      @(negedge v.clock);
    end
    if (!reached)
      `uvm_error("BUSY_START","busy was not asserted after the training packet")
    else
      `uvm_info("POSITIVE","busy asserted after the training packet",UVM_LOW)
    check_reset(0);
  endtask

  task check_input_backpressure();
    bit reached;
    @(negedge v.clock);
    v.data=64'h0001020304050607; v.bcnt=63; v.cnt=8; v.last=0; v.valid=1;
    for (int t=0;t<5000;t++) begin
      @(posedge v.clock);
      if (v.ready) begin reached=1; break; end
    end
    @(negedge v.clock);
    if (!reached) begin
      v.valid=0;
      `uvm_error("BACKPRESSURE","first input handshake timeout")
      check_reset(0);
      return;
    end
    v.data=64'h08090a0b0c0d0e0f; v.bcnt=63; v.cnt=8; v.last=1; v.valid=1;
    if (v.ready)
      `uvm_error("BACKPRESSURE","ready stayed high while the input buffer was occupied")
    for (int t=0;t<2;t++) begin
      @(posedge v.clock);
      if (v.ready)
        `uvm_error("BACKPRESSURE","second beat was accepted while the input buffer was occupied")
    end
    if (!v.ready)
      `uvm_info("POSITIVE","ready held low and the second beat remained pending",UVM_LOW)
    check_reset(0);
  endtask

  task run_phase(uvm_phase p);
    bit seen[256];
    bit completed;
    int unique_count, read_gap;
    v.reset=0; v.config_reset=0; v.valid=0; v.enc_valid=0; v.dec_valid=0;
    forever begin
      seq_item_port.get_next_item(req);
      if (req.reset_only) begin
        if (req.interrupt_state >= 0)
          interrupt_reset(req.interrupt_state,req.software_reset);
        else
          check_reset(req.software_reset);
        seq_item_port.item_done();
        continue;
      end
      if (req.probe_kind == PROBE_TABLE) begin
        reset_dut(req.software_reset);
        send_packet(req,completed);
        if (completed) begin
          foreach (req.enc_indices[i]) read_word(0,req.enc_indices[i],req.extra_read_cycles);
          foreach (req.dec_indices[i]) read_word(1,req.dec_indices[i],req.extra_read_cycles);
        end
        check_reset(0);
        seq_item_port.item_done();
        continue;
      end
      if (req.probe_kind != PROBE_NONE) begin
        reset_dut(req.software_reset);
        if (req.probe_kind == PROBE_BUSY)
          check_busy_start();
        else
          check_input_backpressure();
        seq_item_port.item_done();
        continue;
      end
      read_gap=req.extra_read_cycles;
      reset_dut(req.software_reset);
      send_packet(req,completed);
      if (!completed) begin seq_item_port.item_done(); continue; end
      for (int i=0;i<256;i++) seen[i]=0;
      foreach (req.bytes[i]) seen[req.bytes[i]]=1;
      unique_count=0;
      for (int i=0;i<256;i++) begin
        if (seen[i]) unique_count++;
      end
      if (req.read_order==READ_REVERSE) begin
        for (int i=unique_count-2;i>=0;i--) read_word(1,256+i,read_gap);
        for (int i=255;i>=0;i--) if (seen[i]) read_word(1,i,read_gap);
        for (int i=255;i>=0;i--) read_word(0,i,read_gap);
      end else if (req.read_order==READ_INTERLEAVED) begin
        for (int i=0;i<256;i++) begin
          read_word(0,i,read_gap);
          if (seen[i]) read_word(1,i,read_gap);
        end
        for (int i=0;i<unique_count-1;i++) read_word(1,256+i,read_gap);
        read_word(0,0,read_gap); read_word(0,0,read_gap);
      end else begin
        for (int i=0;i<256;i++) read_word(0,i,read_gap);
        for (int i=0;i<256;i++) if (seen[i]) read_word(1,i,read_gap);
        for (int i=0;i<unique_count-1;i++) read_word(1,256+i,read_gap);
      end
      seq_item_port.item_done();
    end
  endtask
endclass
