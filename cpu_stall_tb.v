module cpu_pipe_tb;
    reg clk = 0, rst = 1;
    integer i;
    cpu_pipe dut (.clk(clk), .rst(rst));
    always #5 clk = ~clk;

    initial begin
        for (i = 0; i < 64; i = i + 1) dut.im.mem[i] = 32'h00000013; // NOPs

        dut.im.mem[0] = 32'h01900093; // addi x1, x0, 25
        dut.im.mem[1] = 32'h00102023; // sw   x1, 0(x0)
        dut.im.mem[2] = 32'h00002103; // lw   x2, 0(x0)
        dut.im.mem[3] = 32'h002101B3; // add  x3, x2, x2   (uses x2 at once)
        dut.im.mem[4] = 32'h00302223; // sw   x3, 4(x0)
        dut.im.mem[5] = 32'h0000006F; // jal  x0, 0

        #12 rst = 0;
        #300;
        if (dut.dm.mem[1] === 50) $display("PASS result=50");
        else $display("FAIL result=%0d", dut.dm.mem[1]);
        $finish;
    end
endmodule