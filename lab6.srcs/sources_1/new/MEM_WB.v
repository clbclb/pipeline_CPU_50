module MEM_WB(
    input wire clock,
    input wire reset,
    input wire we,

    input wire [31:0] pc_in,
    input wire [31:0] memData_in,
    input wire [31:0] aluOut_in,
    input wire [4:0]  rd_in,

    input wire regWrite_in, memToReg_in,
    
    input wire [31:0] memWriteData_in,
    input wire [31:0] addr_in,
    input wire memWrite_in,
    
    input wire syscall_in,

    output reg [31:0] pc_out,
    output reg [31:0] memData_out,
    output reg [31:0] aluOut_out,
    output reg [4:0]  rd_out,

    output reg regWrite_out, memToReg_out,
    
    output reg [31:0] memWriteData_out,
    output reg [31:0] addr_out,
    output reg memWrite_out,
    
    output reg syscall_out
);
    always @(posedge clock) begin
        if (reset) begin
            pc_out <= 0;
            memData_out <= 0;
            aluOut_out <= 0;
            rd_out <= 0;
    
            regWrite_out <= 0;
            memToReg_out <= 0;
            
            memWriteData_out <= 0;
            addr_out <= 0;
            memWrite_out <= 0;
            
            syscall_out <= 0;
        end
        else if (we) begin
            pc_out <= pc_in;
            memData_out <= memData_in;
            aluOut_out <= aluOut_in;
            rd_out <= rd_in;
    
            regWrite_out <= regWrite_in;
            memToReg_out <= memToReg_in;
            
            memWriteData_out <= memWriteData_in;
            addr_out <= {{addr_in[31:2]}, {2{1'b0}}};
            memWrite_out <= memWrite_in;
            
            syscall_out <= syscall_in;
        end
    end
endmodule