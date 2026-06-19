`timescale 1ns/1ps

module TOP_Pipe_stage_tb_1;

logic clk;
logic reset;

integer errors;

//==================================================
// DUT
//==================================================

TOP_Pipe_stage_HZ dut(
    .clk(clk),
    .reset(reset)
);

//==================================================
// CLOCK
//==================================================

initial clk = 0;
always #5 clk = ~clk;

//==================================================
// REGISTER CHECK TASK
//==================================================

task automatic check_reg(
    input int regnum,
    input logic [31:0] expected
);

logic [31:0] actual;

begin

    actual =
    dut.ID_stage_inst
       .registers_inst
       .reg_file[regnum];

    if(actual !== expected)
    begin
        $display(
        "FAIL x%0d Expected=%0d Actual=%0d",
        regnum,
        expected,
        actual
        );

        errors++;
    end
    else
    begin
        $display(
        "PASS x%0d = %0d",
        regnum,
        actual
        );
    end

end
endtask

//==================================================
// PIPELINE TRACE
//==================================================

always @(posedge clk)
begin

    $display(
    "T=%0t PC=%08h IF=%08h ID=%08h EX=%08h MEM=%08h WB=%08h",
    $time,
    dut.pc,
    dut.instr_IF,
    dut.instr_ID,
    dut.instr_EX,
    dut.instr_MEM,
    dut.instr_WB
    );

end

//==================================================
// WRITEBACK TRACE
//==================================================

always @(posedge clk)
begin

    if(dut.reg_write_memwb)
    begin

        $display(
        "[WB] x%0d <= %0d",
        dut.rd_memwb,
        dut.write_back_data
        );

    end

end

//==================================================
// HAZARD TRACE
//==================================================

always @(posedge clk)
begin

    if(dut.stall_if)
        $display("[STALL]");

    if(dut.flush_ex)
        $display("[FLUSH]");

    if(dut.forward_a != 2'b00 ||
       dut.forward_b != 2'b00)
    begin

        $display(
        "[FWD] A=%b B=%b",
        dut.forward_a,
        dut.forward_b
        );

    end

end

//==================================================
// REGISTER MONITOR
//==================================================

always @(posedge clk)
begin

    $display(
    "x1=%0d x2=%0d x3=%0d x4=%0d x5=%0d",
    dut.ID_stage_inst.registers_inst.reg_file[1],
    dut.ID_stage_inst.registers_inst.reg_file[2],
    dut.ID_stage_inst.registers_inst.reg_file[3],
    dut.ID_stage_inst.registers_inst.reg_file[4],
    dut.ID_stage_inst.registers_inst.reg_file[5]
    );

end

//==================================================
// REGISTER DUMP TASK
//==================================================

task dump_registers;
begin

    $display("");
    $display("========== REGISTER DUMP ==========");

    for(int i=0;i<32;i++)
    begin

        $display(
        "x%0d = %0d",
        i,
        dut.ID_stage_inst
           .registers_inst
           .reg_file[i]
        );

    end

end
endtask

//==================================================
// MAIN TEST
//==================================================

initial
begin

    errors = 0;

    reset = 1;

    repeat(2) @(posedge clk);

    reset = 0;

    //------------------------------------------
    // Wait for pipeline to drain
    //------------------------------------------

    wait(dut.pc >= 32'h20);

    repeat(10) @(posedge clk);

    //------------------------------------------
    // Dump registers
    //------------------------------------------

    dump_registers();

    //------------------------------------------
    // MODIFY THESE FOR EACH PROGRAM
    //------------------------------------------

    $display("");
    $display("========== CHECKS ==========");

    // Example: forwarding chain
    check_reg(1,1);
    check_reg(2,2);
    check_reg(3,4);
    check_reg(4,8);
    check_reg(5,16);

    //------------------------------------------
    // Stats
    //------------------------------------------

    $display("");
    $display("========== STATS ==========");

    $display(
    "Cycles       = %0d",
    dut.cycle_count
    );

    $display(
    "Instructions = %0d",
    dut.instr_count
    );

    $display(
    "Stalls       = %0d",
    dut.stall_count
    );

    $display(
    "Flushes      = %0d",
    dut.flush_count
    );

    if(dut.instr_count != 0)
    begin

        $display(
        "CPI = %f",
        dut.cycle_count * 1.0 /
        dut.instr_count
        );

    end

    //------------------------------------------
    // Final Result
    //------------------------------------------

    $display("");
    $display("mem[25] = %0d",
         dut.mem_stage_inst.memory_ram_inst.memory_array[25]);

$display("mem[26] = %0d",
         dut.mem_stage_inst.memory_ram_inst.memory_array[26]);

$display("mem[27] = %0d",
         dut.mem_stage_inst.memory_ram_inst.memory_array[27]);

$display("mem[28] = %0d",
         dut.mem_stage_inst.memory_ram_inst.memory_array[28]);

    if(errors == 0)
        $display("CPU PASSED");
    else
        $display("CPU FAILED");

    $finish;

end

//==================================================
// TIMEOUT
//==================================================

initial
begin

    #5000;

    $display("TIMEOUT");
    $finish;

end

endmodule