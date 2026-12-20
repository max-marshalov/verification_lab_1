class table_monitor extends uvm_monitor;
  `uvm_component_utils(table_monitor)
  virtual table_if v;
  uvm_analysis_port#(table_event) ap;
  bit stalled, in_reset; bit [135:0] previous;
  int stall_cycles;
  int cycle_no, last_read_cycle, last_read_port;
  bit [63:0] last_read_addr;
  covergroup protocol_cg with function sample(int bcnt, bit last, int stalls, int port_kind);
    option.per_instance=1;
    final_bcnt: coverpoint bcnt iff (port_kind==0 && last) {
      bins byte_counts[] = {7,15,23,31,39,47,55,63};
    }
    input_stalls: coverpoint stalls iff (port_kind==0) { bins none={0}; bins short_wait={[1:3]}; bins long_wait={[4:$]}; }
    read_port: coverpoint port_kind iff (port_kind!=0) { bins encode={1}; bins decode={2}; }
  endgroup
  covergroup read_cg with function sample(int direction, int gap, int port_change);
    option.per_instance=1;
    address_order: coverpoint direction { bins lower={0}; bins same={1}; bins higher={2}; }
    completion_gap: coverpoint gap { bins short_gap={[1:5]}; bins medium_gap={[6:10]}; bins long_gap={[11:$]}; }
    port_transition: coverpoint port_change { bins same_port={0}; bins switched={1}; }
  endgroup
  covergroup reset_cg with function sample(int state, bit software);
    option.per_instance=1;
    phase: coverpoint state { bins clear={0}; bins idle={1}; bins input_data={2}; bins heap={3}; bins build={4}; bins codes={5}; bins done={6}; }
    kind: coverpoint software { bins hardware={0}; bins software_reset={1}; }
  endgroup
  function new(string n, uvm_component p); super.new(n,p); ap=new("ap",this); protocol_cg=new; reset_cg=new; read_cg=new; endfunction
  function void observe_read(int port_id, bit [63:0] addr);
    if (last_read_port!=0)
      read_cg.sample(addr<last_read_addr ? 0 : addr==last_read_addr ? 1 : 2,
                     cycle_no-last_read_cycle, int'(port_id!=last_read_port));
    last_read_port=port_id; last_read_addr=addr; last_read_cycle=cycle_no;
  endfunction
  function void build_phase(uvm_phase p);
    super.build_phase(p);
    if (!uvm_config_db#(virtual table_if)::get(this,"","vif",v)) `uvm_fatal("CONFIG","missing interface")
  endfunction
  task run_phase(uvm_phase p);
    table_event e;
    forever begin
      @(posedge v.clock);
      cycle_no++;
      if (v.reset || v.config_reset) begin
        if (!in_reset) begin
          reset_cg.sample(int'(v.debug_state),v.config_reset);
          e=table_event::type_id::create("reset"); e.kind=0; ap.write(e);
        end
        in_reset=1; stalled=0; stall_cycles=0; last_read_port=0;
      end else begin
        in_reset=0;
        if (stalled) begin
          if (!v.valid || {v.data,v.bcnt,v.cnt,v.last} != previous)
            `uvm_error("PROTOCOL",$sformatf("input changed while stalled at %0t",$time))
        end
        stalled=v.valid && !v.ready;
        if (stalled) stall_cycles++;
        previous={v.data,v.bcnt,v.cnt,v.last};
        if (v.valid && v.ready) begin
          protocol_cg.sample(int'(v.bcnt),v.last,stall_cycles,0); stall_cycles=0;
          e=table_event::type_id::create("beat"); e.kind=1; e.data=v.data;
          e.nbytes=(int'(v.bcnt)+1)/8; e.last=v.last; ap.write(e);
        end
        if (v.enc_valid && v.enc_ready) begin
          protocol_cg.sample(0,0,0,1);
          observe_read(1,v.enc_addr);
          e=table_event::type_id::create("enc"); e.kind=2; e.addr=v.enc_addr; e.data=v.enc_data; ap.write(e);
        end
        if (v.dec_valid && v.dec_ready) begin
          protocol_cg.sample(0,0,0,2);
          observe_read(2,v.dec_addr);
          e=table_event::type_id::create("dec"); e.kind=3; e.addr=v.dec_addr; e.data=v.dec_data; ap.write(e);
        end
      end
    end
  endtask
endclass
