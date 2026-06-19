module EX_MEM(
    input logic clk,
    input logic reset,
    input logic branch,
    input logic [31:0] alu_result,
    input logic zero,
    input logic [31:0] rd2,
    input logic [4:0] rd,
    input logic reg_write,
    input logic mem_to_reg,
    input logic mem_read,
    input logic mem_write,
    input logic [2:0] func3,
    input logic [31:0] instr,
    input logic [31:0] link_addr,
    output logic branch_out,
    output logic [31:0] alu_result_out,
    output logic zero_out,
    output logic [31:0] rd2_out,
    output logic [4:0] rd_out,
    output logic reg_write_out,
    output logic mem_to_reg_out,
    output logic mem_read_out,
    output logic mem_write_out,
    output logic [2:0] func3_out,
    output logic [31:0] instr_out,
    output logic [31:0] link_addr_out
);
  

always_ff @(posedge clk or posedge reset) begin
    if (reset) begin
        alu_result_out <= 32'b0;
        zero_out <= 1'b0;
        rd2_out <= 32'b0;
        rd_out <= 5'b0;
        reg_write_out <= 1'b0;
        mem_to_reg_out <= 1'b0;
        mem_read_out <= 1'b0;
        mem_write_out <= 1'b0;
        func3_out <= 3'b0;
        branch_out <= 1'b0;
        instr_out  <= 32'b0;
        link_addr_out <= 32'b0;
    end 
    else begin
        alu_result_out <= alu_result;
        zero_out <= zero;
        rd2_out <= rd2;
        rd_out <= rd;
        reg_write_out <= reg_write;
        mem_to_reg_out <= mem_to_reg;
        mem_read_out <= mem_read;
        mem_write_out <= mem_write;
        func3_out <= func3;
        branch_out <= branch;
        instr_out  <= instr;
        link_addr_out <= link_addr;
    end
end
endmodule