class generater;
  
  mailbox #(transation) gen2age;
  int number_of_tests;
  
  function new(mailbox mail,number_of_tests) 
    this.number_of_tests=number_of_tests;
    gen2age=mail;
  endfunction 
  
  task run();
    
    transation tr;
    repeat(number_of_tests)begin 
     
      
      tr= new()
      if(!tr.randomize()) 
        $fatal("can't randomize transation");
      else  
        gen2age.put(tr);
       
    end
    
      
    
  endtask:run
  
  
  
  
  
  
  
endclass
