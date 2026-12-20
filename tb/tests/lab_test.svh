class lab_test extends uvm_test;
  `uvm_component_utils(lab_test)
  table_env env;

  function new(string n="lab_test", uvm_component p=null);
    super.new(n,p);
  endfunction

  function void build_phase(uvm_phase p);
    super.build_phase(p);
    env=table_env::type_id::create("env",this);
  endfunction

  task run_phase(uvm_phase p);
    table_sequence seq;
    string case_name="example";
    int unsigned seed=DEFAULT_SEED;
    void'($value$plusargs("CASE=%s",case_name));
    void'($value$plusargs("SEED=%d",seed));
    `uvm_info("CASE",$sformatf("case=%s seed=%0d",case_name,seed),UVM_NONE)

    p.raise_objection(this);
    seq=table_sequence::type_id::create("seq");
    seq.case_name=case_name;
    seq.seed=seed;
    seq.start(env.agent.sequencer);
    env.scoreboard.expect_tables=seq.expects_tables;
    p.drop_objection(this);
  endtask
endclass
