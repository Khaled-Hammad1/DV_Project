class test;

  virtual my_interface vif;
  Environment env;
  int number_of_tests=20;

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