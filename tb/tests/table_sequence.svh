class table_sequence extends uvm_sequence#(table_item);
  `uvm_object_utils(table_sequence)
  string case_name;
  int unsigned seed = DEFAULT_SEED;
  bit expects_tables;

  function new(string n="table_sequence");
    super.new(n);
  endfunction

  function table_item new_item();
    return table_item::type_id::create("item");
  endfunction

  function void fill_pattern(table_item item, int count, int symbols);
    for (int i=0;i<count;i++) item.bytes.push_back(8'(i%symbols));
  endfunction

  function int unsigned next_random();
    seed=seed*1664525+1013904223;
    return seed;
  endfunction

  task send_training(table_item item);
    expects_tables=1;
    start_item(item);
    finish_item(item);
  endtask

  task send_reset(bit software, int interrupt_state=-1);
    table_item item;
    item=new_item();
    item.reset_only=1;
    item.software_reset=software;
    item.interrupt_state=interrupt_state;
    start_item(item);
    finish_item(item);
  endtask

  task send_probe(table_item item);
    start_item(item);
    finish_item(item);
  endtask

  task body();
    table_item item;
    case (case_name)
      `include "scenarios/reset_hw.svh"
      `include "scenarios/reset_sw.svh"
      `include "scenarios/reset_input.svh"
      `include "scenarios/reset_heap.svh"
      `include "scenarios/reset_build.svh"
      `include "scenarios/reset_codes.svh"
      `include "scenarios/reset_input_sw.svh"
      `include "scenarios/reset_build_sw.svh"
      `include "scenarios/busy_start.svh"
      `include "scenarios/input_backpressure.svh"
      `include "scenarios/table_single.svh"
      `include "scenarios/table_tree.svh"
      `include "scenarios/table_multibeat.svh"
      `include "scenarios/single.svh"
      `include "scenarios/single_b.svh"
      `include "scenarios/boundary.svh"
      `include "scenarios/equal.svh"
      `include "scenarios/unequal.svh"
      `include "scenarios/unequal_tree.svh"
      `include "scenarios/partial.svh"
      `include "scenarios/example.svh"
      `include "scenarios/multi.svh"
      `include "scenarios/full_beats.svh"
      `include "scenarios/repeated_beats.svh"
      `include "scenarios/ties_four.svh"
      `include "scenarios/tie_leaf_internal.svh"
      `include "scenarios/tie_internal_internal.svh"
      `include "scenarios/input_late.svh"
      `include "scenarios/read_reverse.svh"
      `include "scenarios/read_interleaved.svh"
      `include "scenarios/read_delayed.svh"
      `include "scenarios/all_symbols.svh"
      `include "scenarios/reset_repeat.svh"
      `include "scenarios/random.svh"
      `include "scenarios/random_12345.svh"
      `include "scenarios/random_314159.svh"
      `include "scenarios/len_1.svh"
      `include "scenarios/len_2.svh"
      `include "scenarios/len_3.svh"
      `include "scenarios/len_4.svh"
      `include "scenarios/len_5.svh"
      `include "scenarios/len_6.svh"
      `include "scenarios/len_7.svh"
      `include "scenarios/len_8.svh"
      `include "scenarios/len_9.svh"
      `include "scenarios/len_10.svh"
      `include "scenarios/len_11.svh"
      `include "scenarios/len_12.svh"
      `include "scenarios/len_13.svh"
      `include "scenarios/len_14.svh"
      `include "scenarios/len_15.svh"
      `include "scenarios/len_16.svh"
      `include "scenarios/len_17.svh"
      default: `uvm_fatal("CASE",$sformatf("unknown case %s",case_name))
    endcase
  endtask
endclass
