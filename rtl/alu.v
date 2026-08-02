module alu (
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire [2:0]  alu_op,

    output reg  [31:0] result,
    output wire        zero_flag,
    output wire        less_than_flag
);

always @(*) begin

    case (alu_op)

        3'b000: result = a + b;                    // ADD
        3'b001: result = a - b;                    // SUB
        3'b010: result = a & b;                    // AND
        3'b011: result = a | b;                    // OR
        3'b100: result = a ^ b;                    // XOR

        3'b101:
            result = ($signed(a) < $signed(b))
                     ? 32'd1
                     : 32'd0;                      // SLT

        default:
            result = 32'd0;

    endcase

end

assign zero_flag      = (result == 32'd0);
assign less_than_flag = ($signed(a) < $signed(b));

endmodule
