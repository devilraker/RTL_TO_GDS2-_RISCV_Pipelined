module IF_ID(
    input logic clk,reset,
    input logic [31:0] instr, pc,
    input logic stall,
    input logic flush,
    output logic [31:0] instr_out,pc_out
);


    always_ff @(posedge clk or posedge reset) begin
    if(reset) begin
        instr_out <= 32'b0;
        pc_out <= 32'b0;
    end
    else if (flush) begin
        instr_out <= 32'b0;
        pc_out <= 32'b0;
    end
    else if(stall) begin
        instr_out <= instr_out;
        pc_out <= pc_out;
    end
    else begin
        instr_out <= instr;
        pc_out <= pc;
    end
end

endmodule