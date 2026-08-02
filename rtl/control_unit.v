module control_unit (

    input  wire [6:0] opcode,
    input  wire [2:0] funct3,
    input  wire [6:0] funct7,

    output reg        reg_write,
    output reg        mem_read,
    output reg        mem_write,

    output reg        alu_src,
    output reg        mem_to_reg,

    output reg        branch,
    output reg        jump,

    output reg [2:0]  alu_op

);

always @(*) begin

    // Defaults

    reg_write = 0;
    mem_read  = 0;
    mem_write = 0;

    alu_src   = 0;
    mem_to_reg= 0;

    branch    = 0;
    jump      = 0;

    alu_op    = 3'b000;

    case(opcode)

    //--------------------------------------------------
    // R-TYPE
    //--------------------------------------------------

    7'b0110011:
    begin

        reg_write = 1;

        case({funct7,funct3})

            {7'b0000000,3'b000}: alu_op = 3'b000; // ADD
            {7'b0100000,3'b000}: alu_op = 3'b001; // SUB
            {7'b0000000,3'b111}: alu_op = 3'b010; // AND
            {7'b0000000,3'b110}: alu_op = 3'b011; // OR
            {7'b0000000,3'b100}: alu_op = 3'b100; // XOR

            default: alu_op = 3'b000;

        endcase

    end

    //--------------------------------------------------
    // ADDI
    //--------------------------------------------------

    7'b0010011:
    begin
        reg_write = 1;
        alu_src   = 1;
        alu_op    = 3'b000;
    end

    //--------------------------------------------------
    // LW
    //--------------------------------------------------

    7'b0000011:
    begin
        reg_write = 1;

        mem_read  = 1;

        alu_src   = 1;

        mem_to_reg = 1;

        alu_op    = 3'b000;
    end

    //--------------------------------------------------
    // SW
    //--------------------------------------------------

    7'b0100011:
    begin
        mem_write = 1;

        alu_src   = 1;

        alu_op    = 3'b000;
    end

    //--------------------------------------------------
    // BEQ / BNE
    //--------------------------------------------------

    7'b1100011:
    begin
        branch = 1;

        alu_op = 3'b001;
    end

    //--------------------------------------------------
    // JAL
    //--------------------------------------------------

    7'b1101111:
    begin

        jump = 1;

        reg_write = 1;

    end

    default:
    begin
    end

    endcase

end

endmodule
