module ID_stage(
    input logic clk,
    input logic reset,
    input logic [31:0] instr,
    input logic [31:0] pc,
    input logic [31:0] write_back_data,
    input logic [4:0] rd_wb,        
    input logic reg_write_wb, 
    output logic [31:0] rd1,           
    output logic [31:0] rd2,
    output logic [6:0] opcode,
    output logic [4:0] rd,
    output logic [2:0] func3,
    output logic [4:0] rs1,
    output logic [4:0] rs2,
    output logic [6:0] func7,
    output logic [31:0] imm,
    output logic reg_write,
    output logic mem_to_reg,
    output logic mem_read,
    output logic mem_write,
    output logic branch,
    output logic alu_src,
    output logic jump,
    output logic [1:0] alu_op,
    output logic [31:0] instr_out);

    assign instr_out = instr;
    logic [31:0] rd1_reg;
    logic [31:0] rd2_reg;

    assign rd1 =
    (reg_write_wb &&
     (rd_wb != 5'd0) &&
     (rd_wb == rs1))
        ? write_back_data
        : rd1_reg;

assign rd2 =
    (reg_write_wb &&
     (rd_wb != 5'd0) &&
     (rd_wb == rs2))
        ? write_back_data
        : rd2_reg;

    decoder decoder_inst (
        .instr(instr),      // i/p
        .opcode(opcode),    // o/p
        .rd(rd),            // o/p
        .func3(func3),      // o/p
        .rs1(rs1),          // o/p
        .rs2(rs2),          // o/p
        .func7(func7),      // o/p
        .imm(imm));         // o/p

    registers registers_inst(
        .clk(clk),          // i/p
        .reset(reset),      // i/p
        .we(reg_write_wb),     // i/p
        .rs1(rs1),          // i/p
        .rs2(rs2),          // i/p
        .rd(rd_wb),            // i/p
        .wd(write_back_data),   // i/p
        .rd1(rd1_reg),          // o/p
        .rd2(rd2_reg));   // o/p

    control_unit cnt_int(
        .opcode(opcode),            // i/p
        .reg_write(reg_write),      // o/p
        .mem_to_reg(mem_to_reg),    // o/p
        .mem_read(mem_read),        // o/p
        .mem_write(mem_write),      // o/p
        .branch(branch),            // o/p
        .alu_src(alu_src),          // o/p
        .alu_op(alu_op),            // o/p
        .jump(jump));               // o/p

endmodule



