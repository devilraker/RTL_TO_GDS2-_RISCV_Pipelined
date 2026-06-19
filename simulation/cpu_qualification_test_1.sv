module test_1();

logic clk;
logic reset;
logic [31:0] instr_addr;
logic [31:0] instr_data;

// Instruction memory
logic [31:0] mem [0:255];

TOP_Pipe_Stage_HZ dut(
    .clk(clk),
    .reset(reset),
    .instr_rom(instr_data),
    .instr_addr(instr_addr)
);


// Load program
initial begin
    $readmemh("program.mem", mem);
end

// Instruction fetch
assign instr_data = mem[instr_addr[31:2]];

always #5 clk = ~clk;

// Clock & Reset
initial begin
    clk = 0;
    reset = 1;

    repeat(2) @(posedge clk);
    reset = 0;
end

// Checker
always @(posedge clk) begin

    // Wait until final instruction completes
    if (dut.ID_stage_inst.registers_inst.reg_file[10] == 32'd42) begin

        if (dut.ID_stage_inst.registers_inst.reg_file[1]  != 32'd1)
            $fatal("FAIL: x1");

        if (dut.ID_stage_inst.registers_inst.reg_file[2]  != 32'd2)
            $fatal("FAIL: x2");

        if (dut.ID_stage_inst.registers_inst.reg_file[3]  != 32'd4)
            $fatal("FAIL: x3");

        if (dut.ID_stage_inst.registers_inst.reg_file[4]  != 32'd8)
            $fatal("FAIL: x4");

        if (dut.ID_stage_inst.registers_inst.reg_file[5]  != 32'd16)
            $fatal("FAIL: x5");

        if (dut.ID_stage_inst.registers_inst.reg_file[6]  != 32'd16)
            $fatal("FAIL: x6");

        // Branch should skip this
        if (dut.ID_stage_inst.registers_inst.reg_file[7]  != 32'd0)
            $fatal("FAIL: x7 should be 0");

        // JAL should skip this
        if (dut.ID_stage_inst.registers_inst.reg_file[9]  != 32'd0)
            $fatal("FAIL: x9 should be 0");

        if (dut.ID_stage_inst.registers_inst.reg_file[10] != 32'd42)
            $fatal("FAIL: x10");

        $display("=================================");
        $display("          TEST PASSED");
        $display("=================================");

        $finish;
    end
end

// Timeout
initial begin
    #1000;
    $display("TIMEOUT - TEST FAILED");
    $finish;
end

endmodule

// this worked
/* =================================
          TEST PASSED
=================================
$finish called at time : 205 ns : File "C:/Users/lenovo/Desktop/risc_tests/cpu_qualification_test_1.sv" Line 61
INFO: [USF-XSim-96] XSim completed. Design snapshot 'test_1_behav' loaded.
INFO: [USF-XSim-97] XSim simulation ran for 1000ns
launch_simulation: Time (s): cpu = 00:00:14 ; elapsed = 00:00:13 . Memory (MB): peak = 4328.289 ; gain = 0.000 */