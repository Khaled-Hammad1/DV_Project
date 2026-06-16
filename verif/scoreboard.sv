class scoreboard;
  
  // mailbox #(transaction) exp2scb;
    mailbox #(transaction) mon2scb;
    int number_of_tests;  
  
  
   task compare(exp, act);
  		
  
 	endtask
  
  
  task run();
    transaction exp;
    transaction act;

    

    for (int i = 0 ; i< number_of_tests ; i++)begin 

    //  exp2scb.get(exp);
      mon2scb.get(act);

      compare(exp, act);


    end



  endtask
  
  
  
  
  
  
  
  
  
endclass
