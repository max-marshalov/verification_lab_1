`ifndef TABLE_PKG_SVH
`define TABLE_PKG_SVH

`include "uvm_macros.svh"

package table_pkg;
  import uvm_pkg::*;

  localparam int unsigned DEFAULT_SEED = 506989;

  `include "agent/table_item.svh"
  `include "agent/table_sequencer.svh"
  `include "agent/table_driver.svh"
  `include "agent/table_monitor.svh"
  `include "agent/table_agent.svh"
  `include "checks/table_model.svh"
  `include "checks/table_scoreboard.svh"
  `include "env/table_env.svh"
  `include "tests/table_sequence.svh"
  `include "tests/lab_test.svh"
endpackage

`endif
