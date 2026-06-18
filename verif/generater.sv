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
    tr = new("3.1_drop_seq_zero_test");
    tr.rst_n      = 1'b1;
    tr.in_vld     = 1'b1;
    tr.data_in    = 8'hA5;
    tr.local_rdy  = 1'b1;
    tr.remote_rdy = 1'b1;
    tr.cfg = 32'h0000_0000;
    tr.cfg[0]      = 1'b1; //0=local | 1=remote
    tr.cfg[15:8]   = 8'd1; //payload length
    tr.cfg[20:16]  = 5'd1; //frage_num
    tr.cfg[28:24]  = 5'd0; //sqe_num
    gen2drv.put(tr);

    tr = new("3.2_drop_frag_zero_test");
    tr.rst_n      = 1'b1;
    tr.in_vld     = 1'b1;
    tr.data_in    = 8'h3C;
    tr.local_rdy  = 1'b1;
    tr.remote_rdy = 1'b1;
    tr.cfg = 32'h0000_0000;
    tr.cfg[0] = 1'b1; //0=local | 1=remote
    tr.cfg[15:8] = 8'd1; //payload length
    tr.cfg[20:16] = 5'd0; //frage_num
    tr.cfg[28:24] = 5'd1; //sqe_num
    gen2drv.put(tr);
    
    tr = new("3.3_drop_payload_len_zero_test");
    tr.rst_n      = 1'b1;
    tr.in_vld     = 1'b1;
    tr.data_in    = 8'h7E;
    tr.local_rdy  = 1'b1;
    tr.remote_rdy = 1'b1;
    tr.cfg = 32'h0000_0000;
    tr.cfg[0]      = 1'b1; //0=local | 1=remote
    tr.cfg[15:8]   = 8'd0; //payload length
    tr.cfg[20:16]  = 5'd1; //frage_num
    tr.cfg[28:24]  = 5'd1; //sqe_num
    gen2drv.put(tr);

    repeat (10) begin
      tr = new("4.1_drop_any_reserved_bit_random");
      tr.rst_n      = 1'b1;
      tr.in_vld     = 1'b1;
      tr.data_in    = $urandom_range(0, 255);
      tr.local_rdy  = 1'b1;
      tr.remote_rdy = 1'b1;
      if (!tr.randomize() with {
        cfg[0] == 1'b1;
        cfg[15:8]  inside {[1:255]};  // payload lenght
        cfg[20:16] inside {[1:31]};   // frag_num
        cfg[28:24] inside {[1:31]};   // seq_num
        ( cfg[7:1] != 7'd0 ||cfg[23:21] != 3'd0 ||cfg[31:29] != 3'd0);
      }) begin
        $display("Randomization failed in drop_any_reserved_bit_random_test");
        $finish;
      end
      gen2drv.put(tr);
  end
    
    tr = new("4.2_drop_reserved_bits_7_1_nonzero_test");
    tr.rst_n = 1'b1;
    tr.in_vld = 1'b1;
    tr.data_in= 8'hA1;
    tr.local_rdy =1'b1;
    tr.remote_rdy = 1'b1;
    tr.cfg = 32'h0000_0000;
    tr.cfg[0] = 1'b1;   //0=local | 1=remote
    tr.cfg[15:8] =8'd1;   // payload lenght
    tr.cfg[20:16]= 5'd1;   // frag_num
    tr.cfg[28:24] = 5'd1;   //seq_num
    tr.cfg[7:1] = 7'b0001001;//make error here
    gen2drv.put(tr);
	
    tr = new("4.3_drop_reserved_bits_23_21_nonzero_test");
    tr.rst_n = 1'b1;
    tr.in_vld = 1'b1;
    tr.data_in= 8'hA1;
    tr.local_rdy =1'b1;
    tr.remote_rdy = 1'b1;
    tr.cfg = 32'h0000_0000;
    tr.cfg[0] = 1'b1;   //0=local | 1=remote
    tr.cfg[15:8] =8'd1;   // payload lenght
    tr.cfg[20:16]= 5'd1;   // frag_num
    tr.cfg[28:24] = 5'd1;   //seq_num
    tr.cfg[23:21] = 3'b010;//make error here
    gen2drv.put(tr);

	tr = new("4.4_drop_reserved_bits_31_29_nonzero_test");
    tr.rst_n = 1'b1;
    tr.in_vld = 1'b1;
    tr.data_in= 8'hA1;
    tr.local_rdy =1'b1;
    tr.remote_rdy = 1'b1;
    tr.cfg = 32'h0000_0000;
    tr.cfg[0] = 1'b1;   //0=local | 1=remote
    tr.cfg[15:8] =8'd1;   // payload lenght
    tr.cfg[20:16]= 5'd1;   // frag_num
    tr.cfg[28:24] = 5'd1;   //seq_num
    tr.cfg[31:29] = 3'b100;//make error here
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