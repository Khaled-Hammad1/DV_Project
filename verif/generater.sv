class Generator;
  
  mailbox #(transaction) gen2drv;
  int number_of_tests;
  
  function new(int number_of_tests); 
    this.number_of_tests=number_of_tests;
  endfunction 
  




  task run();
    
    transaction tr;
	
	////////////////////////////////////////////////////////////
    //Direct test
    ////////////////////////////////////////////////////////////

    // 1. reset_behavior_test
    
    tr = new("reset_behavior_test");
    tr.rst_n      = 1'b0;
    tr.in_vld     = 1'b0;
    tr.data_in    = 8'h00;
    tr.local_rdy  = 1'b1;
    tr.remote_rdy = 1'b1;

    tr.cfg        = 32'h0000_0000;
    tr.cfg[0]     = 1'b0;  // 0=local | 1=remote
    tr.cfg[15:8]  = 8'd1;  // payload length
    tr.cfg[20:16] = 5'd1;  // frag_num
    tr.cfg[28:24] = 5'd1;  // seq_num

    gen2drv.put(tr);

        
    // 2. in_vld_low_no_transfer_test
    

    tr = new("in_vld_low_no_transfer_test");
    tr.rst_n      = 1'b1;
    tr.in_vld     = 1'b0;
    tr.data_in    = 8'hA5;
    tr.local_rdy  = 1'b1;
    tr.remote_rdy = 1'b1;

    tr.cfg        = 32'h0000_0000;
    tr.cfg[0]     = 1'b0;  // 0=local | 1=remote
    tr.cfg[15:8]  = 8'd1;  // payload length
    tr.cfg[20:16] = 5'd1;  // frag_num
    tr.cfg[28:24] = 5'd1;  // seq_num

    gen2drv.put(tr);

        
    // 3. local_crc_forward_test
    

    tr = new("local_crc_forward_test");
    tr.rst_n      = 1'b1;
    tr.in_vld     = 1'b1;
    tr.data_in    = 8'hAA;
    tr.local_rdy  = 1'b1;
    tr.remote_rdy = 1'b1;

    tr.cfg        = 32'h0000_0000;
    tr.cfg[0]     = 1'b0;  // 0=local | 1=remote
    tr.cfg[15:8]  = 8'd4;  // payload length
    tr.cfg[20:16] = 5'd1;  // frag_num
    tr.cfg[28:24] = 5'd1;  // seq_num

    gen2drv.put(tr);

        
    // 4. bird_local_min_payload_test


    tr = new("bird_local_min_payload_test");
    tr.rst_n      = 1'b1;
    tr.in_vld     = 1'b1;
    tr.data_in    = 8'h5A;
    tr.local_rdy  = 1'b1;
    tr.remote_rdy = 1'b1;

    tr.cfg        = 32'h0000_0000;
    tr.cfg[0]     = 1'b0;  // 0=local | 1=remote
    tr.cfg[15:8]  = 8'd1;  // payload length = minimum valid value
    tr.cfg[20:16] = 5'd1;  // frag_num
    tr.cfg[28:24] = 5'd1;  // seq_num

    gen2drv.put(tr);


    
    // 5. bird_local_max_payload_test
    

    tr = new("bird_local_max_payload_test");
    tr.rst_n      = 1'b1;
    tr.in_vld     = 1'b1;
    tr.data_in    = 8'hFF;
    tr.local_rdy  = 1'b1;
    tr.remote_rdy = 1'b1;

    tr.cfg        = 32'h0000_0000;
    tr.cfg[0]     = 1'b0;    // 0=local | 1=remote
    tr.cfg[15:8]  = 8'd255;  // payload length = maximum valid value
    tr.cfg[20:16] = 5'd1;    // frag_num
    tr.cfg[28:24] = 5'd1;    // seq_num

    gen2drv.put(tr);

      

  //////////////////////////////////////////////////////////////////
  //random test
  //////////////////////////////////////////////////////////////////
    repeat(number_of_tests)begin 
      
      tr= new();
      if(!tr.randomize()) 
        $fatal("can't randomize transation");
      else  
        gen2drv.put(tr);
       
    end
    
      
    
  endtask:run
  
  
  
  
  
  
  
endclass
