class test;

  virtual my_interface vif;
  Enviroment env;

  int number_of_tests;
  string test_name;

  function new(int number_of_tests = 10);
    this.number_of_tests = number_of_tests;
    this.test_name = "bird_full_directed_and_random_test";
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
    $display("[TEST] Running %s", test_name);
    env.run();
  endtask

endclass