module mem_wb_tb;
    reg clk = 0, rst = 1;
    reg [2:0] ctl_m = 3'b101;
    reg [100:0] data_m = {32'd8, 32'd55, 32'd12, 5'd7};
    wire [2:0] ctl_w;
    wire [100:0] data_w;

    mem_wb dut (.clk(clk), .rst(rst),
        .reg_write_m(ctl_m[2]), .result_src_m(ctl_m[1:0]),
        .alu_y_m(data_m[100:69]), .mem_rd_m(data_m[68:37]),
        .pc_m(data_m[36:5]), .rd_m(data_m[4:0]),
        .reg_write_w(ctl_w[2]), .result_src_w(ctl_w[1:0]),
        .alu_y_w(data_w[100:69]), .mem_rd_w(data_w[68:37]),
        .pc_w(data_w[36:5]), .rd_w(data_w[4:0]));

    always #5 clk = ~clk;

    initial begin
        @(negedge clk);
        if (ctl_w === 0 && data_w === 0) $display("PASS reset");
        else $display("FAIL reset");
        rst = 0;
        @(negedge clk);
        if (ctl_w === ctl_m && data_w === data_m) $display("PASS load");
        else $display("FAIL load");
        $finish;
    end
endmodule