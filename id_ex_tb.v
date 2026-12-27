module id_ex_tb;
    reg clk = 0, rst = 1, flush = 0;
    reg [9:0] ctl_d = 10'b1111111111;
    reg [127:0] data_d = {32'd4, 32'd10, 32'd20, 32'd5};
    reg [14:0] reg_d = {5'd1, 5'd2, 5'd3};
    wire [9:0] ctl_e;
    wire [127:0] data_e;
    wire [14:0] reg_e;

    id_ex dut (.clk(clk), .rst(rst), .flush(flush),
        .reg_write_d(ctl_d[9]), .alu_src_d(ctl_d[8]), .mem_write_d(ctl_d[7]),
        .branch_d(ctl_d[6]), .jump_d(ctl_d[5]),
        .result_src_d(ctl_d[4:3]), .alu_op_d(ctl_d[2:0]),
        .pc_d(data_d[127:96]), .rd1_d(data_d[95:64]),
        .rd2_d(data_d[63:32]), .imm_d(data_d[31:0]),
        .rs1_d(reg_d[14:10]), .rs2_d(reg_d[9:5]), .rd_d(reg_d[4:0]),
        .reg_write_e(ctl_e[9]), .alu_src_e(ctl_e[8]), .mem_write_e(ctl_e[7]),
        .branch_e(ctl_e[6]), .jump_e(ctl_e[5]),
        .result_src_e(ctl_e[4:3]), .alu_op_e(ctl_e[2:0]),
        .pc_e(data_e[127:96]), .rd1_e(data_e[95:64]),
        .rd2_e(data_e[63:32]), .imm_e(data_e[31:0]),
        .rs1_e(reg_e[14:10]), .rs2_e(reg_e[9:5]), .rd_e(reg_e[4:0]));

    always #5 clk = ~clk;

    task check(input ok);
        if (ok === 1'b1) $display("PASS");
        else $display("FAIL");
    endtask

    initial begin
        @(negedge clk) check(ctl_e === 0 && data_e === 0 && reg_e === 0);  // reset
        rst = 0;
        @(negedge clk) check(ctl_e === ctl_d && data_e === data_d && reg_e === reg_d);  // load
        flush = 1;
        @(negedge clk) check(ctl_e === 0 && data_e === 0 && reg_e === 0);  // flush
        $finish;
    end
endmodule