module ex_stage(
    input logic [31:0] rd1,
    input logic [31:0] rd2,
    input logic alu_src,
    input logic [31:0] imm,
    input logic [6:0] func7,
    input logic [2:0] func3,
    input logic [6:0] opcode,
    input logic [4:0] rd,
    input logic branch,
    input logic [1:0] alu_op,
    input logic [31:0] instr,
    input logic [1:0] forward_a,
    input logic [1:0] forward_b,
    input logic [31:0] alu_result_exmem,
    input logic [31:0] write_back_data,
    input logic [31:0] pc_idex,
    output logic [3:0] alu_control,
    output logic [31:0] result,
    output logic zero,
    output logic [31:0] rd1_out,
    output logic [31:0] rd2_out,
    output logic [4:0]  rd_out,
    output logic [2:0] func3_out,
    output logic [31:0] instr_out,
    output logic [31:0] branch_target,
    output logic [31:0] link_addr,
output logic branch_taken
); 
logic [31:0] operand_a;
logic [31:0] operand_b;
logic [31:0] rs2_forwarded;
logic [31:0] pc_plus4;
assign pc_plus4 = pc_idex + 32'd4;
assign link_addr = pc_idex + 32'd4;

assign branch_target = pc_idex + imm;
assign rd_out    =  rd;
assign rd1_out   =  rd1;
assign rd2_out   =  rs2_forwarded;
assign func3_out =  func3;
assign instr_out = instr;



always_comb begin
    branch_taken = 1'b0;

    if(branch) begin
        case(func3)

            3'b000: branch_taken = (operand_a == rs2_forwarded);                    // BEQ
            3'b001: branch_taken = (operand_a != rs2_forwarded);                    // BNE
            3'b100: branch_taken = ($signed(operand_a) < $signed(rs2_forwarded));   // BLT
            3'b101: branch_taken = ($signed(operand_a) >= $signed(rs2_forwarded));  // BGE
            3'b110: branch_taken = (operand_a < rs2_forwarded);                     // BLTU
            3'b111: branch_taken = (operand_a >= rs2_forwarded);                    // BGEU

            default: branch_taken = 1'b0;
        endcase
    end
end
always_comb begin
    operand_a     = rd1;
    rs2_forwarded = rd2;

    case(forward_a)
        2'b10: operand_a = alu_result_exmem;
        2'b01: operand_a = write_back_data;
        default: ;
    endcase
    case(forward_b)
        2'b10: rs2_forwarded = alu_result_exmem;
        2'b01: rs2_forwarded = write_back_data;
        default: ;
    endcase
end

assign operand_b =
        (alu_src) ? imm : rs2_forwarded;


alu_control alu_control_inst(
    .func7(func7),
    .func3(func3),
    .opcode(opcode),
    .alu_control(alu_control)
);

alu alu_inst(
    .operand_a(operand_a),
    .operand_b(operand_b),
    .alu_control(alu_control),
    .result(result),
    .zero(zero)
);

endmodule