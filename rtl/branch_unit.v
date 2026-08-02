module branch_unit (

    input  wire [31:0] pc,
    input  wire [31:0] imm,

    input  wire        branch,
    input  wire        jump,

    input  wire        zero_flag,

    input  wire [2:0]  funct3,

    output reg         branch_taken,
    output reg  [31:0] pc_next

);

always @(*) begin

    branch_taken = 0;

    pc_next = pc + 32'd4;

    //--------------------------------------------------
    // JAL
    //--------------------------------------------------

    if(jump) begin

        branch_taken = 1;

        pc_next = pc + imm;

    end

    //--------------------------------------------------
    // BEQ/BNE
    //--------------------------------------------------

    else if(branch) begin

        case(funct3)

        //----------------------------------
        // BEQ
        //----------------------------------

        3'b000:
        begin

            if(zero_flag) begin

                branch_taken = 1;

                pc_next = pc + imm;

            end

        end

        //----------------------------------
        // BNE
        //----------------------------------

        3'b001:
        begin

            if(!zero_flag) begin

                branch_taken = 1;

                pc_next = pc + imm;

            end

        end

        default:
        begin
        end

        endcase

    end

end

endmodule
