module IF_ID(
    input wire clock,
    input wire reset,
    input wire we,
    input wire [31:0] pc_in,
    input wire [31:0] instr_in,
    output reg [31:0] pc_out,
    output reg [31:0] instr_out
);
    always @(posedge clock) begin
        if (reset) begin
            pc_out <= 0;
            instr_out <= 0;
        end
        else if (we) begin
            pc_out <= pc_in;
            instr_out <= instr_in;
        end
    end
endmodule
