
module ProgramCounter(
    input wire clock,
    input wire reset,
    input wire we,
    input wire [31:0] next_pc,
    output reg [31:0] pc
);

    always @(posedge clock) begin
        if (reset)
            pc <= 32'h00003000;
        else if (we)
            pc <= next_pc + 4;
    end
endmodule
