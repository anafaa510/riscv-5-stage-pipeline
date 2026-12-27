module ex_mem_tb;
    reg clk = 0, rst = 1;
    reg [3:0] ctl_e = 4'b1101;
    reg [100:0] data_e = {32'd55, 32'd25, 32'd8, 5'd3};
    wire [3:0] ctl_m;
    wire [100:0] data_m;

    ex_mem dut (.clk(clk), .rst(rst),
        .reg_write_e(ctl_e[3]), .mem_write_e(ctl_e[2]), .result_src_e(ctl_e[1:0]),
        .alu_y_e(data_e[100:69]), .wd_e(data_e[68:37]),
        .pc_e(data_e[36:5]), .rd_e(data_e[4:0]),
        .reg_write_m(ctl_m[3]), .mem_write_m(ctl_m[2]), .result_src_m(ctl_m[1:0]),
        .alu_y_m(data_m[100:69]), .wd_m(data_m[68:37]),
        .pc_m(data_m[36:5]), .rd_m(data_m[4:0]));

    always #5 clk = ~clk;

    initial begin
        @(negedge clk);
        if (ctl_m === 0 && data_m === 0) $display("PASS reset");
        else $display("FAIL reset");
        rst = 0;
        @(negedge clk);
        if (ctl_m === ctl_e && data_m === data_e) $display("PASS load");
        else $display("FAIL load");
        $finish;
    end
endmodule