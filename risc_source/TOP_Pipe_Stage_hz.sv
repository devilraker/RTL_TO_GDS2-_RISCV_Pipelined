module TOP_Pipe_Stage_HZ(
    input logic clk,
    input logic reset,
    input logic [31:0] instr_rom,
    output logic [31:0] instr_addr
);

logic [31:0] instr;
logic [31:0] pc;
logic stall_if;
logic stall_id;
logic flush_ex;

logic [31:0] instr_out;
logic [31:0] pc_out;

logic [31:0] rd1;
logic [31:0] rd2;
logic [31:0] imm;
logic [4:0] rs1;
logic [4:0] rs2;
logic [4:0] rd;
logic [6:0] opcode;
logic [6:0] func7;
logic [2:0] func3;
logic reg_write;
logic mem_to_reg;
logic mem_read;
logic mem_write;
logic branch;
logic alu_src;
logic jump;
logic [1:0] alu_op;

logic [31:0] rd1_idex;
logic [31:0] rd2_idex;
logic [31:0] imm_idex;
logic [4:0] rd_idex;
logic [4:0] rs1_idex;
logic [4:0] rs2_idex;
logic [6:0] opcode_idex;
logic [6:0] func7_idex;
logic [2:0] func3_idex;
logic reg_write_idex;
logic mem_to_reg_idex;
logic mem_read_idex;
logic mem_write_idex;
logic branch_idex;
logic alu_src_idex;
logic jump_idex;
logic [1:0] alu_op_idex;


logic [3:0] alu_control;
logic [31:0] alu_result;
logic zero;

logic [31:0] alu_result_exmem;
logic [31:0] rd2_exmem;
logic [4:0] rd_exmem;
logic mem_read_exmem;
logic mem_write_exmem;
logic reg_write_exmem;
logic mem_to_reg_exmem;
logic zero_exmem;
logic [2:0] func3_exmem;
logic branch_exmem;

logic [31:0] wd_nl;
logic [31:0] memory_debug;
logic [31:0] alu_result_mem;
logic [4:0] rd_mem;
logic zero_mem;
logic reg_write_mem;
logic mem_to_reg_mem;

logic [31:0] wd_nl_memwb;
logic [31:0] memory_debug_memwb;
logic [31:0] alu_result_memwb;
logic [4:0] rd_memwb;
logic zero_memwb;
logic reg_write_memwb;
logic mem_to_reg_memwb;

logic [31:0] write_back_data;

logic branch_taken;
// decoding instructions
logic [31:0] instr_IF;
logic [31:0] instr_ID;
logic [31:0] Instr_ID_EX;
logic [31:0] instr_EX;
logic [31:0] instr_EX_MEM;
logic [31:0] instr_MEM;
logic [31:0] instr_MEM_WB;
logic [31:0] instr_WB;

logic [31:0] rd2_out_ex;
logic [31:0] rd1_out_ex;
logic [4:0] rd_out_ex;
logic [2:0] func3_out_ex;
logic [1:0] forward_a;
logic [1:0] forward_b;
logic branch_flush;
logic [31:0] pc_idex;
logic [31:0] branch_target;

logic [31:0] instr_ID_NOW;
logic [31:0] instr_EX_NOW;
logic [31:0] instr_MEM_NOW;
logic [31:0] instr_WB_NOW;



//CPI
logic [31:0] cycle_count;
logic [31:0] instr_count;
logic [31:0] stall_count;
logic [31:0] flush_count;


logic [31:0] link_addr;
logic [31:0] link_addr_out_exmem;
logic [31:0] link_addr_out_memwb;

logic slt_flag;
logic sltu_flag;

always_ff @(posedge clk or posedge reset) begin
    if(reset)
        cycle_count <= 0;
    else
        cycle_count <= cycle_count + 1;
end

always_ff @(posedge clk or posedge reset) begin
    if(reset)
        instr_count <= 0;
    else if(instr_WB != 32'b0)
        instr_count <= instr_count + 1;
end

always_ff @(posedge clk or posedge reset) begin
    if(reset)
        stall_count <= 0;
    else if(stall_if)
        stall_count <= stall_count + 1;
end

always_ff @(posedge clk or posedge reset) begin
    if(reset)
        flush_count <= 0;
    else if(branch_flush)
        flush_count <= flush_count + 1;
end



assign branch_flush = branch_taken || jump_idex;

assign instr_IF = instr;
assign instr_ID_NOW = instr_ID;
assign instr_EX_NOW = instr_EX;
assign instr_MEM_NOW = instr_MEM;
assign instr_WB_NOW = instr_WB;

IF_stage IF_stage_uut(
    .clk(clk),
    .reset(reset),
    .branch_taken(branch_taken),  //i/p
    .branch_target(branch_target),
    .jump(jump_idex),
    .stall(stall_if),
    .imm(imm_idex),
    .instr(instr),
    .instr_rom(instr_rom),
    .pc(pc)
);

assign instr_addr = pc;


IF_ID IF_ID_stage(
    .clk(clk),
    .reset(reset),
    .flush(branch_flush),
    .stall(stall_id),
    .instr(instr),
    .pc(pc),
    .instr_out(instr_out),
    .pc_out(pc_out)
);

ID_stage ID_stage_inst(
    .clk(clk),
    .reset(reset),
    .instr(instr_out),
    .pc(pc_out),
    .write_back_data(write_back_data),
    .rd_wb(rd_memwb),
    .reg_write_wb(reg_write_memwb),
    .rd1(rd1),
    .rd2(rd2),
    .opcode(opcode),
    .rd(rd),
    .func3(func3),
    .rs1(rs1),
    .rs2(rs2),
    .func7(func7),
    .imm(imm),
    .reg_write(reg_write),
    .mem_to_reg(mem_to_reg),
    .mem_read(mem_read),
    .mem_write(mem_write),
    .branch(branch),
    .alu_src(alu_src),
    .jump(jump),
    .alu_op(alu_op),
    .instr_out(instr_ID)
);

hazard_detection_unit hazard_unit(
    .rs1_id(rs1),
    .rs2_id(rs2),
    .rd_ex(rd_idex),
    .mem_read_ex(mem_read_idex),
    .stall_if(stall_if),
    .stall_id(stall_id),
    .flush_ex(flush_ex)
);

ID_EX ID_EX_stage(
    .clk(clk),
    .reset(reset),
    .stall(1'b0),
    .flush(flush_ex | branch_flush),
    .rd1(rd1),
    .rd2(rd2),
    .opcode(opcode),
    .rd(rd),
    .func3(func3),
    .rs1(rs1),
    .rs2(rs2),
    .func7(func7),
    .imm(imm),
    .reg_write(reg_write),
    .mem_to_reg(mem_to_reg),
    .mem_read(mem_read),
    .mem_write(mem_write),
    .branch(branch),
    .alu_src(alu_src),
    .jump(jump),
    .alu_op(alu_op),
    .instr(instr_ID),
    .rd1_out(rd1_idex),
    .rd2_out(rd2_idex),
    .opcode_out(opcode_idex),
    .rd_out(rd_idex),
    .func3_out(func3_idex),
    .rs1_out(rs1_idex),
    .rs2_out(rs2_idex),
    .func7_out(func7_idex),
    .imm_out(imm_idex),
    .reg_write_out(reg_write_idex),
    .mem_to_reg_out(mem_to_reg_idex),
    .mem_read_out(mem_read_idex),
    .mem_write_out(mem_write_idex),
    .branch_out(branch_idex),
    .alu_src_out(alu_src_idex),
    .jump_out(jump_idex),
    .alu_op_out(alu_op_idex),
    .instr_out(Instr_ID_EX),
    .pc(pc_out),
    .pc_out(pc_idex)
);

forwarding_unit forwarding_unit_inst(
    .reg_write_ex_mem(reg_write_exmem),
    .reg_write_mem_wb(reg_write_memwb),
    .rd_ex_mem(rd_exmem),
    .rd_mem_wb(rd_memwb),
    .rs1_id_ex(rs1_idex),
    .rs2_id_ex(rs2_idex),
    .forward_a(forward_a),
    .forward_b(forward_b)
);


ex_stage EX_stage_inst(
    .rd1(rd1_idex),
    .rd2(rd2_idex),
    .alu_src(alu_src_idex),
    .imm(imm_idex),
    .func7(func7_idex),
    .func3(func3_idex),
    .opcode(opcode_idex),
    .rd(rd_idex),
    .branch(branch_idex),
    .alu_op(alu_op_idex),
    .instr(Instr_ID_EX),
    .forward_a(forward_a),
    .forward_b(forward_b),
    .alu_result_exmem(alu_result_exmem),
    .write_back_data(write_back_data),
    .pc_idex(pc_idex),
    .alu_control(alu_control),
    .result(alu_result),
    .zero(zero),
    .rd1_out(rd1_out_ex),
    .rd2_out(rd2_out_ex),
    .rd_out(rd_out_ex),
    .func3_out(func3_out_ex),
    .instr_out(instr_EX),
    .branch_target(branch_target),
    .link_addr(link_addr),
    .slt_flag(slt_flag),
    .sltu_flag(sltu_flag),
    .branch_taken(branch_taken)
);



EX_MEM EX_MEM_stage(
    .clk(clk),
    .reset(reset),
    .branch(branch_idex),
    .alu_result(alu_result),
    .zero(zero),
    .rd2(rd2_out_ex),
    .rd(rd_out_ex),
    .reg_write(reg_write_idex),
    .mem_to_reg(mem_to_reg_idex),
    .mem_read(mem_read_idex),
    .mem_write(mem_write_idex),
    .func3(func3_out_ex),
    .instr(instr_EX),
    .link_addr(link_addr),
    .branch_out(branch_exmem),
    .alu_result_out(alu_result_exmem),
    .zero_out(zero_exmem),
    .rd2_out(rd2_exmem),
    .rd_out(rd_exmem),
    .reg_write_out(reg_write_exmem),
    .mem_to_reg_out(mem_to_reg_exmem),
    .mem_read_out(mem_read_exmem),
    .mem_write_out(mem_write_exmem),
    .func3_out(func3_exmem),
    .instr_out(instr_EX_MEM),
    .link_addr_out(link_addr_out_exmem)
);

MEM_stage mem_stage_inst(
    .clk(clk),
    .mem_write(mem_write_exmem),
    .mem_read(mem_read_exmem),
    .alu_result(alu_result_exmem),
    .rd2(rd2_exmem),
    .rd(rd_exmem),
    .zero(zero_exmem),
    .reg_write(reg_write_exmem),
    .mem_to_reg(mem_to_reg_exmem),
    .func3(func3_exmem),
    .instr(instr_EX_MEM),
    .wd_nl(wd_nl),
    .memory_debug(memory_debug),
    .zero_out(zero_mem),
    .rd_out(rd_mem),
    .reg_write_out(reg_write_mem),
    .mem_to_reg_out(mem_to_reg_mem),
    .alu_result_out(alu_result_mem),
    .instr_out(instr_MEM)
);

MEM_WB mem_wb_inst(
    .clk(clk),
    .reset(reset),
    .wd_nl(wd_nl),
    .alu_result(alu_result_mem),
    .memory_debug(memory_debug),
    .zero(zero_mem),
    .rd(rd_mem),
    .reg_write(reg_write_mem),
    .mem_to_reg(mem_to_reg_mem),
    .instr(instr_MEM),
    .link_addr(link_addr_out_exmem),
    .wd_nl_out(wd_nl_memwb),
    .alu_result_out(alu_result_memwb),
    .memory_debug_out(memory_debug_memwb),
    .zero_out(zero_memwb),
    .rd_out(rd_memwb),
    .reg_write_out(reg_write_memwb),
    .mem_to_reg_out(mem_to_reg_memwb),
    .instr_out(instr_MEM_WB),
    .link_addr_out(link_addr_out_memwb)
);

WB_stage wb_stage_inst(
    .alu_result(alu_result_memwb),
    .instr(instr_MEM_WB),
    .link_addr(link_addr_out_memwb),
    .wd_nl(wd_nl_memwb),
    .mem_to_reg(mem_to_reg_memwb),
    .reg_write(reg_write_memwb),
    .rd(rd_memwb),
    .write_data(write_back_data),
    .reg_write_out(),
    .rd_out(),
    .instr_out(instr_WB)
);

endmodule