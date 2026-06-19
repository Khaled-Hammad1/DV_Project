class Agent;
  
  virtual my_interface vif;
  
  mailbox #(transaction) gen2drv;
 // mailbox #(transaction) exp2scb;
  mailbox #(transaction) mon2scb;
  
  int number_of_tests;

  Generator gen;
  Driver drv;
  Monitor mon;
  
  
  function new(int number_of_tests);
     this.number_of_tests = number_of_tests;
  endfunction 
  
  function void build ();
    gen2drv = new();
    
    gen= new(number_of_tests);
    drv= new();
    mon= new();
    

    
  endfunction:build
  
  function void connect();
    gen.gen2drv = gen2drv;
    
    drv.vif = vif;
    drv.gen2drv = gen2drv;
  //  drv.exp2scb = exp2scb;
    
    mon.vif = vif;
    mon.mon2scb = mon2scb;
  endfunction:connect
  
   task run();
    fork
      drv.run();
      mon.run();
    join_none

    gen.run();
    wait (drv.done == 1'b1);
  endtask
  
  
  
endclass