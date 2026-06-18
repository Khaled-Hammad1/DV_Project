
`timescale 1ns/1ps

module top_tb;
  
  logic clk;
  
  always #5 clk= ~clk;
  
  
  my_interface vif (clk);
  
   bird dut (
    .clk         (clk),
    .rst_n       (vif.rst_n),
    .in_vld      (vif.in_vld),
    .in_rdy      (vif.in_rdy),
    .data_in     (vif.data_in),
    .cfg         (vif.cfg),
    .drop_cnt    (vif.drop_cnt),
    .local_vld   (vif.local_vld),
    .local_rdy   (vif.local_rdy),
    .data_local  (vif.data_local),
    .remote_vld  (vif.remote_vld),
    .remote_rdy  (vif.remote_rdy),
    .data_remote (vif.data_remote)
  );

  test t;
  
  initial begin
    clk =0;
    t=new();
    t.vif=vif;
    
    t.build();
    t.connect();
    t.run();
    
    
  end
  
  
endmodule 
