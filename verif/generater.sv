class generater;
  
  mailbox #(transation) gen2age;
  int number_of_tests;
  
  function new(number_of_tests) 
    this.number_of_tests=number_of_tests;
  endfunction 
  




  task run();
    
    transation tr;
	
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
    
  //////////////////////////////////////////////////////////////////
  //random test
  //////////////////////////////////////////////////////////////////
    repeat(number_of_tests)begin 
      
      tr= new()
      if(!tr.randomize()) 
        $fatal("can't randomize transation");
      else  
        gen2age.put(tr);
       
    end
    
      
    
  endtask:run
  
  
  
  
  
  
  
endclass
