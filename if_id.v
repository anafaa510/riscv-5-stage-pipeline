// Code your design here
module if_id (
    input             clk, rst, stall, flush,
    input      [31:0] pc_f, instr_f,
    output reg [31:0] pc_d, instr_d
);
    always @(posedge clk)
        if (rst || flush) begin
            pc_d <= 0;
            instr_d <= 32'h00000013;   // NOP
        end else if (!stall) begin
            pc_d <= pc_f;
            instr_d <= instr_f;
        end
endmodule