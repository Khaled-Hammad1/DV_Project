class test;

  virtual my_interface vif;
  Enviroment env;

  int number_of_tests;

  function new(int number_of_tests = 0);
    this.number_of_tests = number_of_tests;
  endfunction

  function void build();
    env = new(number_of_tests);
    env.build();
  endfunction

  function void connect();
    env.vif = vif;
    env.connect();
  endfunction

  task reset_dut();
    vif.rst_n      = 1'b0;
    vif.in_vld     = 1'b0;
    vif.data_in    = 8'h00;
    vif.cfg        = 32'h0000_0000;
    vif.local_rdy  = 1'b1;
    vif.remote_rdy = 1'b1;

    repeat (5) @(posedge vif.clk);

    vif.rst_n      = 1'b1;
    vif.in_vld     = 1'b0;
    vif.data_in    = 8'h00;
    vif.cfg        = 32'h0000_0000;
    vif.local_rdy  = 1'b1;
    vif.remote_rdy = 1'b1;

    repeat (2) @(posedge vif.clk);
  endtask

  task run();
    $display("Starting test");
    reset_dut();
    env.run();
  endtask

endclass