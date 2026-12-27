module alu (
    input  [31:0] a, b,
    input  [2:0]  op,
    output reg [31:0] y,
    output zero
);
    always @(*) begin
        case (op)
            3'b000: y = a + b;
            3'b001: y = a - b;
            3'b010: y = a & b;
            3'b011: y = a | b;
            3'b101: y = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;
            default: y = 32'd0;
        endcase
    end
    assign zero = (y == 32'd0);
endmodule