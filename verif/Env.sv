class Enviroment;

  virtual my_interface vif;
  int number_of_tests;

  mailbox #(transaction) mon2scb;

  Agent age;
  scoreboard scb;

  function new(int number_of_tests = 10);
    this.number_of_tests = number_of_tests;
  endfunction

  function void build();
    mon2scb = new();

    age = new(number_of_tests);
    scb = new();

    age.build();
  endfunction

  function void connect();
    age.vif     = vif;
    age.mon2scb = mon2scb;
    age.connect();

    scb.mon2scb = mon2scb;
  endfunction

  task run();
    fork
      scb.run();
    join_none

    age.run();

    // CHANGE: drain time for local/remote queues after last input byte.
    repeat (200) @(posedge vif.clk);

    scb.report();
  endtask

endclass
