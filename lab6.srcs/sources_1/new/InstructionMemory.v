module InstructionMemory(
    input wire [31:0] addr,
    output wire [31:0] instr
);
    reg [31:0] mem[0 : 2047];
    initial begin
        $readmemh("E:/cpu_design/lab6/mips.in", mem);
    end
    wire [31:0] word_addr = (addr - 32'h00003000) >> 2;
    assign instr = mem[word_addr];
endmodule
