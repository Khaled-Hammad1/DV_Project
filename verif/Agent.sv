class Agent;

  virtual my_interface vif;

  mailbox #(transaction) gen2drv;
  mailbox #(transaction) exp2scb;
  mailbox #(transaction) mon2scb;

  int number_of_tests;

  Generator gen;
  Driver drv;
  Monitor mon;

  function new(int number_of_tests = 0);
    this.number_of_tests = number_of_tests;
  endfunction

  function void build();
    gen2drv = new(1);

    gen = new(number_of_tests);
    drv = new();
    mon = new();
  endfunction

  function void connect();
    gen.gen2drv = gen2drv;
    gen.exp2scb = exp2scb;

    drv.vif     = vif;
    drv.gen2drv = gen2drv;

    mon.vif     = vif;
    mon.mon2scb = mon2scb;
  endfunction

  task run();
    fork
      gen.run();
      drv.run();
      mon.run();
    join_none
  endtask

endclass
