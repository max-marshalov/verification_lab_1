`timescale 1ns/1ps
interface table_if(input bit clock);
  logic reset, config_reset, busy;
  logic [63:0] base_idx;
  logic valid, ready, last;
  logic [63:0] data, cnt;
  logic [6:0] bcnt;
  logic enc_valid, enc_ready, dec_valid, dec_ready;
  logic [63:0] enc_addr, enc_data, dec_addr, dec_data;
  wire [2:0] debug_state;
  assign debug_state = dut.state;
  TableBuilder dut (
    .clock(clock), .reset(reset),
    .io_axis_valid(valid), .io_axis_ready(ready), .io_axis_bits_data(data),
    .io_axis_bits_bcnt(bcnt), .io_axis_bits_cnt(cnt), .io_axis_bits_last(last),
    .io_config_reset(config_reset), .io_config_busy(busy), .io_config_baseIdx(base_idx),
    .io_encodeMem_valid(enc_valid), .io_encodeMem_mode(1'b0), .io_encodeMem_addr(enc_addr),
    .io_encodeMem_wdata(64'b0), .io_encodeMem_ready(enc_ready), .io_encodeMem_rdata(enc_data),
    .io_decodeMem_valid(dec_valid), .io_decodeMem_mode(1'b0), .io_decodeMem_addr(dec_addr),
    .io_decodeMem_wdata(64'b0), .io_decodeMem_ready(dec_ready), .io_decodeMem_rdata(dec_data)
  );
endinterface
