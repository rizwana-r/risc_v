`timescale 1ns/1ps

module riscv_tb;

    reg clk;
    reg reset;

    integer pass_count;
    integer fail_count;
    integer csv_file;

    riscv_top uut (
        .clk(clk),
        .reset(reset)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        $dumpfile("riscv.vcd");
        $dumpvars(0, riscv_tb);
    end

    task check_value;
        input [8*40:1] instruction_name;
        input integer expected;
        input integer actual;
        begin
            if (actual == expected) begin
                $display("%-25s Expected=%0d  Actual=%0d  PASS",
                         instruction_name, expected, actual);
                $fwrite(csv_file, "%s,%0d,%0d,PASS\n",
                        instruction_name, expected, actual);
                pass_count = pass_count + 1;
            end
            else begin
                $display("%-25s Expected=%0d  Actual=%0d  FAIL",
                         instruction_name, expected, actual);
                $fwrite(csv_file, "%s,%0d,%0d,FAIL\n",
                        instruction_name, expected, actual);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        pass_count = 0;
        fail_count = 0;

        csv_file = $fopen("riscv_result.csv", "w");
        $fwrite(csv_file, "Instruction,Expected,Actual,Status\n");

        reset = 1;
        #20;
        reset = 0;

        #500;

        $display("\n====================================");
        $display("RISC-V INSTRUCTION VERIFICATION REPORT");
        $display("====================================\n");

        check_value("ADDI x1,x0,10", 10, uut.u_regfile.registers[1]);
        check_value("ADDI x2,x0,20", 20, uut.u_regfile.registers[2]);
        check_value("ADD x3,x1,x2",  30, uut.u_regfile.registers[3]);
        check_value("SUB x4,x2,x1",  10, uut.u_regfile.registers[4]);
        check_value("LW x5,0(x0)",   30, uut.u_regfile.registers[5]);

        check_value("SW x3,0(x0)",   30, uut.u_dmem.memory[0]);

        $display("\n------------------------------------");
        $display("TOTAL TESTS = %0d", pass_count + fail_count);
        $display("PASSED      = %0d", pass_count);
        $display("FAILED      = %0d", fail_count);
        $display("------------------------------------");

        $fclose(csv_file);

        $display("\nCSV generated: riscv_result.csv");
        $display("VCD generated: riscv.vcd");

        #20;
        $finish;
    end

endmodule
