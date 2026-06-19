class Generator;

  mailbox #(transaction) gen2drv;
  int number_of_tests;

  function new(int number_of_tests = 10);
    this.number_of_tests = number_of_tests;
  endfunction

  function bit [31:0] make_cfg(bit traffic_type,
                               bit [7:0] payload_len,
                               bit [4:0] frag_num,
                               bit [4:0] seq_num);
    bit [31:0] c;
    c = 32'h0000_0000;
    c[0]     = traffic_type;
    c[15:8]  = payload_len;
    c[20:16] = frag_num;
    c[28:24] = seq_num;
    return c;
  endfunction

  task put_cycle(string name,
                 bit rst_n,
                 bit in_vld,
                 bit [7:0] data,
                 bit [31:0] cfg,
                 bit local_rdy = 1'b1,
                 bit remote_rdy = 1'b1);
    transaction tr;
    tr = new(name);
    tr.rst_n      = rst_n;
    tr.in_vld     = in_vld;
    tr.data_in    = data;
    tr.cfg        = cfg;
    tr.local_rdy  = local_rdy;
    tr.remote_rdy = remote_rdy;
    gen2drv.put(tr);
  endtask

  task idle(int n, bit local_rdy = 1'b1, bit remote_rdy = 1'b1);
    for (int i = 0; i < n; i++) begin
      put_cycle("idle", 1'b1, 1'b0, 8'h00,
                make_cfg(1'b0, 8'd1, 5'd1, 5'd1), local_rdy, remote_rdy);
    end
  endtask

  task reset_cycles(int n);
    for (int i = 0; i < n; i++) begin
      put_cycle("reset", 1'b0, 1'b0, 8'h00,
                make_cfg(1'b0, 8'd1, 5'd1, 5'd1), 1'b1, 1'b1);
    end
  endtask

  // CHANGE: Full fragment sender. cfg stays stable for all payload and CRC bytes.
  task send_fragment(string name,
                     bit traffic_type,
                     bit [4:0] seq_num,
                     bit [4:0] frag_num,
                     input byte unsigned payload[$],
                     bit local_rdy = 1'b1,
                     bit remote_rdy = 1'b1,
                     bit [31:0] forced_cfg = 32'hFFFF_FFFF);
    bit [31:0] cfg;
    bit [15:0] crc;
    bit [7:0] plen;

    plen = payload.size();

    if (forced_cfg === 32'hFFFF_FFFF)
      cfg = make_cfg(traffic_type, plen, frag_num, seq_num);
    else
      cfg = forced_cfg;

    // Invalid PAYLOAD_LEN=0 has no real payload byte in the spec.
    // We still send one dummy beat so the DUT can sample cfg and count the drop once.
    if (payload.size() == 0) begin
      put_cycle({name, "_len0_dummy"}, 1'b1, 1'b1, 8'h00, cfg, local_rdy, remote_rdy);
      return;
    end

    crc = transaction::crc16_ccitt(payload);

    foreach (payload[i]) begin
      put_cycle({name, "_payload"}, 1'b1, 1'b1, payload[i], cfg, local_rdy, remote_rdy);
    end

    // CRC is sent MSB then LSB. Local must forward these unchanged.
    put_cycle({name, "_crc_hi"}, 1'b1, 1'b1, crc[15:8], cfg, local_rdy, remote_rdy);
    put_cycle({name, "_crc_lo"}, 1'b1, 1'b1, crc[7:0],  cfg, local_rdy, remote_rdy);
  endtask

  task send_end();
    transaction tr;
    tr = new("END_SIM");
    tr.end_sim = 1'b1;
    gen2drv.put(tr);
  endtask

  task run();
    byte unsigned p[$];
    bit [31:0] bad_cfg;
    int len;
    bit [4:0] seq_rand;

    $display("[GEN] Starting directed tests");

    // 1) Reset behavior
    reset_cycles(4);
    idle(2);

    // 2) Local min payload, SEQ_NUM=2 valid according to spec.
    // CHANGE: This catches the old wrong rule that forced local SEQ_NUM==1.
    p.delete();
    p.push_back(8'h5A);
    send_fragment("local_min_seq2_valid", 1'b0, 5'd2, 5'd1, p);
    idle(4);

    // 3) Local payload + CRC forwarding.
    p.delete();
    p.push_back(8'hAA); p.push_back(8'hBB); p.push_back(8'hCC); p.push_back(8'hDD);
    send_fragment("local_crc_forward", 1'b0, 5'd1, 5'd1, p);
    idle(8);

    // 4) Local max payload length 255.
    p.delete();
    for (int i = 0; i < 255; i++) p.push_back(i);
    send_fragment("local_max_payload", 1'b0, 5'd31, 5'd1, p);
    idle(20);

    // 5) Drop: local FRAG_NUM > 1.
    p.delete();
    p.push_back(8'h77);
    send_fragment("drop_local_frag_gt1", 1'b0, 5'd1, 5'd2, p);
    idle(4);

    // 6) Drop: remote SEQ_NUM == 0.
    p.delete();
    p.push_back(8'hA5);
    send_fragment("drop_remote_seq_zero", 1'b1, 5'd0, 5'd1, p);
    idle(4);

    // 7) Drop: remote FRAG_NUM == 0.
    p.delete();
    p.push_back(8'hA6);
    send_fragment("drop_remote_frag_zero", 1'b1, 5'd3, 5'd0, p);
    idle(4);

    // 8) Drop: reserved bits [7:1] non-zero.
    p.delete();
    p.push_back(8'h11);
    bad_cfg = make_cfg(1'b0, 8'd1, 5'd1, 5'd1);
    bad_cfg[3] = 1'b1;
    send_fragment("drop_reserved_7_1", 1'b0, 5'd1, 5'd1, p, 1'b1, 1'b1, bad_cfg);
    idle(4);

    // 9) Drop: reserved bits [23:21] non-zero.
    p.delete();
    p.push_back(8'h22);
    bad_cfg = make_cfg(1'b1, 8'd1, 5'd1, 5'd4);
    bad_cfg[21] = 1'b1;
    send_fragment("drop_reserved_23_21", 1'b1, 5'd4, 5'd1, p, 1'b1, 1'b1, bad_cfg);
    idle(4);

    // 10) Drop: reserved bits [31:29] non-zero.
    p.delete();
    p.push_back(8'h33);
    bad_cfg = make_cfg(1'b1, 8'd1, 5'd1, 5'd5);
    bad_cfg[31] = 1'b1;
    send_fragment("drop_reserved_31_29", 1'b1, 5'd5, 5'd1, p, 1'b1, 1'b1, bad_cfg);
    idle(4);

    // 11) Drop: PAYLOAD_LEN == 0.
    p.delete();
    bad_cfg = make_cfg(1'b1, 8'd0, 5'd1, 5'd6);
    send_fragment("drop_payload_len_zero", 1'b1, 5'd6, 5'd1, p, 1'b1, 1'b1, bad_cfg);
    idle(4);

    // 12) Remote single fragment.
    p.delete();
    p.push_back(8'h10); p.push_back(8'h20); p.push_back(8'h30);
    send_fragment("remote_single_fragment", 1'b1, 5'd7, 5'd1, p);
    idle(8);

    // 13) Remote two fragments out of order: frag2 then frag1.
    p.delete();
    p.push_back(8'hCC); p.push_back(8'hDD);
    send_fragment("remote_out_of_order_frag2", 1'b1, 5'd8, 5'd2, p);
    idle(2);
    p.delete();
    p.push_back(8'hAA); p.push_back(8'hBB);
    send_fragment("remote_out_of_order_frag1", 1'b1, 5'd8, 5'd1, p);
    idle(10);

    // 14) Mismatched SEQ while another packet is active.
    p.delete();
    p.push_back(8'h01);
    send_fragment("remote_active_seq9_frag3", 1'b1, 5'd9, 5'd3, p);
    idle(2);
    p.delete();
    p.push_back(8'h02);
    send_fragment("remote_mismatch_seq10_frag1", 1'b1, 5'd10, 5'd1, p);
    idle(10);

    // 15) Local packet while remote packet incomplete.
    p.delete();
    p.push_back(8'h03);
    send_fragment("remote_active_seq11_frag2", 1'b1, 5'd11, 5'd2, p);
    idle(2);
    p.delete();
    p.push_back(8'h44);
    send_fragment("local_arrives_during_remote_active", 1'b0, 5'd12, 5'd1, p);
    idle(10);

    // 16) Local output backpressure.
    p.delete();
    p.push_back(8'hE1); p.push_back(8'hE2);
    send_fragment("local_backpressure_packet", 1'b0, 5'd13, 5'd1, p, 1'b0, 1'b1);
    idle(5, 1'b0, 1'b1);
    idle(10, 1'b1, 1'b1);

    // 17) Remote output backpressure.
    p.delete();
    p.push_back(8'hF1); p.push_back(8'hF2); p.push_back(8'hF3); p.push_back(8'hF4);
    send_fragment("remote_backpressure_packet", 1'b1, 5'd14, 5'd1, p, 1'b1, 1'b0);
    idle(5, 1'b1, 1'b0);
    idle(10, 1'b1, 1'b1);

    // 18) Reset in the middle of a packet.
    p.delete();
    p.push_back(8'h99); p.push_back(8'h88); p.push_back(8'h77);
    // send first byte manually then reset before packet ends
    put_cycle("reset_mid_packet_first_byte", 1'b1, 1'b1, 8'h99,
              make_cfg(1'b0, 8'd3, 5'd1, 5'd15), 1'b1, 1'b1);
    reset_cycles(2);
    idle(4);

    // Random valid traffic for extra coverage.
    $display("[GEN] Starting %0d random valid packets", number_of_tests);
    repeat (number_of_tests) begin
      p.delete();
      len = $urandom_range(1, 8);
      for (int i = 0; i < len; i++) p.push_back($urandom_range(0, 255));

      if ($urandom_range(0, 1) == 0) begin
        seq_rand = $urandom_range(1, 31);
        send_fragment("random_local", 1'b0, seq_rand, 5'd1, p);
      end else begin
        seq_rand = $urandom_range(1, 31);
        send_fragment("random_remote_single", 1'b1, seq_rand, 5'd1, p);
      end
      idle(3);
    end

    idle(50);
    send_end();
    $display("[GEN] Finished all stimulus");
  endtask

endclass

