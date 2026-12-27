// Code your testbench here
// or browse Examples
module if_id_tb;
    reg clk = 0, rst = 1, stall = 0, flush = 0;
    reg [31:0] pc_f = 4, instr_f = 32'h00500093;
    wire [31:0] pc_d, instr_d;

    if_id dut (.clk(clk), .rst(rst), .stall(stall), .flush(flush),
               .pc_f(pc_f), .instr_f(instr_f), .pc_d(pc_d), .instr_d(instr_d));

    always #5 clk = ~clk;

    task check(input [31:0] epc, ei);
        begin
            @(negedge clk);
            if (pc_d === epc && instr_d === ei) $display("PASS");
            else $display("FAIL pc=%0d instr=%h", pc_d, instr_d);
        end
    endtask

    initial begin
        check(0, 32'h00000013);                  // reset
        rst = 0;
        check(4, 32'h00500093);                  // load
        stall = 1; pc_f = 8; instr_f = 32'hFFF00093;
        check(4, 32'h00500093);                  // held
        stall = 0;
        check(8, 32'hFFF00093);                  // moves on
        flush = 1;
        check(0, 32'h00000013);                  // flushed
        $finish;
    end
endmodule