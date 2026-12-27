module control (
    input      [6:0] opcode,
    input      [2:0] funct3,
    input            funct7b5,   // instr[30]
    output reg       reg_write, alu_src, mem_write,
    output reg [1:0] result_src, // 00 ALU, 01 memory, 10 PC+4
    output reg       branch, jump,
    output reg [2:0] alu_op
);
    always @(*) begin
        reg_write = 0; alu_src = 0; mem_write = 0;
        result_src = 2'b00; branch = 0; jump = 0; alu_op = 3'b000;

        case (opcode)
            7'b0110011: begin        // add, sub, and, or, slt
                reg_write = 1;
                case (funct3)
                    3'b000: alu_op = funct7b5 ? 3'b001 : 3'b000;
                    3'b111: alu_op = 3'b010;
                    3'b110: alu_op = 3'b011;
                    3'b010: alu_op = 3'b101;
                    default: reg_write = 0;
                endcase
            end
            7'b0010011: begin reg_write = 1; alu_src = 1; end                     // addi
            7'b0000011: begin reg_write = 1; alu_src = 1; result_src = 2'b01; end // lw
            7'b0100011: begin mem_write = 1; alu_src = 1; end                     // sw
            7'b1100011: begin branch = 1; alu_op = 3'b001; end                    // beq
            7'b1101111: begin reg_write = 1; jump = 1; result_src = 2'b10; end    // jal
            default: ;
        endcase
    end
endmodule