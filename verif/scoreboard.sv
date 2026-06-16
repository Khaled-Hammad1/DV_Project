class scoreboard;
  
  // mailbox #(transaction) exp2scb;
    mailbox #(transaction) mon2scb;
  
  
  
   task compare(exp, act);
  		
  
 	endtask
  
  
  task run();
    transaction exp;
    transaction act;

    checked_count = 0;

    while (1) begin //change it

    //  exp2scb.get(exp);
      mon2scb.get(act);

      compare(exp, act);


    end
    
  endtask
  
  
  
  
  
  
  
  
  
endclass
