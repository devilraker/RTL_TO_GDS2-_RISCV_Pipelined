`timescale 1ns / 1ps

module registers(
    input  logic clk,
    input  logic reset,
    input  logic we,
    input  logic [4:0] rs1,
    input  logic [4:0] rs2,
    input  logic [4:0] rd,
    input  logic [31:0] wd,

    output logic [31:0] rd1,
    output logic [31:0] rd2,
    output logic [1023:0] register_debug
);

logic [31:0] reg_file [31:0];

integer i;
integer j;
integer k;

initial begin
    for (i = 0; i < 32; i++) begin
        reg_file[i] = 32'b0;
    end
end

always_comb begin
    rd1 = reg_file[rs1];
    rd2 = reg_file[rs2];
end

always_comb begin
    for (j = 0; j < 32; j++) begin
        register_debug[j*32 +: 32] = reg_file[j];
    end
end

always_ff @(posedge clk) begin

    reg_file[0] <= 32'b0;

    if (reset) begin
        for (k = 0; k < 32; k++) begin
            reg_file[k] <= 32'b0;
        end
    end
    else begin
        if (we && (rd != 5'b0)) begin
            reg_file[rd] <= wd;
        end
    end

end

endmodule