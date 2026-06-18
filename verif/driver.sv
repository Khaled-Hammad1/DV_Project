class Driver;

  virtual my_interface vif;

  mailbox #(transaction) gen2drv;
//   mailbox #(transaction) exp2scb;


  task drive_transaction(transaction tr);

//     transaction exp;

//     exp = tr.clone();
//     exp2scb.put(exp);

    @(vif.drv_cb);

    vif.drv_cb.rst_n      <= tr.rst_n;
    vif.drv_cb.in_vld     <= tr.in_vld;
    vif.drv_cb.data_in    <= tr.data_in;
    vif.drv_cb.cfg        <= tr.cfg;
    vif.drv_cb.local_rdy  <= tr.local_rdy;
    vif.drv_cb.remote_rdy <= tr.remote_rdy;

  endtask : drive_transaction


  task run();

    transaction tr;

    forever begin

      gen2drv.get(tr);

      if (tr == null) begin
        $display("[%0t] DRIVER received end-of-test marker", $time);
        break;
      end

      drive_transaction(tr);

    end

  endtask : run

endclass