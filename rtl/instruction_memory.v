module instruction_memory (
    input  wire [31:0] addr,
    output wire [31:0] instruction
);

    // 256 words of instruction memory
    reg [31:0] memory [0:8];

    initial begin
        $readmemh("instruction.hex", memory);
    end

    // Word aligned access
    assign instruction = memory[addr[31:2]];

endmodule
