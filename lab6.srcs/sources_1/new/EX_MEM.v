module EX_MEM(
    input wire clock,
    input wire reset,
    input wire we,

    input wire [31:0] pc_in,
    input wire [31:0] aluOut_in,
    input wire [31:0] rtData_in,
    input wire [4:0]  rd_in,

    input wire regWrite_in, memRead_in, memWrite_in, memToReg_in, branch_in,
    input wire [2:0] memType_in,
    
    input wire syscall_in,

    output reg [31:0] pc_out,
    output reg [31:0] aluOut_out,
    output reg [31:0] rtData_out,
    output reg [4:0]  rd_out,

    output reg regWrite_out, memRead_out, memWrite_out, memToReg_out, branch_out,
    output reg [2:0] memType_out,
    
    output reg syscall_out
);
    always @(posedge clock) begin
        if (reset) begin
            pc_out <= 0;
            aluOut_out <= 0;
            rtData_out <= 0;
            rd_out <= 0;
    
            regWrite_out <= 0;
            memRead_out <= 0;
            memWrite_out <= 0;
            memToReg_out <= 0;
            branch_out <= 0;
            memType_out <= 0;
            syscall_out <= 0;
        end
        else if (we) begin
            pc_out <= pc_in;
            aluOut_out <= aluOut_in;
            rtData_out <= rtData_in;
            rd_out <= rd_in;
    
            regWrite_out <= regWrite_in;
            memRead_out <= memRead_in;
            memWrite_out <= memWrite_in;
            memToReg_out <= memToReg_in;
            branch_out <= branch_in;
            memType_out <= memType_in;
            syscall_out <= syscall_in;
        end
    end
endmodule