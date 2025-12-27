module RegisterFile(
    input wire clock,
    input wire we,
    input wire [4:0] rs,
    input wire [4:0] rt,
    input wire [4:0] rd,
    input wire [31:0] wdata,
    output wire [31:0] rsData,
    output wire [31:0] rtData,
    output wire [31:0] syscall_v0,
    output wire [31:0] syscall_a0
);

    reg [31:0] regs[0: 31];
    integer i;
    
    initial begin
        for (i = 0; i < 32; i = i + 1) regs[i] = 0;
    end
    
    assign rsData = regs[rs];
    assign rtData = regs[rt];
    
    assign syscall_v0 = regs[2];
    assign syscall_a0 = regs[4];
    
    always @(posedge clock) begin
        if (we && rd != 0) begin
            regs[rd] <= wdata;
        end
    end
    
//    always@(posedge clock) begin
//        if (regs[2][15:0] == 16'd0) begin
//            $display("%h", regs[2]);
//        end
//    end
endmodule
