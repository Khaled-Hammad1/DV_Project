class test;

  virtual my_interface vif;
  Environment env;

  int number_of_tests;
  string test_name;

  function new(int number_of_tests = 20);
    this.number_of_tests = number_of_tests;
    this.test_name = "default_test";

    void'($value$plusargs("NUM_TESTS=%d", this.number_of_tests));
    void'($value$plusargs("TEST_NAME=%s", this.test_name));
  endfunction

  function void build();
    $display("[TEST] Build started: %s", test_name);
    $display("[TEST] Number of transactions = %0d", number_of_tests);

    env = new(number_of_tests);
    env.build();

    $display("[TEST] Build completed");
  endfunction

  function void connect();
    if (vif == null) begin
      $fatal(1, "[TEST] ERROR: virtual interface is not connected");
    end

    env.vif = vif;
    env.connect();

    $display("[TEST] Connect completed");
  endfunction

  task run();
    $display("[TEST] Run started: %s", test_name);

    env.run();

    $display("[TEST] Run completed: %s", test_name);
  endtask

endclass
