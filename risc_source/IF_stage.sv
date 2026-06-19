module IF_stage(
    input logic clk,
    input logic reset,
    input logic branch_taken,
    input logic jump,
    input logic stall,
    input logic [31:0] branch_target,
    //input logic flush,
    //input logic [31:0] next_pc_in,  // to jump to a specific address whn // but alredy using imm in pc_selector
    input logic [31:0] imm,
    input logic [31:0] instr_rom,
    output logic [31:0] instr,
    output logic [31:0] pc
);

    logic [31:0] next_pc;
    assign instr = instr_rom;
// do we need a pc_in??
// outputting instr and pc frm this stage


    ProgramCounter uut(
        .clk(clk),          // i/p
        .reset(reset),      // i/p
        .next_pc(next_pc),  // i/p
        .pc_write_en(~stall), // i/p, write to pc only if not stalled and not flushed
        .pc(pc));           // o/p


    pc_selector pc_selector_inst(
        .branch_taken(branch_taken),    //i/p
        .branch_target(branch_target),
        .jump(jump),        //i/p
        .imm(imm),          // i/p
        .pc(pc),            // i/p
        .next_pc(next_pc)); // o/p



endmodule