class Enviroment;

  virtual my_interface vif;
  int number_of_tests;

  mailbox #(transaction) mon2scb;
  mailbox #(transaction) exp2scb;

  Agent age;
  scoreboard scb;

  function new(int number_of_tests = 0);
    this.number_of_tests = number_of_tests;
  endfunction

  function void build();
    mon2scb = new();
    exp2scb = new();

    age = new(number_of_tests);
    scb = new();

    age.build();
  endfunction

  function void connect();
    age.vif     = vif;
    age.mon2scb = mon2scb;
    age.exp2scb = exp2scb;
    age.connect();

    scb.mon2scb = mon2scb;
    scb.exp2scb = exp2scb;
  endfunction

  task run();
    age.run();
    scb.run();
  endtask

endclass