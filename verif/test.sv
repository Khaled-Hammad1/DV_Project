class test;

  virtual my_interface vif;
  Environment env;

  int number_of_tests;
  string test_name;

  function new(int number_of_tests = 20);
    this.number_of_tests = number_of_tests;
    this.test_name = "member2_basic_test";
  endfunction

  function void build();

    env = new(number_of_tests);
    env.build();

  endfunction

  function void connect();

    env.vif = vif;
    env.connect();

  endfunction

  task run();
    env.run();
  endtask

endclass
