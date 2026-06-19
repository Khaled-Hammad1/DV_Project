class scoreboard;

  mailbox #(transaction) mon2scb;
  bird_coverage cov;

  int error_count;
  int local_checked;
  int remote_checked;
  int cycles_seen;

  bit [15:0] exp_drop_cnt;

  byte unsigned exp_local_q[$];
  bit [31:0] exp_remote_q[$];

  typedef enum int {
    IDLE,
    LOCAL_PAYLOAD,
    LOCAL_CRC,
    REMOTE_PAYLOAD,
    REMOTE_CRC,
    SKIP_PACKET
  } state_t;

  state_t state;

  bit cur_remote;
  bit [7:0] cur_len;
  bit [4:0] cur_frag;
  bit [4:0] cur_seq;

  int bytes_left;
  int crc_left;
  int skip_left;

  byte unsigned cur_payload[$];

  bit remote_active;
  bit [4:0] active_seq;
  int unsigned max_frag;
  bit frag_seen[32];
  byte unsigned frag_payload[32][$];


  function new();
    cov = new();
    reset_model();
  endfunction


  function void clear_remote();
    remote_active = 1'b0;
    active_seq = 5'd0;
    max_frag = 0;

    for (int i = 0; i < 32; i++) begin
      frag_seen[i] = 1'b0;
      frag_payload[i].delete();
    end
  endfunction


  function void reset_model();
    exp_drop_cnt = 16'd0;

    exp_local_q.delete();
    exp_remote_q.delete();
    cur_payload.delete();

    state = IDLE;

    cur_remote = 1'b0;
    cur_len = 8'd0;
    cur_frag = 5'd0;
    cur_seq = 5'd0;

    bytes_left = 0;
    crc_left = 0;
    skip_left = 0;

    clear_remote();
  endfunction


  function bit bad_cfg(bit [31:0] cfg);
    if (cfg[7:1]   != 7'd0) return 1'b1;
    if (cfg[23:21] != 3'd0) return 1'b1;
    if (cfg[31:29] != 3'd0) return 1'b1;

    if (cfg[15:8]  == 8'd0) return 1'b1;
    if (cfg[20:16] == 5'd0) return 1'b1;
    if (cfg[28:24] == 5'd0) return 1'b1;

    if (cfg[0] == 1'b0 && cfg[20:16] != 5'd1) return 1'b1;

    return 1'b0;
  endfunction


  function bit frags_ready();
    for (int i = 1; i <= max_frag; i++) begin
      if (!frag_seen[i]) return 1'b0;
    end

    return 1'b1;
  endfunction


  function void push_remote_bytes(input byte unsigned data[$]);
    int i;
    bit [31:0] word;

    i = 0;

    while (i < data.size()) begin
      word = 32'h0;

      for (int b = 0; b < 4; b++) begin
        if (i < data.size()) begin
          word[8*b +: 8] = data[i];
          i++;
        end
      end

      exp_remote_q.push_back(word);
    end
  endfunction


  function void make_remote_output();
    byte unsigned merged[$];
    bit [15:0] crc;

    merged.delete();

    for (int f = 1; f <= max_frag; f++) begin
      if (!frag_seen[f]) begin
        exp_drop_cnt++;
        clear_remote();
        return;
      end

      for (int i = 0; i < frag_payload[f].size(); i++) begin
        merged.push_back(frag_payload[f][i]);
      end
    end

    crc = transaction::crc16_ccitt(merged);

    push_remote_bytes(merged);
    exp_remote_q.push_back({16'h0000, crc});

    clear_remote();
  endfunction


  function void finish_remote_fragment();
    if (!remote_active) begin
      remote_active = 1'b1;
      active_seq = cur_seq;
      max_frag = 0;
    end

    if (cur_seq != active_seq) begin
      exp_drop_cnt++;
      clear_remote();
      return;
    end

    frag_seen[cur_frag] = 1'b1;
    frag_payload[cur_frag].delete();

    for (int i = 0; i < cur_payload.size(); i++) begin
      frag_payload[cur_frag].push_back(cur_payload[i]);
    end

    if (cur_frag > max_frag)
      max_frag = cur_frag;

    if (frags_ready())
      make_remote_output();
  endfunction


  function void drop_current_packet(bit is_remote, int len);
    exp_drop_cnt++;

    if (remote_active && is_remote)
      clear_remote();

    if (len > 0)
      skip_left = len - 1 + 2;
    else
      skip_left = 0;

    if (skip_left > 0)
      state = SKIP_PACKET;
    else
      state = IDLE;
  endfunction


  function void start_packet(transaction tr);
    bit [31:0] cfg;

    cfg = tr.cfg;

    cur_remote = cfg[0];
    cur_len    = cfg[15:8];
    cur_frag   = cfg[20:16];
    cur_seq    = cfg[28:24];

    cur_payload.delete();

    if (bad_cfg(cfg)) begin
      drop_current_packet(cur_remote, int'(cur_len));
      return;
    end

    if (!cur_remote && remote_active) begin
      exp_drop_cnt++;
      clear_remote();
    end

    if (cur_remote && remote_active && cur_seq != active_seq) begin
      exp_drop_cnt++;
      clear_remote();
    end

    bytes_left = int'(cur_len) - 1;
    crc_left = 2;

    if (cur_remote) begin
      cur_payload.push_back(tr.data_in);

      if (bytes_left > 0)
        state = REMOTE_PAYLOAD;
      else
        state = REMOTE_CRC;
    end
    else begin
      exp_local_q.push_back(tr.data_in);

      if (bytes_left > 0)
        state = LOCAL_PAYLOAD;
      else
        state = LOCAL_CRC;
    end
  endfunction


  function void read_input(transaction tr);
    if (!(tr.in_vld && tr.in_rdy))
      return;

    case (state)

      IDLE: begin
        start_packet(tr);
      end

      LOCAL_PAYLOAD: begin
        exp_local_q.push_back(tr.data_in);
        bytes_left--;

        if (bytes_left == 0)
          state = LOCAL_CRC;
      end

      LOCAL_CRC: begin
        exp_local_q.push_back(tr.data_in);
        crc_left--;

        if (crc_left == 0)
          state = IDLE;
      end

      REMOTE_PAYLOAD: begin
        cur_payload.push_back(tr.data_in);
        bytes_left--;

        if (bytes_left == 0)
          state = REMOTE_CRC;
      end

      REMOTE_CRC: begin
        crc_left--;

        if (crc_left == 0) begin
          finish_remote_fragment();
          state = IDLE;
        end
      end

      SKIP_PACKET: begin
        skip_left--;

        if (skip_left <= 0)
          state = IDLE;
      end

      default: begin
        $error("[SCB] Bad state");
        error_count++;
        state = IDLE;
      end

    endcase
  endfunction


  function void check_drop(transaction tr);
    if (tr.drop_cnt !== exp_drop_cnt) begin
      $error("[SCB][DROP] cycle=%0d expected=%0d actual=%0d cfg=0x%08h",
             cycles_seen, exp_drop_cnt, tr.drop_cnt, tr.cfg);
      error_count++;
    end
  endfunction


  function void check_local(transaction tr);
    bit exp_vld;

    exp_vld = (exp_local_q.size() > 0);

    if (tr.local_vld !== exp_vld) begin
      $error("[SCB][LOCAL_VLD] cycle=%0d expected=%0b actual=%0b",
             cycles_seen, exp_vld, tr.local_vld);
      error_count++;
    end

    if (tr.local_vld && exp_vld) begin
      if (tr.data_local !== exp_local_q[0]) begin
        $error("[SCB][LOCAL_DATA] cycle=%0d expected=0x%02h actual=0x%02h",
               cycles_seen, exp_local_q[0], tr.data_local);
        error_count++;
      end
    end

    if (tr.local_vld && tr.local_rdy) begin
      local_checked++;

      if (exp_local_q.size() > 0)
        void'(exp_local_q.pop_front());
      else begin
        $error("[SCB][LOCAL] unexpected byte 0x%02h", tr.data_local);
        error_count++;
      end
    end
  endfunction


  function void check_remote(transaction tr);
    bit exp_vld;

    exp_vld = (exp_remote_q.size() > 0);

    if (tr.remote_vld !== exp_vld) begin
      $error("[SCB][REMOTE_VLD] cycle=%0d expected=%0b actual=%0b",
             cycles_seen, exp_vld, tr.remote_vld);
      error_count++;
    end

    if (tr.remote_vld && exp_vld) begin
      if (tr.data_remote !== exp_remote_q[0]) begin
        $error("[SCB][REMOTE_DATA] cycle=%0d expected=0x%08h actual=0x%08h",
               cycles_seen, exp_remote_q[0], tr.data_remote);
        error_count++;
      end
    end

    if (tr.remote_vld && tr.remote_rdy) begin
      remote_checked++;

      if (exp_remote_q.size() > 0)
        void'(exp_remote_q.pop_front());
      else begin
        $error("[SCB][REMOTE] unexpected word 0x%08h", tr.data_remote);
        error_count++;
      end
    end
  endfunction


  function void check_outputs(transaction tr);
    check_drop(tr);
    check_local(tr);
    check_remote(tr);
  endfunction


  task run();
    transaction tr;

    forever begin
      mon2scb.get(tr);
      cycles_seen++;

      cov.sample(tr);

      if (!tr.rst_n) begin
        if (tr.local_vld !== 1'b0) begin
          $error("[SCB][RESET] local_vld should be 0");
          error_count++;
        end

        if (tr.remote_vld !== 1'b0) begin
          $error("[SCB][RESET] remote_vld should be 0");
          error_count++;
        end

        if (tr.drop_cnt !== 16'd0) begin
          $error("[SCB][RESET] drop_cnt should be 0, actual=%0d", tr.drop_cnt);
          error_count++;
        end

        reset_model();
      end
      else begin
        check_outputs(tr);
        read_input(tr);
      end
    end
  endtask


  function void report();
    if (exp_local_q.size() != 0) begin
      $error("[SCB][FINAL] local queue still has %0d bytes", exp_local_q.size());
      error_count++;
    end

    if (exp_remote_q.size() != 0) begin
      $error("[SCB][FINAL] remote queue still has %0d words", exp_remote_q.size());
      error_count++;
    end

    if (remote_active) begin
      $error("[SCB][FINAL] remote packet not finished, seq=%0d max_frag=%0d",
             active_seq, max_frag);
      error_count++;
    end

    $display("============================================================");
    $display("[SCB] Cycles checked       : %0d", cycles_seen);
    $display("[SCB] Local bytes checked  : %0d", local_checked);
    $display("[SCB] Remote words checked : %0d", remote_checked);
    $display("[SCB] Final drop_cnt       : %0d", exp_drop_cnt);
    $display("[SCB] Functional coverage  : %0.2f%%", cov.get_coverage());
    $display("[SCB] Errors               : %0d", error_count);

    if (error_count == 0)
      $display("[SCB] TEST PASSED");
    else
      $display("[SCB] TEST FAILED");

    $display("============================================================");
  endfunction

endclass
