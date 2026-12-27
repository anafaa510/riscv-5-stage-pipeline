module cpu_pipe_tb;
    reg clk = 0, rst = 1;
    integer i;
    cpu_pipe dut (.clk(clk), .rst(rst));
    always #5 clk = ~clk;

    task check(input integer n, input [31:0] expected);
        if (dut.dm.mem[n] === expected) $display("PASS mem[%0d]=%0d", n, expected);
        else $display("FAIL mem[%0d]=%0d expected=%0d", n, dut.dm.mem[n], expected);
    endtask

    initial begin
        for (i = 0; i < 64; i = i + 1) dut.im.mem[i] = 32'h00000013; // NOPs

        dut.im.mem[0] = 32'h00C00093; // addi x1, x0, 12
        dut.im.mem[1] = 32'h00A00113; // addi x2, x0, 10
        dut.im.mem[2] = 32'h402081B3; // sub  x3, x1, x2
        dut.im.mem[3] = 32'h0020F233; // and  x4, x1, x2
        dut.im.mem[4] = 32'h0020E2B3; // or   x5, x1, x2
        dut.im.mem[5] = 32'h00112333; // slt  x6, x2, x1
        dut.im.mem[6] = 32'hFFC00393; // addi x7, x0, -4
        dut.im.mem[7] = 32'h0023A433; // slt  x8, x7, x2
        dut.im.mem[8] = 32'h00302023; // sw   x3, 0(x0)
        dut.im.mem[9] = 32'h00402223; // sw   x4, 4(x0)
        dut.im.mem[10] = 32'h00502423; // sw   x5, 8(x0)
        dut.im.mem[11] = 32'h00602623; // sw   x6, 12(x0)
        dut.im.mem[12] = 32'h00802823; // sw   x8, 16(x0)
        dut.im.mem[13] = 32'h0000006F; // jal  x0, 0

        #12 rst = 0;
        #500;
        check(0, 2);   // sub
        check(1, 8);   // and
        check(2, 14);  // or
        check(3, 1);   // slt
        check(4, 1);   // slt with a negative number
        $finish;
    end
endmodule