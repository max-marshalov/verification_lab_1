class table_agent extends uvm_agent;
  `uvm_component_utils(table_agent)
  table_driver driver; table_monitor monitor; table_sequencer sequencer;
  function new(string n, uvm_component p); super.new(n,p); endfunction
  function void build_phase(uvm_phase p);
    super.build_phase(p);
    driver=table_driver::type_id::create("driver",this);
    monitor=table_monitor::type_id::create("monitor",this);
    sequencer=table_sequencer::type_id::create("sequencer",this);
  endfunction
  function void connect_phase(uvm_phase p); driver.seq_item_port.connect(sequencer.seq_item_export); endfunction
endclass
