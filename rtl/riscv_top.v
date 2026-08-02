module riscv_top (

    input wire clk,
    input wire reset

);

    //--------------------------------------------------
    // PC Signals
    //--------------------------------------------------

    wire [31:0] pc;
    wire [31:0] pc_next;

    //--------------------------------------------------
    // Instruction Signals
    //--------------------------------------------------

    wire [31:0] instruction;

    //--------------------------------------------------
    // Decode Fields
    //--------------------------------------------------

    wire [6:0] opcode;
    wire [2:0] funct3;
    wire [6:0] funct7;

    wire [4:0] rs1_addr;
    wire [4:0] rs2_addr;
    wire [4:0] rd_addr;

    //--------------------------------------------------
    // Register File
    //--------------------------------------------------

    wire [31:0] rs1_data;
    wire [31:0] rs2_data;

    //--------------------------------------------------
    // Immediate
    //--------------------------------------------------

    wire [31:0] imm;

    //--------------------------------------------------
    // Control Signals
    //--------------------------------------------------

    wire reg_write;
    wire mem_read;
    wire mem_write;

    wire alu_src;
    wire mem_to_reg;

    wire branch;
    wire jump;

    wire [2:0] alu_op;

    //--------------------------------------------------
    // ALU
    //--------------------------------------------------

    wire [31:0] alu_input2;
    wire [31:0] alu_result;

    wire zero_flag;
    wire less_than_flag;

    //--------------------------------------------------
    // Memory
    //--------------------------------------------------

    wire [31:0] mem_rdata;

    //--------------------------------------------------
    // Writeback
    //--------------------------------------------------

    wire [31:0] writeback_data;

    //--------------------------------------------------
    // Branch
    //--------------------------------------------------

    wire branch_taken;

    //--------------------------------------------------
    // Instruction Decode
    //--------------------------------------------------

    assign opcode   = instruction[6:0];

    assign rd_addr  = instruction[11:7];

    assign funct3   = instruction[14:12];

    assign rs1_addr = instruction[19:15];

    assign rs2_addr = instruction[24:20];

    assign funct7   = instruction[31:25];

    //--------------------------------------------------
    // PC
    //--------------------------------------------------

    pc u_pc (
        .clk(clk),
        .reset(reset),
        .pc_next(pc_next),
        .pc(pc)
    );

    //--------------------------------------------------
    // Instruction Memory
    //--------------------------------------------------

    instruction_memory u_imem (
        .addr(pc),
        .instruction(instruction)
    );

    //--------------------------------------------------
    // Register File
    //--------------------------------------------------

    register_file u_regfile (

        .clk(clk),

        .reg_write(reg_write),

        .rs1_addr(rs1_addr),
        .rs2_addr(rs2_addr),

        .rd_addr(rd_addr),

        .rd_data(writeback_data),

        .rs1_data(rs1_data),
        .rs2_data(rs2_data)

    );

    //--------------------------------------------------
    // Immediate Generator
    //--------------------------------------------------

    immediate_generator u_imm (

        .instruction(instruction),

        .imm(imm)

    );

    //--------------------------------------------------
    // Control Unit
    //--------------------------------------------------

    control_unit u_ctrl (

        .opcode(opcode),

        .funct3(funct3),

        .funct7(funct7),

        .reg_write(reg_write),

        .mem_read(mem_read),
        .mem_write(mem_write),

        .alu_src(alu_src),

        .mem_to_reg(mem_to_reg),

        .branch(branch),

        .jump(jump),

        .alu_op(alu_op)

    );

    //--------------------------------------------------
    // ALU INPUT MUX
    //--------------------------------------------------

    mux alu_mux (

        .in0(rs2_data),
        .in1(imm),

        .sel(alu_src),

        .out(alu_input2)

    );

    //--------------------------------------------------
    // ALU
    //--------------------------------------------------

    alu u_alu (

        .a(rs1_data),

        .b(alu_input2),

        .alu_op(alu_op),

        .result(alu_result),

        .zero_flag(zero_flag),

        .less_than_flag(less_than_flag)

    );

    //--------------------------------------------------
    // DATA MEMORY
    //--------------------------------------------------

    data_memory u_dmem (

        .clk(clk),

        .mem_read(mem_read),

        .mem_write(mem_write),

        .address(alu_result),

        .write_data(rs2_data),

        .read_data(mem_rdata)

    );

    //--------------------------------------------------
    // WRITEBACK MUX
    //--------------------------------------------------

    mux wb_mux (

        .in0(alu_result),

        .in1(mem_rdata),

        .sel(mem_to_reg),

        .out(writeback_data)

    );

    //--------------------------------------------------
    // BRANCH UNIT
    //--------------------------------------------------

    branch_unit u_branch (

        .pc(pc),

        .imm(imm),

        .branch(branch),

        .jump(jump),

        .zero_flag(zero_flag),

        .funct3(funct3),

        .branch_taken(branch_taken),

        .pc_next(pc_next)

    );

endmodule
