`timescale 1ns / 1ps

module MUL_test;

    reg [15:0] data_in;
    reg clk, start;

    wire done, eqz;
    wire LdA, LdB, LdP, clrP, decB;

    MUL_datapath DP ( eqz, LdA, LdB, LdP, clrP, decB, data_in, clk );

    controller CON ( LdA, LdB, LdP, clrP, decB, done, clk, eqz, start);

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        start = 1'b0;
        data_in = 16'd0;

        #3 start = 1'b1;
        #14 data_in = 16'd17;
        #10 data_in = 16'd5;

        #500 $finish;
    end

    initial begin
        $monitor("Time=%0t data_in=%0d product=%0d done=%b eqz=%b",
                 $time, data_in, DP.Y, done, eqz);
        $dumpfile("mul.vcd");
        $dumpvars(0, MUL_test);
    end

endmodule
