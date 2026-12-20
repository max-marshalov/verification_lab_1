class table_sequencer extends uvm_sequencer#(table_item);
  `uvm_component_utils(table_sequencer)
  function new(string n, uvm_component p); super.new(n,p); endfunction
endclass
