module imem (
    input  [31:0] addr,
    output [31:0] instr
);
    reg [31:0] mem [0:63];
    assign instr = mem[addr[7:2]];
endmodule

module dmem (
    input         clk, we,
    input  [31:0] addr, wd,
    output [31:0] rd
);
    reg [31:0] mem [0:63];

    always @(posedge clk)
        if (we) mem[addr[7:2]] <= wd;

    assign rd = mem[addr[7:2]];
endmodule