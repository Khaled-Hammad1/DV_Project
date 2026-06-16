class scoreboard;

  mailbox #(transaction) mon2scb;

  int number_of_tests;

  bit [15:0] prv_drop_cnt;
  bit [31:0] prv_cfg;

  transaction remote_queue [4:0][$];
  
  bit [4:0] prv_seq_num;
  
  bit remote_active;
  


  function int drop_number (transaction act)
    bit [15:0] dn = prv_drop_cnt;
    
    
    if (act.cfg[0] == 1'b0 && remote_active ) begin 
      
      int n=remote_queue [prv_cfg[28:24]].size();
      repeat(n)
        remote_queue [prv_cfg[28:24]].pop();
      dn = dn + 1'b1;
      remote_active=1'b0;
      
    end
    
    else if (act.cfg[28:24] != prv_cfg[28:24] && remote_active) begin 
      
      int n=remote_queue [prv_cfg[28:24]].size();
      repeat(n)
        remote_queue [prv_cfg[28:24]].pop();
      dn = dn + 1'b1;
      remote_active=1'b1;
   
    end
    
    
    dn = act.expected_drop_cnt(dn);
    prv_drop_cnt =dn;
    
    return dn;
    
  endfunction 
  
  function transaction min_frag (transaction act)
    
    bit [4:0] min =remote_queue.[act.cfg[28:24]][0];
    int index=0.
    for (int i=0;i<remote_queue.[act.cfg[28:24]].size();i++)
      if ( min > remote_queue.[act.cfg[28:24]][i] )begin 
        min = remote_queue.[act.cfg[28:24]][i];
    	index=i;
      end
    
    min_frag = remote_queue.[act.cfg[28:24]].pop(index);
    
    
  endfunction 
  
  function data_out( transaction act, ref transaction exp )
    
    if (act.cfg[0] == 0) begin 
      exp.data_local = act.data_in;
      exp.local_vld = 1'b1;
      exp.remote_vld = 1'b0;
      
    end
    
    else if (remote_queue.cfg[28:24].size() == 4) begin 
        int j=0;
        
        repeat(4) begin
          exp.data_remote[j+7:j] = min_frag(act);
        end
      exp.local_vld = 1'b0;
      exp.remote_vld = 1'b1;
      
       end
    else begin
      exp.local_vld = 1'b0;
      exp.remote_vld = 1'b0;
    end
     
    
  endfunction 
  
  function compare(transaction act , trasaction exp ) 
    
    
  endfunction 
  
  task run();

    transaction act;
    transaction exp;

    repeat (number_of_tests) begin

      mon2scb.get(act);
      
      exp.drop_cnt = drop_number(act);
      
      data_out( act,exp );
      
      compare(act,exp);
      
      
      
     
      
      
      
      
      
 

    end

    $display("[SCB] Finished %0d tests", number_of_tests);

  endtask

endclass
