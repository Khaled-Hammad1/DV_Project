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



// 6. drop_local_seq_num_not_one_test

tr = new("drop_local_seq_num_not_one_test");
tr.rst_n      = 1'b1;
tr.in_vld     = 1'b1;
tr.data_in    = 8'h77;
tr.local_rdy  = 1'b1;
tr.remote_rdy = 1'b1;

tr.cfg        = 32'h0000_0000;
tr.cfg[0]     = 1'b0;  // 0=local | 1=remote
tr.cfg[15:8]  = 8'd1;  // payload length
tr.cfg[20:16] = 5'd1;  // frag_num
tr.cfg[28:24] = 5'd2;  // seq_num != 1, invalid for local

gen2drv.put(tr);

// 7. drop_local_frag_num_gt1_test


tr = new("drop_local_frag_num_gt1_test");
tr.rst_n      = 1'b1;
tr.in_vld     = 1'b1;
tr.data_in    = 8'hA5;
tr.local_rdy  = 1'b1;
tr.remote_rdy = 1'b1;

tr.cfg        = 32'h0000_0000;
tr.cfg[0]     = 1'b0;  // 0=local | 1=remote
tr.cfg[15:8]  = 8'd1;  // payload length
tr.cfg[20:16] = 5'd2;  // frag_num > 1, invalid for local
tr.cfg[28:24] = 5'd1;  // seq_num

gen2drv.put(tr);

	  
// 8. bird_remote_single_fragment_test


tr = new("bird_remote_single_fragment_test");
tr.rst_n      = 1'b1;
tr.in_vld     = 1'b1;
tr.data_in    = 8'h11;
tr.local_rdy  = 1'b1;
tr.remote_rdy = 1'b1;

tr.cfg        = 32'h0000_0000;
tr.cfg[0]     = 1'b1;  // 0=local | 1=remote
tr.cfg[15:8]  = 8'd4;  // payload length
tr.cfg[20:16] = 5'd1;  // frag_num
tr.cfg[28:24] = 5'd1;  // seq_num

gen2drv.put(tr);

// 9. bird_remote_two_fragments_in_order_test


tr = new("bird_remote_two_fragments_in_order_test");
tr.rst_n      = 1'b1;
tr.in_vld     = 1'b1;
tr.data_in    = 8'hAA;
tr.local_rdy  = 1'b1;
tr.remote_rdy = 1'b1;

tr.cfg        = 32'h0000_0000;
tr.cfg[0]     = 1'b1;  // 0=local | 1=remote
tr.cfg[15:8]  = 8'd2;  // payload length
tr.cfg[20:16] = 5'd1;  // frag_num = first fragment
tr.cfg[28:24] = 5'd1;  // seq_num

gen2drv.put(tr);

// 10. bird_remote_fragments_out_of_order_test


tr = new("bird_remote_fragments_out_of_order_test");
tr.rst_n      = 1'b1;
tr.in_vld     = 1'b1;
tr.data_in    = 8'hCC;
tr.local_rdy  = 1'b1;
tr.remote_rdy = 1'b1;

tr.cfg        = 32'h0000_0000;
tr.cfg[0]     = 1'b1;  // 0=local | 1=remote
tr.cfg[15:8]  = 8'd2;  // payload length
tr.cfg[20:16] = 5'd2;  // frag_num = second fragment
tr.cfg[28:24] = 5'd1;  // seq_num

gen2drv.put(tr);

// 11. drop_seq_zero_test


tr = new("drop_seq_zero_test");
tr.rst_n      = 1'b1;
tr.in_vld     = 1'b1;
tr.data_in    = 8'hA5;
tr.local_rdy  = 1'b1;
tr.remote_rdy = 1'b1;

tr.cfg        = 32'h0000_0000;
tr.cfg[0]     = 1'b1;  // 0=local | 1=remote
tr.cfg[15:8]  = 8'd1;  // payload length
tr.cfg[20:16] = 5'd1;  // frag_num
tr.cfg[28:24] = 5'd0;  // seq_num = 0, invalid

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
