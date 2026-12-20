typedef enum {READ_FORWARD, READ_REVERSE, READ_INTERLEAVED} table_read_order;
typedef enum {PROBE_NONE, PROBE_BUSY, PROBE_BACKPRESSURE, PROBE_TABLE} table_probe_kind;

class table_item extends uvm_sequence_item;
  `uvm_object_utils(table_item)
  byte unsigned bytes[$];
  bit software_reset;
  bit reset_only;
  table_probe_kind probe_kind = PROBE_NONE;
  int enc_indices[$], dec_indices[$];
  int interrupt_state = -1;
  int extra_input_cycles;
  int extra_read_cycles;
  table_read_order read_order = READ_FORWARD;
  function new(string name="table_item"); super.new(name); endfunction
endclass

class table_event extends uvm_sequence_item;
  `uvm_object_utils(table_event)
  int kind; // 0 reset, 1 input beat, 2 encode read, 3 decode read
  bit [63:0] data, addr;
  int nbytes;
  bit last;
  function new(string name="table_event"); super.new(name); endfunction
endclass
