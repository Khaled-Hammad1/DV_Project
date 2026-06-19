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

  
  task run();


    // End markers.
    exp2scb.put(null);
    gen2drv.put(null);
  endtask

endclass