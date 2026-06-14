class Enviroment ;
  
  virtual my_interface vif;
  int number_of_tests;

  
  mailbox #(transation) mon2scb;
  Agent age;
  scoreboard scb;
  
  function new(int number_of_tests);
    
    int number_of_tests = number_of_tests;
  
  endfunction
  
  
  
  task build ();
    
    mon2chk = new();
    age= new(number_of_tests);
    scb= new();
    age.build();
    
  endtask:build
  
  
  task connect ();
    age.vif = vif;
    scb.mon2scb = mon2scb;
    
  endtask:connect
  
  task run ();
    
    fork
      age.run();
      scb.run();
     join 
   
    
  endtask:run
  
  
  
endclass
