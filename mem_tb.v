module mem_tb;
    reg clk = 0, we = 0;
    reg [31:0] pc, addr, wd;
    wire [31:0] instr, rd;

    imem im (.addr(pc), .instr(instr));
    dmem dm (.clk(clk), .we(we), .addr(addr), .wd(wd), .rd(rd));

    always #5 clk = ~clk;

    initial begin
        im.mem[0] = 32'h00500093;
        im.mem[1] = 32'hFFF00093;

        pc = 0; #1;
        if (instr === 32'h00500093) $display("PASS fetch 0");
        else $display("FAIL fetch 0");

        pc = 4; #1;
        if (instr === 32'hFFF00093) $display("PASS fetch 4");
        else $display("FAIL fetch 4");

        @(negedge clk) we = 1; addr = 8; wd = 25;
        @(negedge clk) we = 0; wd = 99;
        @(negedge clk);
        if (rd === 25) $display("PASS data memory");
        else $display("FAIL rd=%0d", rd);
        $finish;
    end
endmodule