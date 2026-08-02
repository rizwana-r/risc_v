module register_file (
    input  wire        clk,
    input  wire        reg_write,

    input  wire [4:0]  rs1_addr,
    input  wire [4:0]  rs2_addr,
    input  wire [4:0]  rd_addr,

    input  wire [31:0] rd_data,

    output wire [31:0] rs1_data,
    output wire [31:0] rs2_data
);

    reg [31:0] registers [0:31];

    integer i;

    initial begin
        for(i = 0; i < 32; i = i + 1)
            registers[i] = 32'b0;
    end

    // Read Port 1
    assign rs1_data = (rs1_addr == 0) ? 32'b0 :
                      registers[rs1_addr];

    // Read Port 2
    assign rs2_data = (rs2_addr == 0) ? 32'b0 :
                      registers[rs2_addr];

    // Write Port
    always @(posedge clk) begin
        if(reg_write && (rd_addr != 0))
            registers[rd_addr] <= rd_data;
    end

endmodule
