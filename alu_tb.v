// Code your testbench here
// or browse Examples
module alu_tb;
    reg  [31:0] a, b;
    reg  [2:0]  op;
    wire [31:0] y;
    wire zero;

    alu dut (.a(a), .b(b), .op(op), .y(y), .zero(zero));

    task check(input [31:0] ta, tb, input [2:0] top, input [31:0] expected);
        begin
            a = ta; b = tb; op = top;
            #10;
            if (y === expected && zero === (expected == 0))
                $display("PASS op=%b y=%0d", op, $signed(y));
            else
                $display("FAIL op=%b y=%0d expected=%0d", op, $signed(y), $signed(expected));
        end
    endtask

    initial begin
        check(5, 3, 3'b000, 8);      // add
        check(5, 5, 3'b001, 0);      // sub, zero flag
        check(12, 10, 3'b010, 8);    // and
        check(12, 10, 3'b011, 14);   // or
        check(-4, 2, 3'b101, 1);     // slt with a negative number
        check(2, -4, 3'b101, 0);
        $finish;
    end
endmodule