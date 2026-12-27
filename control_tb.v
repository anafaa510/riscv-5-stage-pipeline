module control_tb;
    reg  [6:0] opcode;
    reg  [2:0] funct3;
    reg        funct7b5;
    wire       reg_write, alu_src, mem_write, branch, jump;
    wire [1:0] result_src;
    wire [2:0] alu_op;

    control dut (.opcode(opcode), .funct3(funct3), .funct7b5(funct7b5),
                 .reg_write(reg_write), .alu_src(alu_src), .mem_write(mem_write),
                 .result_src(result_src), .branch(branch), .jump(jump),
                 .alu_op(alu_op));

    task check(input [6:0] o, input [2:0] f3, input f7, input [9:0] expected);
        reg [9:0] got;
        begin
            opcode = o; funct3 = f3; funct7b5 = f7; #10;
            got = {reg_write, alu_src, mem_write, result_src, branch, jump, alu_op};
            if (got === expected) $display("PASS opcode=%b funct3=%b", o, f3);
            else $display("FAIL opcode=%b got=%b expected=%b", o, got, expected);
        end
    endtask

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars;
        check(7'b0110011, 3'b000, 0, 10'b1_0_0_00_0_0_000); // add
        check(7'b0110011, 3'b000, 1, 10'b1_0_0_00_0_0_001); // sub
        check(7'b0110011, 3'b111, 0, 10'b1_0_0_00_0_0_010); // and
        check(7'b0110011, 3'b110, 0, 10'b1_0_0_00_0_0_011); // or
        check(7'b0110011, 3'b010, 0, 10'b1_0_0_00_0_0_101); // slt
        check(7'b0010011, 3'b000, 1, 10'b1_1_0_00_0_0_000); // addi
        check(7'b0000011, 3'b010, 0, 10'b1_1_0_01_0_0_000); // lw
        check(7'b0100011, 3'b010, 0, 10'b0_1_1_00_0_0_000); // sw
        check(7'b1100011, 3'b000, 0, 10'b0_0_0_00_1_0_001); // beq
        check(7'b1101111, 3'b000, 0, 10'b1_0_0_10_0_1_000); // jal
        $finish;
    end
endmodule