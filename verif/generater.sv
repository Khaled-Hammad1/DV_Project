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

    
// 1.1 drop_local_frag_num_gt1_test


    tr = new("1.1 drop_local_frag_num_gt1_test");
    tr.rst_n      = 1'b1;
    tr.in_vld     = 1'b1;
    tr.data_in    = 8'hA5;
    tr.local_rdy  = 1'b1;
    tr.remote_rdy = 1'b1;

    tr.cfg        = 32'h0000_0000;
    tr.cfg[0]     = 1'b0;   // 0=local | 1=remote
    tr.cfg[15:8]  = 8'd1;   // payload length
    tr.cfg[20:16] = 5'd2;   // frag_num > 1, invalid for local
    tr.cfg[28:24] = 5'd1;   // seq_num

    gen2drv.put(tr);

        ////////////////////////////////////////////////////////////
    // 1.2 local_crc_forward_test
    ////////////////////////////////////////////////////////////

    // Payload byte 1
    tr = new("1.2 local_crc_forward_test_payload_1");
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


    // Payload byte 2
    tr = new("1.2 local_crc_forward_test_payload_2");
    tr.rst_n      = 1'b1;
    tr.in_vld     = 1'b1;
    tr.data_in    = 8'hBB;
    tr.local_rdy  = 1'b1;
    tr.remote_rdy = 1'b1;

    tr.cfg        = 32'h0000_0000;
    tr.cfg[0]     = 1'b0;  // 0=local | 1=remote
    tr.cfg[15:8]  = 8'd4;  // payload length
    tr.cfg[20:16] = 5'd1;  // frag_num
    tr.cfg[28:24] = 5'd1;  // seq_num

    gen2drv.put(tr);


    // Payload byte 3
    tr = new("1.2 local_crc_forward_test_payload_3");
    tr.rst_n      = 1'b1;
    tr.in_vld     = 1'b1;
    tr.data_in    = 8'hCC;
    tr.local_rdy  = 1'b1;
    tr.remote_rdy = 1'b1;

    tr.cfg        = 32'h0000_0000;
    tr.cfg[0]     = 1'b0;  // 0=local | 1=remote
    tr.cfg[15:8]  = 8'd4;  // payload length
    tr.cfg[20:16] = 5'd1;  // frag_num
    tr.cfg[28:24] = 5'd1;  // seq_num

    gen2drv.put(tr);


    // Payload byte 4
    tr = new("1.2 local_crc_forward_test_payload_4");
    tr.rst_n      = 1'b1;
    tr.in_vld     = 1'b1;
    tr.data_in    = 8'hDD;
    tr.local_rdy  = 1'b1;
    tr.remote_rdy = 1'b1;

    tr.cfg        = 32'h0000_0000;
    tr.cfg[0]     = 1'b0;  // 0=local | 1=remote
    tr.cfg[15:8]  = 8'd4;  // payload length
    tr.cfg[20:16] = 5'd1;  // frag_num
    tr.cfg[28:24] = 5'd1;  // seq_num

    gen2drv.put(tr);


    // CRC byte 1
    tr = new("1.2 local_crc_forward_test_crc_1");
    tr.rst_n      = 1'b1;
    tr.in_vld     = 1'b1;
    tr.data_in    = 8'h12;
    tr.local_rdy  = 1'b1;
    tr.remote_rdy = 1'b1;

    tr.cfg        = 32'h0000_0000;
    tr.cfg[0]     = 1'b0;  // 0=local | 1=remote
    tr.cfg[15:8]  = 8'd4;  // payload length
    tr.cfg[20:16] = 5'd1;  // frag_num
    tr.cfg[28:24] = 5'd1;  // seq_num

    gen2drv.put(tr);


    // CRC byte 2
    tr = new("1.2 local_crc_forward_test_crc_2");
    tr.rst_n      = 1'b1;
    tr.in_vld     = 1'b1;
    tr.data_in    = 8'h34;
    tr.local_rdy  = 1'b1;
    tr.remote_rdy = 1'b1;

    tr.cfg        = 32'h0000_0000;
    tr.cfg[0]     = 1'b0;  // 0=local | 1=remote
    tr.cfg[15:8]  = 8'd4;  // payload length
    tr.cfg[20:16] = 5'd1;  // frag_num
    tr.cfg[28:24] = 5'd1;  // seq_num

    gen2drv.put(tr);


        ////////////////////////////////////////////////////////////
    // 1.3 bird_local_basic_packet_test
    ////////////////////////////////////////////////////////////

    // Payload byte 1
    tr = new("1.3 bird_local_basic_packet_test_payload_1");
    tr.rst_n      = 1'b1;
    tr.in_vld     = 1'b1;
    tr.data_in    = 8'h11;
    tr.local_rdy  = 1'b1;
    tr.remote_rdy = 1'b1;

    tr.cfg        = 32'h0000_0000;
    tr.cfg[0]     = 1'b0;  // 0=local | 1=remote
    tr.cfg[15:8]  = 8'd3;  // payload length
    tr.cfg[20:16] = 5'd1;  // frag_num
    tr.cfg[28:24] = 5'd1;  // seq_num

    gen2drv.put(tr);


    // Payload byte 2
    tr = new("1.3 bird_local_basic_packet_test_payload_2");
    tr.rst_n      = 1'b1;
    tr.in_vld     = 1'b1;
    tr.data_in    = 8'h22;
    tr.local_rdy  = 1'b1;
    tr.remote_rdy = 1'b1;

    tr.cfg        = 32'h0000_0000;
    tr.cfg[0]     = 1'b0;  // 0=local | 1=remote
    tr.cfg[15:8]  = 8'd3;  // payload length
    tr.cfg[20:16] = 5'd1;  // frag_num
    tr.cfg[28:24] = 5'd1;  // seq_num

    gen2drv.put(tr);


    // Payload byte 3
    tr = new("1.3 bird_local_basic_packet_test_payload_3");
    tr.rst_n      = 1'b1;
    tr.in_vld     = 1'b1;
    tr.data_in    = 8'h33;
    tr.local_rdy  = 1'b1;
    tr.remote_rdy = 1'b1;

    tr.cfg        = 32'h0000_0000;
    tr.cfg[0]     = 1'b0;  // 0=local | 1=remote
    tr.cfg[15:8]  = 8'd3;  // payload length
    tr.cfg[20:16] = 5'd1;  // frag_num
    tr.cfg[28:24] = 5'd1;  // seq_num

    gen2drv.put(tr);


    // CRC byte 1
    tr = new("1.3 bird_local_basic_packet_test_crc_1");
    tr.rst_n      = 1'b1;
    tr.in_vld     = 1'b1;
    tr.data_in    = 8'hAB;
    tr.local_rdy  = 1'b1;
    tr.remote_rdy = 1'b1;

    tr.cfg        = 32'h0000_0000;
    tr.cfg[0]     = 1'b0;  // 0=local | 1=remote
    tr.cfg[15:8]  = 8'd3;  // payload length
    tr.cfg[20:16] = 5'd1;  // frag_num
    tr.cfg[28:24] = 5'd1;  // seq_num

    gen2drv.put(tr);


    // CRC byte 2
    tr = new("1.3 bird_local_basic_packet_test_crc_2");
    tr.rst_n      = 1'b1;
    tr.in_vld     = 1'b1;
    tr.data_in    = 8'hCD;
    tr.local_rdy  = 1'b1;
    tr.remote_rdy = 1'b1;

    tr.cfg        = 32'h0000_0000;
    tr.cfg[0]     = 1'b0;  // 0=local | 1=remote
    tr.cfg[15:8]  = 8'd3;  // payload length
    tr.cfg[20:16] = 5'd1;  // frag_num
    tr.cfg[28:24] = 5'd1;  // seq_num

    gen2drv.put(tr);

        ////////////////////////////////////////////////////////////
    // 1.4 bird_local_min_payload_test
    ////////////////////////////////////////////////////////////

    // Payload byte
    tr = new("1.4 bird_local_min_payload_test_payload");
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


    // CRC byte 1
    tr = new("1.4 bird_local_min_payload_test_crc_1");
    tr.rst_n      = 1'b1;
    tr.in_vld     = 1'b1;
    tr.data_in    = 8'hC1;
    tr.local_rdy  = 1'b1;
    tr.remote_rdy = 1'b1;

    tr.cfg        = 32'h0000_0000;
    tr.cfg[0]     = 1'b0;  // 0=local | 1=remote
    tr.cfg[15:8]  = 8'd1;  // payload length
    tr.cfg[20:16] = 5'd1;  // frag_num
    tr.cfg[28:24] = 5'd1;  // seq_num

    gen2drv.put(tr);


    // CRC byte 2
    tr = new("1.4 bird_local_min_payload_test_crc_2");
    tr.rst_n      = 1'b1;
    tr.in_vld     = 1'b1;
    tr.data_in    = 8'hC2;
    tr.local_rdy  = 1'b1;
    tr.remote_rdy = 1'b1;

    tr.cfg        = 32'h0000_0000;
    tr.cfg[0]     = 1'b0;  // 0=local | 1=remote
    tr.cfg[15:8]  = 8'd1;  // payload length
    tr.cfg[20:16] = 5'd1;  // frag_num
    tr.cfg[28:24] = 5'd1;  // seq_num

    gen2drv.put(tr);

        ////////////////////////////////////////////////////////////
    // 1.5 bird_local_max_payload_test
    ////////////////////////////////////////////////////////////

    // Payload bytes
    for (int i = 0; i < 255; i++) begin

      tr = new("1.5 bird_local_max_payload_test_payload");
      tr.rst_n      = 1'b1;
      tr.in_vld     = 1'b1;
      tr.data_in    = i[7:0];
      tr.local_rdy  = 1'b1;
      tr.remote_rdy = 1'b1;

      tr.cfg        = 32'h0000_0000;
      tr.cfg[0]     = 1'b0;    // 0=local | 1=remote
      tr.cfg[15:8]  = 8'd255;  // payload length = maximum valid value
      tr.cfg[20:16] = 5'd1;    // frag_num
      tr.cfg[28:24] = 5'd1;    // seq_num

      gen2drv.put(tr);

    end


    // CRC byte 1
    tr = new("1.5 bird_local_max_payload_test_crc_1");
    tr.rst_n      = 1'b1;
    tr.in_vld     = 1'b1;
    tr.data_in    = 8'hFE;
    tr.local_rdy  = 1'b1;
    tr.remote_rdy = 1'b1;

    tr.cfg        = 32'h0000_0000;
    tr.cfg[0]     = 1'b0;    // 0=local | 1=remote
    tr.cfg[15:8]  = 8'd255;  // payload length
    tr.cfg[20:16] = 5'd1;    // frag_num
    tr.cfg[28:24] = 5'd1;    // seq_num

    gen2drv.put(tr);


    // CRC byte 2
    tr = new("1.5 bird_local_max_payload_test_crc_2");
    tr.rst_n      = 1'b1;
    tr.in_vld     = 1'b1;
    tr.data_in    = 8'hDC;
    tr.local_rdy  = 1'b1;
    tr.remote_rdy = 1'b1;

    tr.cfg        = 32'h0000_0000;
    tr.cfg[0]     = 1'b0;    // 0=local | 1=remote
    tr.cfg[15:8]  = 8'd255;  // payload length
    tr.cfg[20:16] = 5'd1;    // frag_num
    tr.cfg[28:24] = 5'd1;    // seq_num

    gen2drv.put(tr);

    tr = new("1.5 3.1_drop_seq_zero_test");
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
        ////////////////////////////////////////////////////////////
    // 1.6 bird_local_seq_num_has_no_routing_effect_test
    ////////////////////////////////////////////////////////////

    // ----------------------------
    // Local packet 1
    // ----------------------------

    // Payload byte
    tr = new("1.6 bird_local_seq_num_has_no_routing_effect_test_pkt1_payload");
    tr.rst_n      = 1'b1;
    tr.in_vld     = 1'b1;
    tr.data_in    = 8'h44;
    tr.local_rdy  = 1'b1;
    tr.remote_rdy = 1'b1;

    tr.cfg        = 32'h0000_0000;
    tr.cfg[0]     = 1'b0;  // 0=local | 1=remote
    tr.cfg[15:8]  = 8'd1;  // payload length
    tr.cfg[20:16] = 5'd1;  // frag_num
    tr.cfg[28:24] = 5'd1;  // seq_num must be 1 for valid local packet

    gen2drv.put(tr);


    // CRC byte 1
    tr = new("1.6 bird_local_seq_num_has_no_routing_effect_test_pkt1_crc_1");
    tr.rst_n      = 1'b1;
    tr.in_vld     = 1'b1;
    tr.data_in    = 8'hA1;
    tr.local_rdy  = 1'b1;
    tr.remote_rdy = 1'b1;

    tr.cfg        = 32'h0000_0000;
    tr.cfg[0]     = 1'b0;  // 0=local | 1=remote
    tr.cfg[15:8]  = 8'd1;  // payload length
    tr.cfg[20:16] = 5'd1;  // frag_num
    tr.cfg[28:24] = 5'd1;  // seq_num

    gen2drv.put(tr);


    // CRC byte 2
    tr = new("1.6 bird_local_seq_num_has_no_routing_effect_test_pkt1_crc_2");
    tr.rst_n      = 1'b1;
    tr.in_vld     = 1'b1;
    tr.data_in    = 8'hA2;
    tr.local_rdy  = 1'b1;
    tr.remote_rdy = 1'b1;

    tr.cfg        = 32'h0000_0000;
    tr.cfg[0]     = 1'b0;  // 0=local | 1=remote
    tr.cfg[15:8]  = 8'd1;  // payload length
    tr.cfg[20:16] = 5'd1;  // frag_num
    tr.cfg[28:24] = 5'd1;  // seq_num

    gen2drv.put(tr);


    // ----------------------------
    // Local packet 2
    // ----------------------------

    // Payload byte
    tr = new("1.6 bird_local_seq_num_has_no_routing_effect_test_pkt2_payload");
    tr.rst_n      = 1'b1;
    tr.in_vld     = 1'b1;
    tr.data_in    = 8'h55;
    tr.local_rdy  = 1'b1;
    tr.remote_rdy = 1'b1;

    tr.cfg        = 32'h0000_0000;
    tr.cfg[0]     = 1'b0;  // 0=local | 1=remote
    tr.cfg[15:8]  = 8'd1;  // payload length
    tr.cfg[20:16] = 5'd1;  // frag_num
    tr.cfg[28:24] = 5'd1;  // seq_num must be 1 for valid local packet

    gen2drv.put(tr);


    // CRC byte 1
    tr = new("1.6 bird_local_seq_num_has_no_routing_effect_test_pkt2_crc_1");
    tr.rst_n      = 1'b1;
    tr.in_vld     = 1'b1;
    tr.data_in    = 8'hB1;
    tr.local_rdy  = 1'b1;
    tr.remote_rdy = 1'b1;

    tr.cfg        = 32'h0000_0000;
    tr.cfg[0]     = 1'b0;  // 0=local | 1=remote
    tr.cfg[15:8]  = 8'd1;  // payload length
    tr.cfg[20:16] = 5'd1;  // frag_num
    tr.cfg[28:24] = 5'd1;  // seq_num

    gen2drv.put(tr);


    // CRC byte 2
    tr = new("1.6 bird_local_seq_num_has_no_routing_effect_test_pkt2_crc_2");
    tr.rst_n      = 1'b1;
    tr.in_vld     = 1'b1;
    tr.data_in    = 8'hB2;
    tr.local_rdy  = 1'b1;
    tr.remote_rdy = 1'b1;

    tr.cfg        = 32'h0000_0000;
    tr.cfg[0]     = 1'b0;  // 0=local | 1=remote
    tr.cfg[15:8]  = 8'd1;  // payload length
    tr.cfg[20:16] = 5'd1;  // frag_num
    tr.cfg[28:24] = 5'd1;  // seq_num

    gen2drv.put(tr);

    ////////////////////////////////////////////////////////////
    //1.7  bird_local_not_remote_output_test
    ////////////////////////////////////////////////////////////

    // Payload byte 1
    tr = new("1.7 bird_local_not_remote_output_test_payload_1");
    tr.rst_n      = 1'b1;
    tr.in_vld     = 1'b1;
    tr.data_in    = 8'hE1;
    tr.local_rdy  = 1'b1;
    tr.remote_rdy = 1'b1;

    tr.cfg        = 32'h0000_0000;
    tr.cfg[0]     = 1'b0;  // 0=local | 1=remote
    tr.cfg[15:8]  = 8'd2;  // payload length
    tr.cfg[20:16] = 5'd1;  // frag_num
    tr.cfg[28:24] = 5'd1;  // seq_num

    gen2drv.put(tr);


    // Payload byte 2
    tr = new("1.7 bird_local_not_remote_output_test_payload_2");
    tr.rst_n      = 1'b1;
    tr.in_vld     = 1'b1;
    tr.data_in    = 8'hE2;
    tr.local_rdy  = 1'b1;
    tr.remote_rdy = 1'b1;

    tr.cfg        = 32'h0000_0000;
    tr.cfg[0]     = 1'b0;  // 0=local | 1=remote
    tr.cfg[15:8]  = 8'd2;  // payload length
    tr.cfg[20:16] = 5'd1;  // frag_num
    tr.cfg[28:24] = 5'd1;  // seq_num

    gen2drv.put(tr);


    // CRC byte 1
    tr = new("1.7 bird_local_not_remote_output_test_crc_1");
    tr.rst_n      = 1'b1;
    tr.in_vld     = 1'b1;
    tr.data_in    = 8'h0A;
    tr.local_rdy  = 1'b1;
    tr.remote_rdy = 1'b1;

    tr.cfg        = 32'h0000_0000;
    tr.cfg[0]     = 1'b0;  // 0=local | 1=remote
    tr.cfg[15:8]  = 8'd2;  // payload length
    tr.cfg[20:16] = 5'd1;  // frag_num
    tr.cfg[28:24] = 5'd1;  // seq_num

    gen2drv.put(tr);


    // CRC byte 2
    tr = new("1.7 bird_local_not_remote_output_test_crc_2");
    tr.rst_n      = 1'b1;
    tr.in_vld     = 1'b1;
    tr.data_in    = 8'h0B;
    tr.local_rdy  = 1'b1;
    tr.remote_rdy = 1'b1;

    tr.cfg        = 32'h0000_0000;
    tr.cfg[0]     = 1'b0;  // 0=local | 1=remote
    tr.cfg[15:8]  = 8'd2;  // payload length
    tr.cfg[20:16] = 5'd1;  // frag_num
    tr.cfg[28:24] = 5'd1;  // seq_num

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
