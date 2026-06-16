class Enviroment;
  
  virtual my_interface vif;
  int number_of_tests;

  
  mailbox #(transation) mon2scb;
 // mailbox #(transation) exp2scb;
  Agent age;
  scoreboard scb;
  
  function new(int number_of_tests);
    int number_of_tests = number_of_tests;
  endfunction
  
  
  
  task build ();
    
    mon2scb = new();
   // exp2scb = new();
    age= new(number_of_tests);
    scb= new();
    age.build();
    
  endtask:build
  
  
  task connect ();
    age.vif = vif;
    //agt.exp2scb = exp2scb;
    agt.mon2scb = mon2scb;
    
    agt.connect();
    
    scb.mon2scb = mon2scb;
    //scb.exp2scb = exp2scb;
    scb.number_of_tests=age.gen.number_of_tests;

    
    
  endtask:connect
  
  task run ();
    
    fork
      age.run();
      scb.run();
     join 
   
    
  endtask:run
  
 
  
endclass
