module ID_EX(
    input clk,
    input reset,
    input logic stall,
    input logic flush,
    input logic [31:0] rd1,
    input logic [31:0] rd2,
    input logic [6:0] opcode,
    input logic [4:0] rd,
    input logic [2:0] func3,
    input logic [4:0] rs1,
    input logic [4:0] rs2,
    input logic [6:0] func7,
    input logic [31:0] imm,
    input logic reg_write,
    input logic mem_to_reg,
    input logic mem_read,
    input logic mem_write,
    input logic branch,
    input logic alu_src,
    input logic jump,
    input logic [1:0] alu_op,
    input logic [31:0] instr,
    input logic [31:0] pc,
    output logic [31:0] rd1_out,
    output logic [31:0] rd2_out,
    output logic [6:0] opcode_out,
    output logic [4:0] rd_out,
    output logic [2:0] func3_out,
    output logic [4:0] rs1_out,
    output logic [4:0] rs2_out,
    output logic [6:0] func7_out,
    output logic [31:0] imm_out,
    output logic reg_write_out,
    output logic mem_to_reg_out,
    output logic mem_read_out,
    output logic mem_write_out,
    output logic branch_out,
    output logic alu_src_out,
    output logic jump_out,
    output logic [1:0] alu_op_out,
    output logic [31:0] instr_out,
    output logic [31:0] pc_out
);

always_ff @(posedge clk or posedge reset) begin

    if(reset) begin
        rd1_out             <= 32'b0;
        rd2_out             <= 32'b0;
        opcode_out          <= 7'b0;
        rd_out              <= 5'b0;
        func3_out           <= 3'b0;
        rs1_out             <= 5'b0;
        rs2_out             <= 5'b0;
        func7_out           <= 7'b0;
        imm_out             <= 32'b0;
        reg_write_out       <= 1'b0;
        mem_to_reg_out      <= 1'b0;
        mem_read_out        <= 1'b0;
        mem_write_out       <= 1'b0;
        branch_out          <= 1'b0;
        alu_src_out         <= 1'b0;
        jump_out            <= 1'b0;
        alu_op_out          <= 2'b0;
        instr_out           <= 32'b0;
        pc_out              <= 32'b0;
    end

    // STALLINGG
    else if(stall) begin
        // let em hold previous values
        rd1_out             <= rd1_out;
        rd2_out             <= rd2_out;
        opcode_out          <= opcode_out;
        rd_out              <= rd_out;
        func3_out           <= func3_out;
        rs1_out             <= rs1_out;
        rs2_out             <= rs2_out;
        func7_out           <= func7_out;
        imm_out             <= imm_out;
        reg_write_out       <= reg_write_out;
        mem_to_reg_out      <= mem_to_reg_out;
        mem_read_out        <= mem_read_out;
        mem_write_out       <= mem_write_out;
        branch_out          <= branch_out;
        alu_src_out         <= alu_src_out;
        jump_out            <= jump_out;
        alu_op_out          <= alu_op_out;
        instr_out           <= instr_out;
        pc_out              <= pc_out;

    end

    // FLUSHINGGG, INSERTING BUBBLE OR NOP(no instruction)
    else if(flush) begin
        rd1_out             <= 32'b0;
        rd2_out             <= 32'b0;
        opcode_out          <= 7'b0;
        rd_out              <= 5'b0;
        func3_out           <= 3'b0;
        rs1_out             <= 5'b0;
        rs2_out             <= 5'b0;
        func7_out           <= 7'b0;
        imm_out             <= 32'b0;
        pc_out              <= 32'b0;
        // CRITICAL
        // disabling all side effects  *******

        reg_write_out       <= 1'b0;
        mem_to_reg_out      <= 1'b0;
        mem_read_out        <= 1'b0;
        mem_write_out       <= 1'b0;
        branch_out          <= 1'b0;
        alu_src_out         <= 1'b0;
        jump_out            <= 1'b0;
        alu_op_out          <= 2'b0;
        instr_out        <= 32'b0;
    end

    else begin
        // or just push through usual values
        rd1_out             <= rd1;
        rd2_out             <= rd2;
        opcode_out          <= opcode;
        rd_out              <= rd;
        func3_out           <= func3;
        rs1_out             <= rs1;
        rs2_out             <= rs2;
        func7_out           <= func7;
        imm_out             <= imm;
        reg_write_out       <= reg_write;
        mem_to_reg_out      <= mem_to_reg;
        mem_read_out        <= mem_read;
        mem_write_out       <= mem_write;
        branch_out          <= branch;
        alu_src_out         <= alu_src;
        jump_out            <= jump;
        alu_op_out          <= alu_op;
        instr_out           <= instr;
        pc_out              <= pc;
    end
end

endmodule
    