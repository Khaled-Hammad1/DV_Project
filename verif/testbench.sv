// Code your testbench here
// or browse Examples

`timescale 1ns/1ps

module top_tb;
  
  logic clk;
  
  always #5 clk= ~clk;
  
  
  my_interface vif (clk);
  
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