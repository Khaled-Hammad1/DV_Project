class Monitor;

  virtual my_interface vif;

  mailbox #(transaction) mon2scb;

  function new(
    virtual my_interface vif,
    mailbox #(transaction) mon2scb
  );
    this.vif = vif;
    this.mon2scb = mon2scb;
  endfunction


  task run();

    transaction tr;

    forever begin

      @(vif.mon_cb);

      tr = new();

      tr.rst_n      = vif.mon_cb.rst_n;
      tr.in_vld     = vif.mon_cb.in_vld;
      tr.in_rdy     = vif.mon_cb.in_rdy;
      tr.data_in    = vif.mon_cb.data_in;
      tr.cfg        = vif.mon_cb.cfg;

      tr.local_vld  = vif.mon_cb.local_vld;
      tr.local_rdy  = vif.mon_cb.local_rdy;
      tr.data_local = vif.mon_cb.data_local;

      tr.remote_vld   = vif.mon_cb.remote_vld;
      tr.remote_rdy   = vif.mon_cb.remote_rdy;
      tr.data_remote  = vif.mon_cb.data_remote;

      tr.drop_cnt   = vif.mon_cb.drop_cnt;

      mon2scb.put(tr);

    end

  endtask : run

endclass