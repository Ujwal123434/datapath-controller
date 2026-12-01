`timescale 1ns / 1ps

module ADD (out, in1, in2); 
  input [15:0] in1, in2; 
  output reg [15:0] out; 
  
  always @(*) 
    out = in1 + in2; 
endmodule 