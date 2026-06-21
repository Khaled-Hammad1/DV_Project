class Generator;

  mailbox #(transaction) gen2drv;
  mailbox #(transaction) exp2scb;

  int number_of_tests;

  function new(int number_of_tests = 0);
    this.number_of_tests = number_of_tests;
  endfunction

  function bit [31:0] make_cfg(bit remote,int payload_len,int seq_num,int frag_num);
    bit [31:0] cfg;
    cfg = 32'h0000_0000;
    cfg[0] = remote;
    cfg[15:8] = payload_len[7:0];
    cfg[20:16] = frag_num[4:0];
    cfg[28:24] = seq_num[4:0];
    return cfg;
  endfunction

task send_input_byte(string name,bit in_vld,bit [7:0] data,bit [31:0] cfg,bit local_rdy  = 1'b1,bit remote_rdy = 1'b1,bit rst_n = 1'b1);

  transaction tr;
  tr = new(name);

  tr.rst_n = rst_n;
  tr.in_vld = in_vld;
  tr.data_in = data;
  tr.cfg = cfg;
  tr.local_rdy = local_rdy;
  tr.remote_rdy = remote_rdy;

  gen2drv.put(tr.copy_in());

endtask

task send_idle_cycles(int n = 1);
  repeat (n) begin
    send_input_byte("idle", 1'b0, 8'h00, 32'h0000_0000, 1'b1, 1'b1);
  end
endtask
  task send_expected_packet(string name,bit [31:0] cfg,input byte unsigned  payload[$],input byte unsigned crc_bytes[$]);
    transaction exp;
    exp = new(name);
    exp.rst_n = 1'b1;
    exp.in_vld = 1'b1;
    exp.cfg = cfg;
    exp.local_rdy = 1'b1;
    exp.remote_rdy = 1'b1;
    exp.payload = payload;
    exp.crc_bytes = crc_bytes;
    exp.expected_drop = exp.invalid_cfg();
    exp2scb.put(exp.copy_in());
  endtask

  task send_packet_cfg(string name,bit [31:0] cfg,input byte unsigned  payload[$],input byte unsigned  crc_bytes[$]);
    send_expected_packet(name, cfg, payload, crc_bytes);

    foreach (payload[i]) begin
      send_input_byte($sformatf("%s_payload_%0d", name, i),
                      1'b1, payload[i], cfg, 1'b1, 1'b1);
    end

    send_input_byte({name, "crc0"}, 1'b1, crc_bytes[0], cfg, 1'b1, 1'b1);
    send_input_byte({name, "crc1"}, 1'b1, crc_bytes[1], cfg, 1'b1, 1'b1);

    send_idle_cycles(1);
  endtask


  
task bird_drop_reserved_bits_7_1_nonzero_test();

  bit [31:0] cfg;
  byte unsigned payload[$];
  byte unsigned crc_bytes[$];

  cfg = make_cfg(1'b0, 4, 1, 1);

  cfg[7:1] = 7'b000_0001;

  payload = '{8'hAA, 8'hBB, 8'hCC, 8'hDD};
  crc_bytes = '{8'h12, 8'h34};

  send_packet_cfg("bird_drop_reserved_bits_7_1_nonzero_test",cfg,payload,
                  crc_bytes);

endtask
  
task bird_drop_reserved_bits_23_21_nonzero_test();

  bit [31:0] cfg;
  byte unsigned payload[$];
  byte unsigned crc_bytes[$];

  cfg = make_cfg(1'b0, 4, 1, 1);

  cfg[23:21] = 3'b001;

  payload = '{8'h10, 8'h20, 8'h30, 8'h40};
  crc_bytes = '{8'h56, 8'h78};

  send_packet_cfg("bird_drop_reserved_bits_23_21_nonzero_test",cfg,payload,
crc_bytes);

endtask
  
task bird_drop_reserved_bits_31_29_nonzero_test();

  bit [31:0] cfg;
  byte unsigned payload[$];
  byte unsigned crc_bytes[$];

  cfg = make_cfg(1'b0, 4, 1, 1);

  cfg[31:29] = 3'b001;

  payload = '{8'h91, 8'h92, 8'h93, 8'h94};
  crc_bytes = '{8'hAB, 8'hCD};

  send_packet_cfg("bird_drop_reserved_bits_31_29_nonzero_test",cfg,payload,
crc_bytes);

endtask  
  
task drop_seq_zero_test();

  bit [31:0] cfg;
  byte unsigned payload[$];
  byte unsigned crc_bytes[$];

  cfg = make_cfg(1'b1, 4, 0, 1);

  payload = '{8'h10, 8'h20, 8'h30, 8'h40};
  crc_bytes = '{8'hAA, 8'hBB};

  send_packet_cfg("drop_seq_zero_test",cfg,payload,
crc_bytes);
endtask

  
task bird_local_min_payload_test();

  bit [31:0] cfg;
  byte unsigned payload[$];
  byte unsigned crc_bytes[$];

  
  cfg = make_cfg(1'b0, 1, 1, 1);

  payload = '{8'hA5};

  crc_bytes = '{8'h5A, 8'hC3};

  send_packet_cfg("bird_local_min_payload_test",
                  cfg,
                  payload,
                  crc_bytes);

endtask


task bird_local_max_payload_test();

  bit [31:0] cfg;
  byte unsigned payload[$];
  byte unsigned crc_bytes[$];

  cfg = make_cfg(1'b0, 255, 1, 1);

  for (int i = 0; i < 255; i++) begin
    payload.push_back(byte'(i));
  end

  crc_bytes = '{8'hAB, 8'hCD};

  send_packet_cfg("bird_local_max_payload_test",cfg, payload,crc_bytes);

endtask
  


task bird_remote_single_fragment_test();

  bit [31:0] cfg;
  byte unsigned payload[$];
  byte unsigned crc_bytes[$];

  cfg = make_cfg(1'b1, 4, 1, 1);

  
  payload = '{8'h11, 8'h22, 8'h33, 8'h44};

  crc_bytes = '{8'hAA, 8'h55};

  send_packet_cfg("bird_remote_single_fragment_test",cfg,payload, crc_bytes);

endtask



task bird_remote_two_fragments_in_order_test();

  bit [31:0] cfg_frag1;
  bit [31:0] cfg_frag2;

  byte unsigned payload_frag1[$];
  byte unsigned payload_frag2[$];

  byte unsigned crc_frag1[$];
  byte unsigned crc_frag2[$];


  cfg_frag1 = make_cfg(1'b1, 4, 2, 1);


  cfg_frag2 = make_cfg(1'b1, 4, 2, 2);

  payload_frag1 = '{8'h11, 8'h22, 8'h33, 8'h44};
  payload_frag2 = '{8'h55, 8'h66, 8'h77, 8'h88};

  crc_frag1 = '{8'hA1, 8'hB1};
  crc_frag2 = '{8'hA2, 8'hB2};

  send_packet_cfg("bird_remote_two_fragments_in_order_test_frag1",cfg_frag1,payload_frag1,crc_frag1);

  send_packet_cfg("bird_remote_two_fragments_in_order_test_frag2",cfg_frag2,payload_frag2,crc_frag2);

endtask




task drop_frag_zero_test();

  bit [31:0] cfg;
  byte unsigned payload[$];
  byte unsigned crc_bytes[$];

  cfg = make_cfg(1'b1, 4, 1, 0);

  payload = '{8'h11, 8'h22, 8'h33, 8'h44};
  crc_bytes = '{8'hCC, 8'hDD};

  send_packet_cfg("drop_frag_zero_test",cfg,payload, crc_bytes);

endtask


  
task remote_rdy_low_backpressure_test();

  bit [31:0] cfg;
  byte unsigned payload[$];
  byte unsigned crc_bytes[$];


  cfg = make_cfg(1'b1, 4, 1, 1);

  payload   = '{8'h12, 8'h34, 8'h56, 8'h78};
  crc_bytes = '{8'h9A, 8'hBC};

  
  send_expected_packet("remote_rdy_low_backpressure_test",
                       cfg,
                       payload,
                       crc_bytes);


  foreach (payload[i]) begin
    send_input_byte($sformatf("remote_rdy_low_backpressure_test_payload_%0d", i),
                    1'b1,
                    payload[i],
                    cfg,
                    1'b1,   
                    1'b0); 
  end

  send_input_byte("remote_rdy_low_backpressure_test_crc_0",
                  1'b1,
                  crc_bytes[0],
                  cfg,
                  1'b1,
                  1'b0);

  send_input_byte("remote_rdy_low_backpressure_test_crc_1",
                  1'b1,
                  crc_bytes[1],
                  cfg,
                  1'b1,
                  1'b0);


  repeat (3) begin
    send_input_byte("remote_rdy_low_backpressure_test_hold",
                    1'b0,
                    8'h00,
                    32'h0000_0000,
                    1'b1,
                    1'b0);
  end

 
  repeat (8) begin
    send_input_byte("remote_rdy_low_backpressure_test_release",
                    1'b0,
                    8'h00,
                    32'h0000_0000,
                    1'b1,
                    1'b1);
  end

endtask




task local_rdy_low_backpressure_test();

  bit [31:0] cfg;
  byte unsigned payload[$];
  byte unsigned crc_bytes[$];

 
  cfg = make_cfg(1'b0, 4, 1, 1);

  payload   = '{8'hA1, 8'hB2, 8'hC3, 8'hD4};
  crc_bytes = '{8'hE5, 8'hF6};

 
  send_expected_packet("local_rdy_low_backpressure_test",
                       cfg,
                       payload,
                       crc_bytes);

  
  foreach (payload[i]) begin
    send_input_byte($sformatf("local_rdy_low_backpressure_test_payload_%0d", i),
                    1'b1,
                    payload[i],
                    cfg,
                    1'b0,  
                    1'b1);  
  end

  send_input_byte("local_rdy_low_backpressure_test_crc_0",
                  1'b1,
                  crc_bytes[0],
                  cfg,
                  1'b0,
                  1'b1);

  send_input_byte("local_rdy_low_backpressure_test_crc_1",
                  1'b1,
                  crc_bytes[1],
                  cfg,
                  1'b0,
                  1'b1);

 
  repeat (3) begin
    send_input_byte("local_rdy_low_backpressure_test_hold",
                    1'b0,
                    8'h00,
                    32'h0000_0000,
                    1'b0,
                    1'b1);
  end

 
  repeat (8) begin
    send_input_byte("local_rdy_low_backpressure_test_release",
                    1'b0,
                    8'h00,
                    32'h0000_0000,
                    1'b1,
                    1'b1);
  end

endtask
  
task drop_payload_len_zero_test();

  bit [31:0] cfg;
  byte unsigned payload[$];
  byte unsigned crc_bytes[$];

  cfg = make_cfg(1'b0, 0, 1, 1);

 
  payload = {};

 
  crc_bytes = '{8'h55, 8'h66};

  send_packet_cfg("drop_payload_len_zero_test",
                  cfg,
                  payload,
                  crc_bytes);

endtask
  
  
task bird_remote_fragments_out_of_order_test();

  bit [31:0] cfg_frag1;
  bit [31:0] cfg_frag2;

  byte unsigned payload_frag1[$];
  byte unsigned payload_frag2[$];

  byte unsigned crc_frag1[$];
  byte unsigned crc_frag2[$];

 
  cfg_frag1 = make_cfg(1'b1, 4, 2, 1);
  cfg_frag2 = make_cfg(1'b1, 4, 2, 2);

  payload_frag1 = '{8'h21, 8'h22, 8'h23, 8'h24};
  payload_frag2 = '{8'h31, 8'h32, 8'h33, 8'h34};

  crc_frag1 = '{8'hC1, 8'hD1};
  crc_frag2 = '{8'hC2, 8'hD2};


  send_packet_cfg("bird_remote_fragments_out_of_order_test_frag2",
                  cfg_frag2,
                  payload_frag2,
                  crc_frag2);

  send_packet_cfg("bird_remote_fragments_out_of_order_test_frag1",
                  cfg_frag1,
                  payload_frag1,
                  crc_frag1);

endtask

task reset_behavior_test();


  send_input_byte("reset_behavior_test_reset_0",
                  1'b0,
                  8'h00,
                  32'h0000_0000,
                  1'b1,
                  1'b1,
                  1'b0);

  send_input_byte("reset_behavior_test_reset_1",
                  1'b0,
                  8'h00,
                  32'h0000_0000,
                  1'b1,
                  1'b1,
                  1'b0);

  send_input_byte("reset_behavior_test_reset_2",
                  1'b0,
                  8'h00,
                  32'h0000_0000,
                  1'b1,
                  1'b1,
                  1'b0);

  send_idle_cycles(2);

endtask
  
task in_vld_low_no_transfer_test();

  bit [31:0] cfg;

  cfg = make_cfg(1'b0, 4, 1, 1);


  send_input_byte("in_vld_low_no_transfer_test_byte_0",1'b0,8'hAA,
                  cfg,
                  1'b1,
                  1'b1);

  send_input_byte("in_vld_low_no_transfer_test_byte_1",
                  1'b0,
                  8'hBB,
                  cfg,
                  1'b1,
                  1'b1);

  send_input_byte("in_vld_low_no_transfer_test_byte_2",
                  1'b0,
                  8'hCC,
                  cfg,
                  1'b1,
                  1'b1);

  send_input_byte("in_vld_low_no_transfer_test_byte_3",
                  1'b0,
                  8'hDD,
                  cfg,
                  1'b1,
                  1'b1);


  send_input_byte("in_vld_low_no_transfer_test_crc_0",
                  1'b0,
                  8'h12,
                  cfg,
                  1'b1,
                  1'b1);

  send_input_byte("in_vld_low_no_transfer_test_crc_1",
                  1'b0,
                  8'h34,
                  cfg,
                  1'b1,
                  1'b1);

  send_idle_cycles(2);

endtask
  
task local_crc_forward_test();

  bit [31:0] cfg;
  byte unsigned payload[$];
  byte unsigned crc_bytes[$];

  cfg = make_cfg(1'b0, 4, 1, 1);

  payload = '{8'hAA, 8'hBB, 8'hCC, 8'hDD};

  crc_bytes = '{8'h12, 8'h34};

  send_packet_cfg("local_crc_forward_test",
                  cfg,
                  payload,
                  crc_bytes);

endtask
  
task drop_local_seq_num_not_one_test();//BUG

  bit [31:0] cfg;
  byte unsigned payload[$];
  byte unsigned crc_bytes[$];


  cfg = make_cfg(1'b0, 4, 2, 1);

  payload = '{8'h11, 8'h22, 8'h33, 8'h44};
  crc_bytes = '{8'h55, 8'h66};


  send_packet_cfg("drop_local_seq_num_not_one_test",
                  cfg,
                  payload,
                  crc_bytes);

endtask
task bird_drop_local_frag_num_not_one_test();

  bit [31:0] cfg;
  byte unsigned payload[$];
  byte unsigned crc_bytes[$];

  cfg = make_cfg(1'b0, 4, 1, 2);

  payload   = '{8'h41, 8'h42, 8'h43, 8'h44};
  crc_bytes = '{8'h45, 8'h46};

  send_packet_cfg("bird_drop_local_frag_num_not_one_test",
                  cfg,
                  payload,
                  crc_bytes);

endtask

task bird_cfg_all_reserved_bits_toggle_test();

  bit [31:0] cfg;
  byte unsigned payload[$];
  byte unsigned crc_bytes[$];

  payload   = '{8'hFF};
  crc_bytes = '{8'h00, 8'hFF};

  cfg = make_cfg(1'b0, 1, 1, 1);
  cfg[7:1] = 7'h7F;
  send_packet_cfg("bird_cfg_reserved_7_1_all_ones_test", cfg, payload, crc_bytes);

  cfg = make_cfg(1'b0, 1, 1, 1);
  cfg[23:21] = 3'b111;
  send_packet_cfg("bird_cfg_reserved_23_21_all_ones_test", cfg, payload, crc_bytes);

  cfg = make_cfg(1'b0, 1, 1, 1);
  cfg[31:29] = 3'b111;
  send_packet_cfg("bird_cfg_reserved_31_29_all_ones_test", cfg, payload, crc_bytes);

  cfg = make_cfg(1'b1, 1, 31, 0);
  send_packet_cfg("bird_cfg_seq_high_bits_toggle_test", cfg, payload, crc_bytes);

  cfg = make_cfg(1'b1, 1, 0, 31);
  send_packet_cfg("bird_cfg_frag_high_bits_toggle_test", cfg, payload, crc_bytes);

endtask

  

task bird_remote_31_fragments_reverse_order_test();

  bit [31:0] cfg;
  byte unsigned payload[$];
  byte unsigned crc_bytes[$];

  crc_bytes = '{8'hCA, 8'hFE};

  for (int f = 31; f >= 1; f--) begin
    payload.delete();
    payload.push_back(byte'((f * 8'h07) ^ 8'hA5));

    cfg = make_cfg(1'b1, 1, 31, f);

    send_packet_cfg($sformatf("bird_remote_31_fragments_reverse_order_frag_%0d", f),
                    cfg,
                    payload,
                    crc_bytes);
  end

endtask

task drop_counter_toggle_burst_test(int n = 64);

  bit [31:0] cfg;
  byte unsigned payload[$];
  byte unsigned crc_bytes[$];

  payload   = '{8'h5A};
  crc_bytes = '{8'hA5, 8'h3C};

  for (int i = 0; i < n; i++) begin
    cfg = make_cfg(1'b0, 1, 2, 1);
    send_packet_cfg($sformatf("drop_counter_toggle_burst_%0d", i),
                    cfg,
                    payload,
                    crc_bytes);
  end

endtask
task remote_data_upper_toggle_small_test();

  bit [31:0] cfg;
  byte unsigned payload[$];
  byte unsigned crc_bytes[$];

  for (int p = 0; p < 4; p++) begin

    payload.delete();
    crc_bytes.delete();

    case (p)
      0: payload = '{8'h00, 8'hFF, 8'h55, 8'hAA};
      1: payload = '{8'hFF, 8'h00, 8'hAA, 8'h55};
      2: payload = '{8'h0F, 8'hF0, 8'h33, 8'hCC};
      default: payload = '{8'hF0, 8'h0F, 8'hCC, 8'h33};
    endcase

    crc_bytes.push_back(byte'(8'hA5 ^ p[7:0]));
    crc_bytes.push_back(byte'(8'h5A ^ p[7:0]));

    cfg = make_cfg(1'b1, 6, 1, 1);

    send_packet_cfg($sformatf("remote_data_upper_toggle_smalltest%0d", p),
                    cfg,
                    payload,
                    crc_bytes);

    send_idle_cycles(4);

  end
endtask
task fsm_payload_to_idle_reset_test();

  bit [31:0] cfg;

  cfg = make_cfg(
    1'b1,   // remote
    4,      // PAYLOAD_LEN = 4, so it enters RX_PAYLOAD
    1,      // SEQ_NUM = 1
    4       // FRAG_NUM = 4
  );

 
  send_input_byte(
    "fsm_payload_to_idle_reset_first_payload",
    1'b1,
    8'hA1,
    cfg,
    1'b1,
    1'b1
  );

  
  send_input_byte(
    "fsm_payload_to_idle_reset_second_payload",
    1'b1,
    8'hB2,
    cfg,
    1'b1,
    1'b1
  );

  
  send_input_byte(
    "fsm_payload_to_idle_reset_assert_reset_0",
    1'b0,
    8'h00,
    32'h0000_0000,
    1'b1,
    1'b1,
    1'b0
  );

  send_input_byte(
    "fsm_payload_to_idle_reset_assert_reset_1",
    1'b0,
    8'h00,
    32'h0000_0000,
    1'b1,
    1'b1,
    1'b0
  );

  send_input_byte(
    "fsm_payload_to_idle_reset_release_reset_0",
    1'b0,
    8'h00,
    32'h0000_0000,
    1'b1,
    1'b1,
    1'b1
  );

  send_input_byte(
    "fsm_payload_to_idle_reset_release_reset_1",
    1'b0,
    8'h00,
    32'h0000_0000,
    1'b1,
    1'b1,
    1'b1
  );

  send_idle_cycles(2);

endtask

task random_valid_local_pass_test(int n = 5);

  transaction tr;
  byte unsigned payload[$];
  byte unsigned crc[$];
  bit [31:0] cfg;

  for (int k = 0; k < n; k++) begin

    tr = new($sformatf("random_valid_local_passtest%0d", k));

    if (!tr.randomize() with {
      cfg_should_be_valid == 1'b1;
      cfg[0] == 1'b0;   
    }) begin
      $display("[GEN] Randomization failed in random_valid_local_pass_test");
      $finish;
    end

    cfg = tr.cfg;

    payload.delete();
    crc.delete();

    for (int i = 0; i < tr.payload_len(); i++) begin
      payload.push_back($urandom_range(0, 255));
    end

    crc.push_back(8'h00);
    crc.push_back(8'h00);

    send_packet_cfg(tr.tr_name,cfg,payload,crc);

  end
  endtask

  task run();
    reset_behavior_test();
    in_vld_low_no_transfer_test();
    local_crc_forward_test();
    bird_local_min_payload_test();
    bird_local_max_payload_test();
    drop_local_seq_num_not_one_test();//bug
    bird_remote_single_fragment_test();//bug
    bird_remote_two_fragments_in_order_test();//bug
    bird_remote_fragments_out_of_order_test();
    drop_seq_zero_test();//bug
    drop_frag_zero_test();//bug
    drop_payload_len_zero_test();
    bird_drop_reserved_bits_7_1_nonzero_test();//bug
    bird_drop_reserved_bits_23_21_nonzero_test();//bug
    bird_drop_reserved_bits_31_29_nonzero_test();//bug
    local_rdy_low_backpressure_test();//bug
    remote_rdy_low_backpressure_test();//bug
    drop_local_seq_num_not_one_test();//bug
    bird_drop_local_frag_num_not_one_test();
    bird_cfg_all_reserved_bits_toggle_test();
    bird_remote_31_fragments_reverse_order_test();
    remote_data_upper_toggle_small_test();
    fsm_payload_to_idle_reset_test();
    drop_counter_toggle_burst_test(64);


    random_valid_local_pass_test(100);

    // End markers.
    exp2scb.put(null);
    gen2drv.put(null);
  endtask

endclass
