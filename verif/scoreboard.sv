class scoreboard;

  mailbox #(transaction) exp2scb;
  mailbox #(transaction) mon2scb;

  byte unsigned exp_local_q[$];
  bit [31:0]    exp_remote_q[$];
  bit [15:0]    exp_drop_cnt;
  bit [15:0]    last_actual_drop_cnt;

  bit expected_done;
  int unsigned exp_packets;
  int unsigned actual_checks;
  int unsigned errors;

  bit remote_seen[1:31];
  byte unsigned remote_payload[1:31][$];
  int unsigned remote_total_frags;
  bit remote_active;
  bit [4:0] remote_seq_num;

  covergroup bird_cg with function sample(
    bit is_remote,
    bit is_drop,
    bit [7:0] len,
    bit [4:0] seq,
    bit [4:0] frag,
    bit reserved_nonzero
  );
    option.per_instance = 1;

 cp_type: coverpoint is_remote {
  bins local_pkt  = {0};
  bins remote_pkt = {1};
}

    cp_drop: coverpoint is_drop {
      bins valid_packet = {0};
      bins dropped      = {1};
    }

    cp_len: coverpoint len {
      bins zero  = {0};
      bins one   = {1};
      bins other = {[2:255]};
    }

    cp_seq: coverpoint seq {
      bins zero = {0};
      bins one  = {1};
      bins many = {[2:31]};
    }

    cp_frag: coverpoint frag {
      bins zero = {0};
      bins one  = {1};
      bins many = {[2:31]};
    }

    cp_reserved: coverpoint reserved_nonzero {
      bins clean    = {0};
      bins non_zero = {1};
    }

    type_x_drop: cross cp_type, cp_drop;
  endgroup

  function new();
    bird_cg = new();
    reset_model();
  endfunction

function void reset_remote_model();
  remote_active      = 1'b0;
  remote_total_frags = 0;
  remote_seq_num     = 5'd0;

  for (int i = 1; i <= 31; i++) begin
    remote_seen[i] = 1'b0;
    remote_payload[i].delete();
  end
endfunction

  function void reset_model();
    exp_local_q.delete();
    exp_remote_q.delete();
    exp_drop_cnt          = 16'd0;
    last_actual_drop_cnt  = 16'd0;
    expected_done         = 1'b0;
    exp_packets           = 0;
    actual_checks         = 0;
    errors                = 0;
    reset_remote_model();
  endfunction

  function automatic bit [15:0] crc16_ccitt_bytes(input byte unsigned bytes[$]);
    bit [15:0] crc;
    crc = 16'hFFFF;

    foreach (bytes[i]) begin
      crc ^= {bytes[i], 8'h00};
      for (int b = 0; b < 8; b++) begin
        if (crc[15]) crc = (crc << 1) ^ 16'h1021;
        else         crc = (crc << 1);
      end
    end

    return crc;
  endfunction

  function automatic void pack_bytes_to_words(
    input byte unsigned bytes[$],
    ref bit [31:0] words[$]
  );
    int i;
    int k;
    bit [31:0] w;

    i = 0;
    while (i < bytes.size()) begin
      w = 32'h0000_0000;
      for (k = 0; k < 4; k++) begin
        if (i < bytes.size()) begin
          w[8*k +: 8] = bytes[i];
          i++;
        end
      end
      words.push_back(w);
    end
  endfunction

  function bit remote_all_ready();
    if (!remote_active) begin
      return 1'b0;
    end

    for (int f = 1; f <= remote_total_frags; f++) begin
      if (!remote_seen[f]) begin
        return 1'b0;
      end
    end

    return 1'b1;
  endfunction

  function void build_remote_output_if_complete();
    byte unsigned merged[$];
    bit [31:0] packed_words[$];
    bit [15:0] crc;

    if (!remote_all_ready()) begin
      return;
    end

    merged.delete();
    packed_words.delete();

    for (int f = 1; f <= remote_total_frags; f++) begin
      foreach (remote_payload[f][i]) begin
        merged.push_back(remote_payload[f][i]);
      end
    end

    pack_bytes_to_words(merged, packed_words);
    foreach (packed_words[i]) begin
      exp_remote_q.push_back(packed_words[i]);
    end

    crc = crc16_ccitt_bytes(merged);
    exp_remote_q.push_back({16'h0000, crc});

    reset_remote_model();
  endfunction

  function void build_expected(transaction exp);
    bird_cg.sample(exp.is_remote(), exp.expected_drop, exp.payload_len(),
                   exp.seq_num(), exp.frag_num(), exp.reserved_bits_nonzero());

    exp_packets++;

    if (exp.expected_drop) begin
      exp_drop_cnt++;
      reset_remote_model();
      $display("[SCB] Expected DROP packet: %s cfg=0x%08h expected_drop_cnt=%0d",
               exp.tr_name, exp.cfg, exp_drop_cnt);
      return;
    end

    if (exp.is_local()) begin
      foreach (exp.payload[i]) begin
        exp_local_q.push_back(exp.payload[i]);
      end
      foreach (exp.crc_bytes[i]) begin
        exp_local_q.push_back(exp.crc_bytes[i]);
      end
      $display("[SCB] Expected LOCAL packet: %s bytes=%0d",
               exp.tr_name, exp.payload.size() + exp.crc_bytes.size());
    end
    else begin
  if (exp.seq_num() < 1 || exp.seq_num() > 31 ||
      exp.frag_num() < 1 || exp.frag_num() > 31) begin
    exp_drop_cnt++;
    reset_remote_model();
    return;
  end

  if (!remote_active) begin
    remote_active      = 1'b1;
    remote_seq_num     = exp.seq_num();
    remote_total_frags = 0;
  end
  else begin
    if (exp.seq_num() != remote_seq_num) begin
      exp_drop_cnt++;
      reset_remote_model();
      $display("[SCB] Expected DROP remote packet: mismatched SEQ_NUM old=%0d new=%0d",
               remote_seq_num, exp.seq_num());
      return;
    end
  end
	// MAX FRAG
  if (exp.frag_num() > remote_total_frags) begin
    remote_total_frags = exp.frag_num();
  end

  remote_seen[exp.frag_num()] = 1'b1;
  remote_payload[exp.frag_num()].delete();

  foreach (exp.payload[i]) begin
    remote_payload[exp.frag_num()].push_back(exp.payload[i]);
  end

  build_remote_output_if_complete();

  $display("[SCB] Expected REMOTE packet: %s seq=%0d frag=%0d payload_bytes=%0d",
           exp.tr_name, exp.seq_num(), exp.frag_num(), exp.payload.size());
end
  endfunction

  task process_expected();
    transaction exp;

    forever begin
      exp2scb.get(exp);

      if (exp == null) begin
        expected_done = 1'b1;
        $display("[SCB] Received expected end marker. Expected packets=%0d", exp_packets);
        break;
      end

      build_expected(exp);
    end
  endtask

  task compare_local_byte(byte unsigned actual);
    byte unsigned expected;

    actual_checks++;

    if (exp_local_q.size() == 0) begin
      errors++;
      $error("[SCB] Unexpected LOCAL output byte actual=0x%02h", actual);
      return;
    end

    expected = exp_local_q.pop_front();

    if (actual !== expected) begin
      errors++;
      $error("[SCB] LOCAL mismatch | expected=0x%02h actual=0x%02h", expected, actual);
    end
    else begin
      $display("[SCB] LOCAL PASS | data=0x%02h", actual);
    end
  endtask

  task compare_remote_word(bit [31:0] actual);
    bit [31:0] expected;

    actual_checks++;

    if (exp_remote_q.size() == 0) begin
      errors++;
      $error("[SCB] Unexpected REMOTE output word actual=0x%08h", actual);
      return;
    end

    expected = exp_remote_q.pop_front();

    if (actual !== expected) begin
      errors++;
      $error("[SCB] REMOTE mismatch | expected=0x%08h actual=0x%08h", expected, actual);
    end
    else begin
      $display("[SCB] REMOTE PASS | data=0x%08h", actual);
    end
  endtask

  task process_actual();
    transaction act;
    int unsigned done_cycles;
    int unsigned max_done_cycles;

    done_cycles     = 0;
    max_done_cycles = 500;

    forever begin
      mon2scb.get(act);

      if (!act.rst_n) begin
        last_actual_drop_cnt = 16'd0;
        continue;
      end

      last_actual_drop_cnt = act.drop_cnt;

      if (act.local_vld && act.local_rdy) begin
        compare_local_byte(act.data_local);
      end

      if (act.remote_vld && act.remote_rdy) begin
        compare_remote_word(act.data_remote);
      end

      if (expected_done) begin
        done_cycles++;

        if ((exp_local_q.size() == 0 && exp_remote_q.size() == 0 && done_cycles >= 30) ||
            (done_cycles >= max_done_cycles)) begin

          if (exp_local_q.size() != 0) begin
            errors++;
            $error("[SCB] Simulation ended with %0d expected LOCAL bytes not observed",
                   exp_local_q.size());
          end

          if (exp_remote_q.size() != 0) begin
            errors++;
            $error("[SCB] Simulation ended with %0d expected REMOTE words not observed",
                   exp_remote_q.size());
          end

          if (last_actual_drop_cnt !== exp_drop_cnt) begin
            errors++;
            $error("[SCB] DROP_CNT mismatch at end | expected=%0d actual=%0d",
                   exp_drop_cnt, last_actual_drop_cnt);
          end
          else begin
            $display("[SCB] DROP_CNT PASS | drop_cnt=%0d", last_actual_drop_cnt);
          end

          $display("[SCB] SUMMARY | expected_packets=%0d checks=%0d errors=%0d coverage=%0.2f%%",
                   exp_packets, actual_checks, errors, bird_cg.get_coverage());

          if (errors == 0) begin
            $display("[SCB] TEST PASSED");
          end
          else begin
            $display("[SCB] TEST FAILED");
          end

          $finish;
        end
      end
    end
  endtask

  task run();
    fork
      process_expected();
      process_actual();
    join
  endtask

endclass
