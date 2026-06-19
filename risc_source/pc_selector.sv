module pc_selector(
    input logic branch_taken,
    input logic jump,
    input logic [31:0] imm,
    input logic [31:0] pc,
    input logic [31:0] branch_target,
    output logic [31:0] next_pc);

always_comb begin
    if(jump) begin
        next_pc = branch_target;
    end
    else if (branch_taken) begin
        next_pc =branch_target;
    end
    else begin
        next_pc = pc + 4;
    end 
end
endmodule 