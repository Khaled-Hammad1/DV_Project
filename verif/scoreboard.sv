class scoreboard;
<<<<<<< HEAD

  mailbox #(transaction) mon2scb;

  int number_of_tests;

  bit [15:0] prv_drop_cnt;
  bit [31:0] prv_cfg;

  transaction remote_queue [bit [4:0]][$];

  bit [4:0] prv_seq_num;

  bit remote_active;

  bit last_drop; 


  function void reset_model(); 
    remote_queue.delete();     
    prv_drop_cnt  = 16'd0;     
    prv_cfg       = 32'd0;     
    prv_seq_num   = 5'd0;      
    remote_active = 1'b0;      
    last_drop     = 1'b0;      
  endfunction


  function bit [15:0] drop_number(transaction act);

    bit [15:0] dn;
    dn = prv_drop_cnt;

    last_drop = 1'b0; 

    if (!act.rst_n) begin 
      reset_model();
      return 16'd0;
    end

    if (!(act.in_vld && act.in_rdy)) begin 
      return prv_drop_cnt;
    end

    if (act.invalid_cfg()) begin 
      dn = dn + 16'd1;
      last_drop = 1'b1;

      if (remote_active) begin 
        if (remote_queue.exists(prv_seq_num)) 
      		remote_queue.delete(prv_seq_num);
        remote_active = 1'b0;
      end

      prv_drop_cnt = dn;
      prv_cfg = act.cfg;
      return dn;
    end

    // local traffic must have FRAG_NUM == 1
    if (act.is_local() && act.frag_num() != 5'd1) begin 
      dn = dn + 16'd1;
      last_drop = 1'b1;

      if (remote_active) begin 
			if (remote_queue.exists(prv_seq_num)) 
      			remote_queue.delete(prv_seq_num);
        remote_active = 1'b0;
      end

      prv_drop_cnt = dn;
      prv_cfg = act.cfg;
      return dn;
    end

    // local packet arrives while remote packet is incomplete
    if (act.is_local() && remote_active) begin
			if (remote_queue.exists(prv_seq_num)) 
      			remote_queue.delete(prv_seq_num);      
      dn = dn + 16'd1;
      remote_active = 1'b0;
      last_drop = 1'b0; 
    end

    // remote packet with different SEQ_NUM while another remote packet is active
    else if (act.is_remote() && remote_active && act.seq_num() != prv_seq_num) begin
      		if (remote_queue.exists(prv_seq_num)) 
      			remote_queue.delete(prv_seq_num);
      
      dn = dn + 16'd1;
      remote_active = 1'b0; 
      last_drop = 1'b0; 
    end

    prv_drop_cnt = dn;
    prv_cfg = act.cfg;

    return dn;

  endfunction


  function transaction min_frag(transaction act); 
    
    bit [4:0] seq;
    bit [4:0] min_frag_num;
    int index;
    transaction ret_tr;

    seq = act.seq_num(); 

    if (!remote_queue.exists(seq) || remote_queue[seq].size() == 0) begin
      return null;
    end

    index = 0;
    min_frag_num = remote_queue[seq][0].frag_num();

    for (int i = 1; i < remote_queue[seq].size(); i++) begin 
      if (min_frag_num > remote_queue[seq][i].frag_num()) begin
        min_frag_num = remote_queue[seq][i].frag_num();//////////
        index = i;
      end
    end

    ret_tr = remote_queue[seq][index]; 
    remote_queue[seq].delete(index);   

    return ret_tr;

  endfunction


  function void data_out(transaction act, ref transaction exp);

    transaction min_tr;
    bit [31:0] temp_word;
    bit [4:0] seq;

    exp.local_vld   = 1'b0;          
    exp.data_local  = 8'h00;        
    exp.remote_vld  = 1'b0;          
    exp.data_remote = 32'h0000_0000; 
    

    if (!act.rst_n) begin 
      return;
    end
    

    if (!(act.in_vld && act.in_rdy)) begin
      return;
    end

    if (last_drop) begin
      return;
    end

    
    if (act.is_local()) begin
      exp.data_local  = act.data_in;
      exp.local_vld   = 1'b1;
      exp.remote_vld  = 1'b0;
    end

    else begin
      seq = act.seq_num(); 

      remote_active = 1'b1; 
      prv_seq_num = seq;

      remote_queue[seq].push_back(act.copy_in());

      if (remote_queue[seq].size() == 4) begin 

        temp_word = 32'h0000_0000;

        repeat (4) begin
          min_tr = min_frag(act);

          if (min_tr != null) begin 
            temp_word = {temp_word[23:0], min_tr.data_in}; 
          end
        end

        exp.local_vld   = 1'b0;
        exp.remote_vld  = 1'b1;
        exp.data_remote = temp_word;
        
        if (remote_queue.exists(prv_seq_num)) 
      			remote_queue.delete(prv_seq_num);
        remote_active = 1'b0;   
      end

      else begin
        exp.local_vld   = 1'b0;
        exp.remote_vld  = 1'b0;
        exp.data_remote = 32'h0000_0000;
      end
    end

  endfunction


  function void compare(transaction act, transaction exp); 

    if (!act.rst_n) begin

      if (act.local_vld !== 1'b0)
        $error("[SCB] Reset error: local_vld should be 0, actual=%0b", act.local_vld);

      if (act.remote_vld !== 1'b0)
        $error("[SCB] Reset error: remote_vld should be 0, actual=%0b", act.remote_vld);

      if (act.drop_cnt !== 16'd0)
        $error("[SCB] Reset error: drop_cnt should be 0, actual=%0d", act.drop_cnt);

      return;
    end

    if (act.local_vld !== exp.local_vld) begin
      $error("[SCB] local_vld mismatch | expected=%0b actual=%0b cfg=0x%08h",
             exp.local_vld, act.local_vld, act.cfg);
    end
=======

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
      
      
      
     
      
      
      
      
      
 
>>>>>>> ff106544d0ae6b84c0f34d4de0a9de86d572f639

    if (exp.local_vld) begin
      if (act.data_local !== exp.data_local) begin
        $error("[SCB] data_local mismatch | expected=0x%02h actual=0x%02h cfg=0x%08h",
               exp.data_local, act.data_local, act.cfg);
      end
    end

<<<<<<< HEAD
    if (act.remote_vld !== exp.remote_vld) begin 
      $error("[SCB] remote_vld mismatch | expected=%0b actual=%0b cfg=0x%08h",
             exp.remote_vld, act.remote_vld, act.cfg);
    end

    if (exp.remote_vld) begin 
      if (act.data_remote !== exp.data_remote) begin
        $error("[SCB] data_remote mismatch | expected=0x%08h actual=0x%08h cfg=0x%08h",
               exp.data_remote, act.data_remote, act.cfg);
      end
    end

    if (act.drop_cnt !== exp.drop_cnt) begin
      $error("[SCB] drop_cnt mismatch | expected=%0d actual=%0d cfg=0x%08h",
             exp.drop_cnt, act.drop_cnt, act.cfg);
    end

  endfunction


  task run();

    transaction act;
    transaction exp;

    repeat (number_of_tests) begin

      mon2scb.get(act);

      exp = act.clone();
      exp.local_vld   = 1'b0;         
      exp.data_local  = 8'h00;        
      exp.remote_vld  = 1'b0;         
      exp.data_remote = 32'h0000_0000;
      

      exp.drop_cnt = drop_number(act);

      data_out(act, exp);

      compare(act, exp);

    end

=======
>>>>>>> ff106544d0ae6b84c0f34d4de0a9de86d572f639
    $display("[SCB] Finished %0d tests", number_of_tests);

  endtask

<<<<<<< HEAD
endclass
=======
endclass
>>>>>>> ff106544d0ae6b84c0f34d4de0a9de86d572f639
