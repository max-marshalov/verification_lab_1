`timescale 1ns/1ps
module smoke;
  reg clock = 0;
  always #5 clock = ~clock;
  reg reset = 1;
  reg valid = 0;
  wire ready, busy;
  TableBuilder dut(
    .clock(clock), .reset(reset),
    .io_axis_valid(valid), .io_axis_ready(ready),
    .io_axis_bits_data(64'h6100000000000000),
    .io_axis_bits_bcnt(7'd7), .io_axis_bits_cnt(64'd1), .io_axis_bits_last(1'b1),
    .io_config_reset(1'b0), .io_config_busy(busy), .io_config_baseIdx(),
    .io_encodeMem_valid(1'b0), .io_encodeMem_mode(1'b0),
    .io_encodeMem_addr(64'd0), .io_encodeMem_wdata(64'd0), .io_encodeMem_ready(), .io_encodeMem_rdata(),
    .io_decodeMem_valid(1'b0), .io_decodeMem_mode(1'b0),
    .io_decodeMem_addr(64'd0), .io_decodeMem_wdata(64'd0), .io_decodeMem_ready(), .io_decodeMem_rdata()
  );
  initial begin
    $dumpfile("smoke.vcd"); $dumpvars(0, smoke);
    repeat (4) @(negedge clock);
    reset = 0;
    repeat (520) @(negedge clock);
    valid = 1;
    do @(posedge clock); while (!ready);
    @(negedge clock); valid = 0;
    repeat (100) @(negedge clock);
    $display("MVP: one training byte transferred; add table checks in your environment");
    if (!$test$plusargs("UVM")) $finish;
  end
  initial begin #1000000; $fatal(1, "MVP timeout"); end
endmodule
