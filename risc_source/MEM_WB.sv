module MEM_WB(
    input clk,reset,
    input logic [31:0] wd_nl,
    input logic [31:0] memory_debug,
    input logic zero,
    input logic [31:0] alu_result,
    input logic [4:0] rd,
    input logic reg_write,
    input logic mem_to_reg,
    input logic [31:0] instr,
    input logic [31:0] link_addr,
    output logic [31:0] wd_nl_out,
    output logic [31:0] memory_debug_out,
    output logic [31:0] alu_result_out,
    output logic zero_out,
    output logic [4:0] rd_out,
    output logic reg_write_out,
    output logic mem_to_reg_out,
    output logic [31:0] instr_out,
    output logic [31:0] link_addr_out
);

always_ff @(posedge clk or posedge reset) begin
    if(reset) begin
        wd_nl_out         <= 32'b0;
        memory_debug_out  <= 32'b0;
        alu_result_out    <= 32'b0;
        zero_out          <= 1'b0;
        rd_out            <= 5'b0;
        reg_write_out     <= 1'b0;
        mem_to_reg_out    <= 1'b0;
        instr_out         <= 32'b0;
        link_addr_out     <= 32'b0;
    end
    else begin
        wd_nl_out         <= wd_nl;
        memory_debug_out  <= memory_debug;
        alu_result_out    <= alu_result;
        zero_out          <= zero;
        rd_out            <= rd;
        reg_write_out     <= reg_write;
        mem_to_reg_out    <= mem_to_reg;
        instr_out         <= instr;
        link_addr_out     <= link_addr;
    end
end
endmodule