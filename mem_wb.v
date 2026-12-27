module mem_wb (
    input clk, rst,
    input reg_write_m,
    input [1:0] result_src_m,
    input [31:0] alu_y_m, mem_rd_m, pc_m,
    input [4:0] rd_m,
    output reg reg_write_w,
    output reg [1:0] result_src_w,
    output reg [31:0] alu_y_w, mem_rd_w, pc_w,
    output reg [4:0] rd_w
);
    always @(posedge clk)
        if (rst) begin
            {reg_write_w, result_src_w} <= 0;
            {alu_y_w, mem_rd_w, pc_w, rd_w} <= 0;
        end else begin
            {reg_write_w, result_src_w} <= {reg_write_m, result_src_m};
            {alu_y_w, mem_rd_w, pc_w, rd_w} <= {alu_y_m, mem_rd_m, pc_m, rd_m};
        end
endmodule