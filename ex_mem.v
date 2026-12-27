module ex_mem (
    input clk, rst,
    input reg_write_e, mem_write_e,
    input [1:0] result_src_e,
    input [31:0] alu_y_e, wd_e, pc_e,
    input [4:0] rd_e,
    output reg reg_write_m, mem_write_m,
    output reg [1:0] result_src_m,
    output reg [31:0] alu_y_m, wd_m, pc_m,
    output reg [4:0] rd_m
);
    always @(posedge clk)
        if (rst) begin
            {reg_write_m, mem_write_m, result_src_m} <= 0;
            {alu_y_m, wd_m, pc_m, rd_m} <= 0;
        end else begin
            {reg_write_m, mem_write_m, result_src_m} <=
                {reg_write_e, mem_write_e, result_src_e};
            {alu_y_m, wd_m, pc_m, rd_m} <= {alu_y_e, wd_e, pc_e, rd_e};
        end
endmodule