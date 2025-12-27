module ID_EX(
    input wire clock,
    input wire reset,
    input wire we,

    input  wire [31:0] pc_in,
    input  wire [31:0] rsData_in,
    input  wire [31:0] rtData_in,
    input  wire [15:0] imm_in,
    input  wire [4:0]  rs_in,
    input  wire [4:0]  rt_in,
    input  wire [4:0]  rd_in,

    input  wire regWrite_in,
    input  wire regWrite_ra_in,
    input  wire memRead_in,
    input  wire memWrite_in,
    input  wire memToReg_in,
    input  wire aluSrcA_in,
    input  wire aluSrcB_in,
    input  wire regDst_in,
    input  wire branch_in,
    input  wire jump_in,
    input  wire [4:0] aluCtrl_in,
    input  wire immSignEX_in,
    input  wire [4:0] shamt_in,
    input  wire [2:0] memType_in,
    input  wire keepPC_in, 
    
    input wire mdu_start_in,
    input wire mdu_read_in,
    input wire mdu_write_in,
    input logic [2:0] mdu_op_in,
    
    input wire syscall_in,
    
    input wire jump_ID_in,
    input wire [31:0] instr_in,

    output reg [31:0] pc_out,
    output reg [31:0] rsData_out,
    output reg [31:0] rtData_out,
    output reg [15:0] imm_out,
    output reg [4:0]  rs_out,
    output reg [4:0]  rt_out,
    output reg [4:0]  rd_out,

    output reg regWrite_out,
    output reg regWrite_ra_out,
    output reg memRead_out,
    output reg memWrite_out,
    output reg memToReg_out,
    output reg aluSrcA_out,
    output reg aluSrcB_out,
    output reg regDst_out,
    output reg branch_out,
    output reg jump_out,
    output reg [4:0] aluCtrl_out,
    output reg immSignEX_out,
    output reg [4:0] shamt_out,
    output reg [2:0] memType_out,
    output reg keepPC_out,
    
    output reg mdu_start_out,
    output reg mdu_read_out,
    output reg mdu_write_out,
    output logic [2:0] mdu_op_out,
    
    output reg syscall_out, 
    
    output reg jump_ID_out,
    output reg [31:0] instr_out
);

    always @(posedge clock) begin
        if (reset) begin
            pc_out <= 0;
            rsData_out <= 0;
            rtData_out <= 0;
            imm_out <= 0;
    
            rs_out <= 0;
            rt_out <= 0;
            rd_out <= 0;
    
            regWrite_out <= 0;
            regWrite_ra_out <= 0;
            memRead_out <= 0;
            memWrite_out <= 0;
            memToReg_out <= 0;
            aluSrcA_out <= 0;
            aluSrcB_out <= 0;
            regDst_out <= 0;
            branch_out <= 0;
            jump_out <= 0;
            aluCtrl_out <= 0;
            immSignEX_out <= 0;
            shamt_out <= 0;
            memType_out <= 0;
            keepPC_out <= 0;
            
            mdu_start_out <= 0;
            mdu_read_out <= 0;
            mdu_write_out <= 0;
            mdu_op_out <= 0;
            
            syscall_out <= 0;
            jump_ID_out <= 0;
            instr_out <= 0;
        end
        else if (we) begin
            pc_out <= pc_in;
            rsData_out <= rsData_in;
            rtData_out <= rtData_in;
            imm_out <= imm_in;
    
            rs_out <= rs_in;
            rt_out <= rt_in;
            rd_out <= rd_in;
    
            regWrite_out <= regWrite_in;
            regWrite_ra_out <= regWrite_ra_in;
            memRead_out <= memRead_in;
            memWrite_out <= memWrite_in;
            memToReg_out <= memToReg_in;
            aluSrcA_out <= aluSrcA_in;
            aluSrcB_out <= aluSrcB_in;
            regDst_out <= regDst_in;
            branch_out <= branch_in;
            jump_out <= jump_in;
            aluCtrl_out <= aluCtrl_in;
            immSignEX_out <= immSignEX_in;
            shamt_out <= shamt_in;
            memType_out <= memType_in;
            keepPC_out <= keepPC_in;
            
            mdu_start_out <= mdu_start_in;
            mdu_read_out <= mdu_read_in;
            mdu_write_out <= mdu_write_in;
            mdu_op_out <= mdu_op_in;
            
            syscall_out <= syscall_in;
            
            jump_ID_out <= jump_ID_in;
            instr_out <= instr_in;
        end
        
    end

endmodule
