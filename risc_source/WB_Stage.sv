module WB_stage(
    input logic [31:0] wd_nl,
    input logic [31:0] alu_result,
    input logic mem_to_reg,
    input logic reg_write,
    input logic [4:0] rd,
    input logic [31:0] instr,
    input logic [31:0] link_addr,
    output logic [31:0] write_data,
    output logic reg_write_out,
    output logic [4:0] rd_out,
    output logic [31:0] instr_out
);
assign instr_out = instr;
logic [6:0] opcode;

assign opcode = instr[6:0];
always_comb begin
if(opcode == 7'b1101111) 
write_data = link_addr;
else if(mem_to_reg)
    write_data = wd_nl;
else
    write_data = alu_result;
    end

assign reg_write_out = reg_write;
assign rd_out = rd;


endmodule