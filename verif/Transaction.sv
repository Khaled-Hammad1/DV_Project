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


  function new(string name = "transaction");
    tr_name = name;
  endfunction


  function bit reserved_bits_nonzero();
    return (cfg[7:1]    != 0) ||
           (cfg[23:21]  != 0) ||
           (cfg[31:29]  != 0);
  endfunction


  function bit is_local();
    return (cfg[0] == 1'b0);
  endfunction


  function bit is_remote();
    return (cfg[0] == 1'b1);
  endfunction


  function bit valid_payload_len();
    return (cfg[15:8] inside {[1:255]});
  endfunction


  function bit valid_seq_num();
    return (cfg[28:24] != 0);
  endfunction


  function bit valid_frag_num();
    return (cfg[20:16] != 0);
  endfunction


  function bit [4:0] frag_num(); 
    return cfg[20:16];
  endfunction


  function bit [4:0] seq_num(); 
    return cfg[28:24];
  endfunction


  function bit [7:0] payload_len(); 
    return cfg[15:8];
  endfunction


  function bit invalid_cfg();
    return reserved_bits_nonzero() ||
           !valid_payload_len()    ||
           !valid_seq_num()        ||
           !valid_frag_num();
  endfunction


  function bit expected_local_vld();
    if (in_vld && in_rdy && is_local() && !invalid_cfg() && frag_num() == 5'd1) 
      return 1'b1;
    else
      return 1'b0;
  endfunction : expected_local_vld


  function bit [7:0] expected_data_local();
    if (expected_local_vld())
      return data_in;
    else
      return 8'h00;
  endfunction : expected_data_local


  function bit [15:0] expected_drop_cnt(bit [15:0] prv_drop_cnt);

    if (!rst_n) begin 
      expected_drop_cnt = 16'd0;
    end

    else if (!(in_vld && in_rdy)) begin 
      expected_drop_cnt = prv_drop_cnt;
    end

    else if (invalid_cfg()) begin
      expected_drop_cnt = prv_drop_cnt + 16'd1;
    end

    else if (is_local() && frag_num() != 5'd1) begin 
      expected_drop_cnt = prv_drop_cnt + 16'd1;
    end

    else begin
      expected_drop_cnt = prv_drop_cnt;
    end

  endfunction : expected_drop_cnt


  function transaction copy_in(); 
    transaction c;

    c = new({tr_name, "_copy"});

    c.rst_n      = this.rst_n;
    c.in_vld     = this.in_vld;
    c.data_in    = this.data_in;
    c.cfg        = this.cfg;
    c.local_rdy  = this.local_rdy;
    c.remote_rdy = this.remote_rdy;

    c.in_rdy      = this.in_rdy;       
    c.local_vld   = this.local_vld;    
    c.data_local  = this.data_local;   
    c.drop_cnt    = this.drop_cnt;     
    c.remote_vld  = this.remote_vld;   
    c.data_remote = this.data_remote;  

    return c;
  endfunction


  function transaction clone();
    transaction c;

    c = new({tr_name, "_clone"});

    c.rst_n      = this.rst_n;
    c.in_vld     = this.in_vld;
    c.data_in    = this.data_in;
    c.cfg        = this.cfg;
    c.local_rdy  = this.local_rdy;
    c.remote_rdy = this.remote_rdy;

    c.in_rdy      = this.in_rdy;
    c.local_vld   = this.local_vld;
    c.data_local  = this.data_local;
    c.drop_cnt    = this.drop_cnt;
    c.remote_vld  = this.remote_vld;
    c.data_remote = this.data_remote;

    return c;
  endfunction


  function void display(string tag = "");
    $display("[%s] %s | rst_n=%0b in_vld=%0b data_in=0x%0h cfg=0x%08h local_rdy=%0b remote_rdy=%0b | in_rdy=%0b local_vld=%0b data_local=0x%0h remote_vld=%0b data_remote=0x%08h drop_cnt=%0d",
             tag, tr_name,
             rst_n, in_vld, data_in, cfg, local_rdy, remote_rdy,
             in_rdy, local_vld, data_local, remote_vld, data_remote, drop_cnt);
  endfunction

endclass