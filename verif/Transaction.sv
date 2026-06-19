class transaction;

  rand bit rst_n;
  rand bit in_vld;
  rand bit [7:0]  data_in;
  rand bit [31:0] cfg;
  rand bit local_rdy;
  rand bit remote_rdy;

  bit in_rdy;
  bit local_vld;
  bit [7:0]  data_local;
  bit [15:0] drop_cnt;
  bit remote_vld;
  bit [31:0] data_remote;

  string tr_name;

  byte unsigned payload[$];
  byte unsigned crc_bytes[$];
  bit expected_drop;
  
  rand bit cfg_should_be_valid;
  
  constraint c_default_drive {
    rst_n      == 1'b1;
    in_vld     == 1'b1;
    local_rdy  == 1'b1;
    remote_rdy == 1'b1;
  }

  constraint c_cfg_valid_or_invalid {

    if (cfg_should_be_valid) {

      cfg[7:1]   == 7'd0;
      cfg[23:21] == 3'd0;
      cfg[31:29] == 3'd0;

      cfg[15:8] inside {[1:4]};

      if (cfg[0] == 1'b0) {
        cfg[28:24] == 5'd1;
        cfg[20:16] == 5'd1;
      }

      else {
        cfg[28:24] inside {[1:31]};
        cfg[20:16] inside {[1:31]};
      }
    }

    else {

      cfg[15:8] inside {[0:4]};

      (
        cfg[7:1]   != 7'd0 ||
        cfg[23:21] != 3'd0 ||
        cfg[31:29] != 3'd0 ||
        cfg[15:8]  == 8'd0 ||
        (cfg[0] == 1'b0 && (cfg[28:24] != 5'd1 || cfg[20:16] != 5'd1)) ||
        (cfg[0] == 1'b1 && (cfg[28:24] == 5'd0 || cfg[20:16] == 5'd0))
      );
    }
  }

  function new(string name = "transaction");
    tr_name       = name;
    rst_n         = 1'b1;
    in_vld        = 1'b0;
    data_in       = 8'h00;
    cfg           = 32'h0000_0000;
    local_rdy     = 1'b1;
    remote_rdy    = 1'b1;
    in_rdy        = 1'b0;
    local_vld     = 1'b0;
    data_local    = 8'h00;
    drop_cnt      = 16'd0;
    remote_vld    = 1'b0;
    data_remote   = 32'h0000_0000;
    expected_drop = 1'b0;
  endfunction

  function bit is_local();
    return (cfg[0] == 1'b0);
  endfunction

  function bit is_remote();
    return (cfg[0] == 1'b1);
  endfunction

  function bit [7:0] payload_len();
    return cfg[15:8];
  endfunction

  function bit [4:0] frag_num();
    return cfg[20:16];
  endfunction

  function bit [4:0] seq_num();
    return cfg[28:24];
  endfunction

  function bit reserved_bits_nonzero();
    return (cfg[7:1]   != 7'd0) ||
           (cfg[23:21] != 3'd0) ||
           (cfg[31:29] != 3'd0);
  endfunction

  function bit invalid_cfg();
    if (reserved_bits_nonzero()) begin
      return 1'b1;
    end

    if (payload_len() == 8'd0) begin
      return 1'b1;
    end

    if (is_local()) begin
      if (seq_num()  != 5'd1) return 1'b1;
      if (frag_num() != 5'd1) return 1'b1;
    end
    else begin
      if (seq_num()  == 5'd0) return 1'b1;
      if (frag_num() == 5'd0) return 1'b1;
    end

    return 1'b0;
  endfunction

  function transaction copy_in();
    transaction c;
    c = new({tr_name, "_copy"});
    c.rst_n         = this.rst_n;
    c.in_vld        = this.in_vld;
    c.data_in       = this.data_in;
    c.cfg           = this.cfg;
    c.local_rdy     = this.local_rdy;
    c.remote_rdy    = this.remote_rdy;

    c.in_rdy        = this.in_rdy;
    c.local_vld     = this.local_vld;
    c.data_local    = this.data_local;
    c.drop_cnt      = this.drop_cnt;
    c.remote_vld    = this.remote_vld;
    c.data_remote   = this.data_remote;
	c.cfg_should_be_valid = this.cfg_should_be_valid;
    c.expected_drop = this.expected_drop;
    c.payload       = this.payload;
    c.crc_bytes     = this.crc_bytes;

    return c;
  endfunction

  function transaction clone();
    return copy_in();
  endfunction

  function void display(string tag = "");
    $display("[%s] %s | rst_n=%0b in_vld=%0b data_in=0x%02h cfg=0x%08h local_rdy=%0b remote_rdy=%0b | in_rdy=%0b local_vld=%0b data_local=0x%02h remote_vld=%0b data_remote=0x%08h drop_cnt=%0d expected_drop=%0b payload_size=%0d",
             tag, tr_name,
             rst_n, in_vld, data_in, cfg, local_rdy, remote_rdy,
             in_rdy, local_vld, data_local, remote_vld, data_remote,
             drop_cnt, expected_drop, payload.size());
  endfunction

endclass