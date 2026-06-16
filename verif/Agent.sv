class Agent;
  
  virtual my_interface vif;
  
  mailbox #(transation) gen2drv;
 // mailbox #(transaction) exp2scb;
  mailbox #(transaction) mon2scb;
  
  int number_of_tests;

  Generator gen;
  Driver drv;
  Monitor mon;
  
  
  function new(int number_of_tests);
    int number_of_tests = number_of_tests;
  endfunction 
  
  function build ();
    gen2drv = new();
    
    gen= new(gen2age,number_of_tests);
    drv= new(age2driv,number_of_tests);
    mon= new(age2driv,number_of_tests);
    

    
  endfunction:build
  
  function connect ();
    gen.gen2drv = gen2drv;
    
    drv.vif = vif;
    drv.gen2drv = gen2drv;
  //  drv.exp2scb = exp2scb;
    
    mon.vif = vif;
    mon.mon2scb = mon2scb;
  endfunction:connect
  
  task run ();
    fork
        gen.body();
        drv.run();
        mon.run();
    join_none
  endtask:run
  
  
  
endclass
