class table_env extends uvm_env;
  `uvm_component_utils(table_env)
  table_agent agent; table_scoreboard scoreboard;
  function new(string n, uvm_component p); super.new(n,p); endfunction
  function void build_phase(uvm_phase p);
    super.build_phase(p); agent=table_agent::type_id::create("agent",this); scoreboard=table_scoreboard::type_id::create("scoreboard",this);
  endfunction
  function void connect_phase(uvm_phase p); agent.monitor.ap.connect(scoreboard.analysis_export); endfunction
endclass
