`timescale 1ns/1ps
`include "table_pkg.svh"
module uvm_tb;
  import uvm_pkg::*;
  import table_pkg::*;

  bit clock = 0;
  always #5 clock = ~clock;
  table_if bus(clock);
  initial begin
    uvm_config_db#(virtual table_if)::set(null, "*", "vif", bus);
    $dumpfile("build/uvm/table.vcd");
    $dumpvars(0, uvm_tb);
    run_test();
  end
  initial begin #5000000; $fatal(1, "global timeout"); end
endmodule
