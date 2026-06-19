module MEM_stage(
    input logic clk,
    input logic mem_write,//
    input logic mem_read,//
    input logic [31:0] alu_result,//
    input logic [31:0] rd2,//
    input logic [4:0] rd,
    input logic zero,
    input logic reg_write,
    input logic mem_to_reg,   
    input logic [2:0] func3,//
    input logic [31:0] instr,
    output logic [31:0] wd_nl,//
    output logic [31:0] memory_debug,//
    output logic zero_out,
    output logic [4:0] rd_out,
    output logic reg_write_out,
    output logic mem_to_reg_out,
    output logic [31:0] alu_result_out,
    output logic [31:0] instr_out
);
    assign rd_out = rd;
    assign zero_out = zero;
    assign reg_write_out = reg_write;
    assign mem_to_reg_out = mem_to_reg;
    assign alu_result_out = alu_result;
    assign instr_out = instr;

    memory_ram memory_ram_inst(
        .clk(clk),                  // i/p
        .memory_write(mem_write),   // i/p
        .memory_read(mem_read),     // i/p
        .addr(alu_result),          // i/p
        .write_data(rd2),           // i/p
        .func3(func3),              // i/p
        .read_data(wd_nl),          // o/p
        .memory_debug(memory_debug)); // o/p 
endmodule