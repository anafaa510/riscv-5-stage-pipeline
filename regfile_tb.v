// Code your testbench here
// or browse Examples
module regfile_tb;
    reg clk = 0, we;
    reg [4:0] rs1, rs2, rd;
    reg [31:0] wd;
    wire [31:0] rd1, rd2;

    regfile dut (.clk(clk), .we(we), .rs1(rs1), .rs2(rs2),
                 .rd(rd), .wd(wd), .rd1(rd1), .rd2(rd2));

    always #5 clk = ~clk;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars;

        @(negedge clk) we = 1; rd = 5; wd = 25;
        @(negedge clk) rd = 0; wd = 99;
        @(negedge clk) we = 0; rd = 5; wd = 77;
        @(negedge clk) rs1 = 5; rs2 = 0;
        #1;
        if (rd1 === 25 && rd2 === 0) $display("PASS");
        else $display("FAIL rd1=%0d rd2=%0d", rd1, rd2);
        $finish;
    end
endmodule