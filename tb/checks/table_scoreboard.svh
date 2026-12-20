class table_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(table_scoreboard)
  uvm_analysis_imp#(table_event,table_scoreboard) analysis_export;
  virtual table_if v;
  table_model model;
  bit expect_tables=1;
  int checks, mismatches, packets;
  covergroup training_cg with function sample(int num_symbols, int packet_len, bit has_zero, bit has_ff);
    option.per_instance=1;
    alphabet: coverpoint num_symbols { bins one={1}; bins two={2}; bins few={[3:7]}; bins many={[8:256]}; }
    size: coverpoint packet_len { bins one={1}; bins partial={[2:7]}; bins full={8}; bins multi={[9:4096]}; }
    zero: coverpoint has_zero;
    ff: coverpoint has_ff;
  endgroup

  function new(string n, uvm_component p);
    super.new(n,p);
    analysis_export=new("analysis_export",this);
    training_cg=new;
    model=new;
  endfunction
  function void build_phase(uvm_phase p);
    super.build_phase(p);
    if (!uvm_config_db#(virtual table_if)::get(this,"","vif",v)) `uvm_fatal("CONFIG","missing interface")
  endfunction
  function void write(table_event e);
    int idx;
    bit [63:0] expected;
    if (e.kind==0) begin
      model.reset();
    end else if (e.kind==1) begin
      model.add_beat(e.data,e.nbytes);
      if (e.last) begin
        if (!model.build_tree()) begin
          `uvm_error("MODEL","empty training packet")
          return;
        end
        packets++;
        training_cg.sample(model.symbols,model.packet_len,model.present[0],model.present[255]);
        `uvm_info("MODEL",$sformatf("packet=%0d bytes=%0d symbols=%0d expected_root=%0d",packets,model.packet_len,model.symbols,model.root),UVM_LOW)
      end
    end else begin
      idx=int'(e.addr/8); expected=0; checks++;
      if (checks==1 || e.kind==2 && idx==0) begin
        if (v.base_idx != model.root) begin
          mismatches++; `uvm_error("ROOT",$sformatf("t=%0t root expected=%0d actual=%0d",$time,model.root,v.base_idx))
        end
      end
      if (e.kind==2 && idx<256) begin
        expected=model.encode_word(idx);
      end else if (e.kind==3 && idx<511 && model.present[idx]) begin
        expected=model.decode_word(idx);
      end else begin `uvm_error("MONITOR",$sformatf("invalid table read idx=%0d",idx)) return; end
      if (e.data !== expected) begin
        mismatches++;
        `uvm_error("MISMATCH",$sformatf("t=%0t table=%s index=%0d addr=0x%0h expected=0x%016h actual=0x%016h",$time,e.kind==2?"encode":"decode",idx,e.addr,expected,e.data))
      end
    end
  endfunction
  function void report_phase(uvm_phase p);
    `uvm_info("RESULT",$sformatf("packets=%0d table_checks=%0d mismatches=%0d",packets,checks,mismatches),UVM_NONE)
    if (expect_tables && (packets==0 || checks==0))
      `uvm_error("INCOMPLETE","no complete packet or table reads observed")
  endfunction
endclass
