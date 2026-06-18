class Enviroment;
  
  virtual my_interface vif;
  int number_of_tests;

  
  mailbox #(transaction) mon2scb;
 // mailbox #(transation) exp2scb;
  Agent age;
  scoreboard scb;
  
  function new(int number_of_tests);
    this.number_of_tests = number_of_tests;
  endfunction
  
  
  
  function void build();
    
    mon2scb = new();
   // exp2scb = new();
    age= new(number_of_tests);
    scb= new();
    age.build();
    
  endfunction:build
  
  
  function void connect ();
    age.vif = vif;
    //agt.exp2scb = exp2scb;
    age.mon2scb = mon2scb;
    
    age.connect();
    
    scb.mon2scb = mon2scb;
    //scb.exp2scb = exp2scb;
    scb.number_of_tests=age.gen.number_of_tests;

    
    
  endfunction:connect
  
  task run ();
    
    fork
      age.run();
      scb.run();
     join 
   
    
  endtask:run
  
 
  
endclass