module cpu_pipe_tb;
    reg clk = 0, rst = 1;
    integer i;
    cpu_pipe dut (.clk(clk), .rst(rst));
    always #5 clk = ~clk;

    initial begin
        for (i = 0; i < 64; i = i + 1) dut.im.mem[i] = 32'h00000013; // NOPs

        dut.im.mem[0] = 32'h00000093; // addi x1, x0, 0
        dut.im.mem[1] = 32'h00100113; // addi x2, x0, 1
        dut.im.mem[2] = 32'h00B00193; // addi x3, x0, 11
        dut.im.mem[3] = 32'h00310863; // beq  x2, x3, +16
        dut.im.mem[4] = 32'h002080B3; // add  x1, x1, x2
        dut.im.mem[5] = 32'h00110113; // addi x2, x2, 1
        dut.im.mem[6] = 32'hFF5FF06F; // jal  x0, -12
        dut.im.mem[7] = 32'h00102023; // sw   x1, 0(x0)
        dut.im.mem[8] = 32'h0000006F; // jal  x0, 0

        #12 rst = 0;
        #2000;
        if (dut.dm.mem[0] === 55) $display("PASS sum=55");
        else $display("FAIL sum=%0d", dut.dm.mem[0]);
        $finish;
    end
endmodule