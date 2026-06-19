
class scoreboard;

  mailbox #(transaction) mon2scb;

  bird_coverage cov;

  int error_count;
  int local_checked;
  int remote_checked;
  int cycles_seen;

  bit [15:0] exp_drop_cnt;

  byte unsigned exp_local_q[$];
  bit [31:0]   exp_remote_q[$];

  typedef enum int {SB_IDLE, SB_LOCAL_PAYLOAD, SB_LOCAL_CRC, SB_REMOTE_PAYLOAD, SB_REMOTE_CRC, SB_SKIP} sb_state_e;
  sb_state_e sb_state;

  bit [31:0] latched_cfg;
  bit        cur_is_remote;
  bit [7:0]  cur_payload_len;
  bit [4:0]  cur_frag_num;
  bit [4:0]  cur_seq_num;
  int        bytes_left;
  int        crc_left;
  int        skip_left;

  byte unsigned cur_payload[$];

  // Remote accumulation model
  bit          remote_active;
  bit [4:0]    active_seq;
  int unsigned active_max_frag;
  bit          frag_seen[32];
  byte unsigned frag_payload[32][$];

  function new();
    cov = new();
    reset_model();
  endfunction

  function void reset_remote_state();
    remote_active   = 1'b0;
    active_seq      = 5'd0;
    active_max_frag = 0;
    for (int i = 0; i < 32; i++) begin
      frag_seen[i] = 1'b0;
      frag_payload[i].delete();
    end
  endfunction

  function void reset_model();
    exp_drop_cnt = 16'd0;
    exp_local_q.delete();
    exp_remote_q.delete();

    sb_state = SB_IDLE;
    latched_cfg     = 32'h0000_0000;
    cur_is_remote   = 1'b0;
    cur_payload_len = 8'd0;
    cur_frag_num    = 5'd0;
    cur_seq_num     = 5'd0;
    bytes_left      = 0;
    crc_left        = 0;
    skip_left       = 0;
    cur_payload.delete();

    reset_remote_state();
  endfunction

  function bit cfg_invalid(bit [31:0] c);
    bit inv;
    inv = 1'b0;

    if (c[7:1]   != 7'd0) inv = 1'b1;
    if (c[23:21] != 3'd0) inv = 1'b1;
    if (c[31:29] != 3'd0) inv = 1'b1;

    if (c[15:8]  == 8'd0) inv = 1'b1;
    if (c[20:16] == 5'd0) inv = 1'b1;
    if (c[28:24] == 5'd0) inv = 1'b1;

    if ((c[0] == 1'b0) && (c[20:16] != 5'd1)) inv = 1'b1;

    return inv;
  endfunction

  function bit all_frags_ready(int unsigned n);
    bit ok;
    ok = 1'b1;
    for (int f = 1; f <= 31; f++) begin
      if (f <= n) begin
        if (!frag_seen[f]) ok = 1'b0;
      end
    end
    return ok;
  endfunction

  function void push_remote_word_from_bytes(input byte unsigned bytes[$]);
    int idx;
    bit [31:0] word;

    idx = 0;
    while (idx < bytes.size()) begin
      word = 32'h0000_0000;
      for (int k = 0; k < 4; k++) begin
        if (idx < bytes.size()) begin
          word[8*k +: 8] = bytes[idx];
          idx++;
        end
      end
      exp_remote_q.push_back(word);
    end
  endfunction

  function void build_remote_output();
    byte unsigned merged[$];
    bit [15:0] crc;

    merged.delete();

    for (int f = 1; f <= active_max_frag; f++) begin
      if (!frag_seen[f]) begin
        exp_drop_cnt++;
        reset_remote_state();
        return;
      end

      for (int i = 0; i < frag_payload[f].size(); i++) begin
        merged.push_back(frag_payload[f][i]);
      end
    end

    crc = transaction::crc16_ccitt(merged);

    push_remote_word_from_bytes(merged);
    exp_remote_q.push_back({16'h0000, crc});

    reset_remote_state();
  endfunction

  function void finish_remote_fragment();
    if (!remote_active) begin
      remote_active   = 1'b1;
      active_seq      = cur_seq_num;
      active_max_frag = 0;
    end

    if (cur_seq_num != active_seq) begin
      exp_drop_cnt++;
      reset_remote_state();
      return;
    end

    frag_seen[cur_frag_num] = 1'b1;
    frag_payload[cur_frag_num].delete();

    for (int i = 0; i < cur_payload.size(); i++) begin
      frag_payload[cur_frag_num].push_back(cur_payload[i]);
    end

    if (cur_frag_num > active_max_frag)
      active_max_frag = cur_frag_num;

    if (all_frags_ready(active_max_frag)) begin
      build_remote_output();
    end
  endfunction

  function void start_new_fragment(transaction act);
    bit [31:0] c;
    c = act.cfg;

    latched_cfg     = c;
    cur_is_remote   = c[0];
    cur_payload_len = c[15:8];
    cur_frag_num    = c[20:16];
    cur_seq_num     = c[28:24];
    cur_payload.delete();

    if (cfg_invalid(c)) begin
      exp_drop_cnt++;

      if (remote_active && c[0]) begin
        reset_remote_state();
      end

      if (cur_payload_len > 0)
        skip_left = int'(cur_payload_len) - 1 + 2;
      else
        skip_left = 0;

      sb_state = (skip_left > 0) ? SB_SKIP : SB_IDLE;
      return;
    end

    if (!cur_is_remote && remote_active) begin
      exp_drop_cnt++;
      reset_remote_state();
    end

    if (cur_is_remote && remote_active && (cur_seq_num != active_seq)) begin
      exp_drop_cnt++;
      reset_remote_state();
    end

    if (!cur_is_remote) begin
      exp_local_q.push_back(act.data_in);
      bytes_left = int'(cur_payload_len) - 1;
      crc_left   = 2;

      if (bytes_left > 0) sb_state = SB_LOCAL_PAYLOAD;
      else                sb_state = SB_LOCAL_CRC;
    end else begin
      cur_payload.push_back(act.data_in);
      bytes_left = int'(cur_payload_len) - 1;
      crc_left   = 2;

      if (bytes_left > 0) sb_state = SB_REMOTE_PAYLOAD;
      else                sb_state = SB_REMOTE_CRC;
    end
  endfunction

  function void process_input(transaction act);
    if (!(act.in_vld && act.in_rdy)) begin
      return;
    end

    case (sb_state)
      SB_IDLE: begin
        start_new_fragment(act);
      end

      SB_LOCAL_PAYLOAD: begin
        exp_local_q.push_back(act.data_in);
        bytes_left--;
        if (bytes_left == 0) sb_state = SB_LOCAL_CRC;
      end

      SB_LOCAL_CRC: begin
        exp_local_q.push_back(act.data_in);
        crc_left--;
        if (crc_left == 0) sb_state = SB_IDLE;
      end

      SB_REMOTE_PAYLOAD: begin
        cur_payload.push_back(act.data_in);
        bytes_left--;
        if (bytes_left == 0) sb_state = SB_REMOTE_CRC;
      end

      SB_REMOTE_CRC: begin
        crc_left--;
        if (crc_left == 0) begin
          finish_remote_fragment();
          sb_state = SB_IDLE;
        end
      end

      SB_SKIP: begin
        skip_left--;
        if (skip_left <= 0) sb_state = SB_IDLE;
      end

      default: begin
        $error("[SCB] Unknown state");
        error_count++;
        sb_state = SB_IDLE;
      end
    endcase
  endfunction

  function void check_outputs(transaction act);
    bit exp_local_vld;
    bit exp_remote_vld;

    exp_local_vld  = (exp_local_q.size()  != 0);
    exp_remote_vld = (exp_remote_q.size() != 0);

    if (act.drop_cnt !== exp_drop_cnt) begin
      $error("[SCB][DROP] mismatch at cycle %0d | expected=%0d actual=%0d cfg=0x%08h state=%0d",
             cycles_seen, exp_drop_cnt, act.drop_cnt, act.cfg, sb_state);
      error_count++;
    end

    if (act.local_vld !== exp_local_vld) begin
      $error("[SCB][LOCAL_VLD] mismatch at cycle %0d | expected=%0b actual=%0b exp_q=%0d",
             cycles_seen, exp_local_vld, act.local_vld, exp_local_q.size());
      error_count++;
    end

    if (act.local_vld && (exp_local_q.size() != 0)) begin
      if (act.data_local !== exp_local_q[0]) begin
        $error("[SCB][LOCAL_DATA] mismatch at cycle %0d | expected=0x%02h actual=0x%02h",
               cycles_seen, exp_local_q[0], act.data_local);
        error_count++;
      end
    end

    if (act.local_vld && act.local_rdy) begin
      local_checked++;
      if (exp_local_q.size() != 0) void'(exp_local_q.pop_front());
      else begin
        $error("[SCB][LOCAL] DUT sent unexpected local byte 0x%02h", act.data_local);
        error_count++;
      end
    end

    if (act.remote_vld !== exp_remote_vld) begin
      $error("[SCB][REMOTE_VLD] mismatch at cycle %0d | expected=%0b actual=%0b exp_q=%0d",
             cycles_seen, exp_remote_vld, act.remote_vld, exp_remote_q.size());
      error_count++;
    end

    if (act.remote_vld && (exp_remote_q.size() != 0)) begin
      if (act.data_remote !== exp_remote_q[0]) begin
        $error("[SCB][REMOTE_DATA] mismatch at cycle %0d | expected=0x%08h actual=0x%08h",
               cycles_seen, exp_remote_q[0], act.data_remote);
        error_count++;
      end
    end

    if (act.remote_vld && act.remote_rdy) begin
      remote_checked++;
      if (exp_remote_q.size() != 0) void'(exp_remote_q.pop_front());
      else begin
        $error("[SCB][REMOTE] DUT sent unexpected remote word 0x%08h", act.data_remote);
        error_count++;
      end
    end
  endfunction

  task run();
    transaction act;

    forever begin
      mon2scb.get(act);
      cycles_seen++;
      cov.sample(act);

      if (!act.rst_n) begin
        if (act.local_vld !== 1'b0) begin
          $error("[SCB][RESET] local_vld should be 0 during reset");
          error_count++;
        end
        if (act.remote_vld !== 1'b0) begin
          $error("[SCB][RESET] remote_vld should be 0 during reset");
          error_count++;
        end
        if (act.drop_cnt !== 16'd0) begin
          $error("[SCB][RESET] drop_cnt should be 0 during reset, actual=%0d", act.drop_cnt);
          error_count++;
        end
        reset_model();
      end else begin
        check_outputs(act);
        process_input(act);
      end
    end
  endtask

  function void report();
    if (exp_local_q.size() != 0) begin
      $error("[SCB][FINAL] Local expected queue still has %0d bytes", exp_local_q.size());
      error_count++;
    end

    if (exp_remote_q.size() != 0) begin
      $error("[SCB][FINAL] Remote expected queue still has %0d words", exp_remote_q.size());
      error_count++;
    end

    if (remote_active) begin
      $error("[SCB][FINAL] Remote packet still incomplete at end of test; seq=%0d max_frag=%0d",
             active_seq, active_max_frag);
      error_count++;
    end

    $display("============================================================");
    $display("[SCB] Cycles checked             : %0d", cycles_seen);
    $display("[SCB] Local bytes checked        : %0d", local_checked);
    $display("[SCB] Remote words checked       : %0d", remote_checked);
    $display("[SCB] Expected final drop_cnt    : %0d", exp_drop_cnt);
    $display("[SCB] Functional coverage        : %0.2f%%", cov.get_coverage());
    $display("[SCB] Error count                : %0d", error_count);

    if (error_count == 0)
      $display("[SCB] TEST PASSED");
    else
      $display("[SCB] TEST FAILED");

    $display("============================================================");
  endfunction

endclass
