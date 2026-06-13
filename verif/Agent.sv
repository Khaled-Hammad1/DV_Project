class Agent;
  
  virtual my_interface vif;
  
  mailbox #(transation) gen2age;
  mailbox #(transation) age2driv;
  int number_of_tests;

  
  Generater gen;
  Driver driv;
  
  
  function new(int number_of_tests);
    
    int number_of_tests = number_of_tests;
    
  endfunction 
  
  task build ();
    
    gen2age = new();
    age2driv = new();
    
    gen= new(gen2age,number_of_tests);
    driv= new(age2driv,number_of_tests);
    age.build();
    
  endtask:build
  
  
  task connect ();
    
    driv.vif = vif;
    gen.gen2age=gen2age;
    driv.age2driv=age2driv;
    
    
  endtask:connect
  
  task run ();
    
    repeat (20) begin
    
    transation tr;
  
    tr=gen2age.get();
    age2driv.put(tr);
      
    end
  endtask:run
  
  
  
endclass