class driver;
  
  virtual my_interface vif;
  
  mailbox #(transation) age2driv;
  int number_of_tests;
  
  function new(mailbox mail,number_of_tests) 
    this.number_of_tests=number_of_tests;
    age2driv=mail;
  endfunction 
  
  task run();
    transation tr;
    repeat(number_of_tests)begin 
    tr = gen2age.get();
      
       
    end
    
      
    
  endtask:run
  
  
  
  
  
  
  
endclass
