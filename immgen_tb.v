module immgen_tb;
    reg  [31:0] instr;
    wire [31:0] imm;

    immgen dut (.instr(instr), .imm(imm));

    task check(input [31:0] i, input integer expected);
        begin
            instr = i; #10;
            if (imm === expected) $display("PASS imm=%0d", $signed(imm));
            else $display("FAIL got=%0d expected=%0d", $signed(imm), expected);
        end
    endtask

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars;
        check(32'h00500093, 5);    // addi x1, x0, 5
        check(32'hFFF00093, -1);   // addi x1, x0, -1
        check(32'h0020A423, 8);    // sw x2, 8(x1)
        check(32'hFE208EE3, -4);   // beq x1, x2, -4
        check(32'h010000EF, 16);   // jal x1, 16
        $finish;
    end
endmodule