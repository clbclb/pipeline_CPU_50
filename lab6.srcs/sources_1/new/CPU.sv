`timescale 1ns / 1ps

`include "MultiplicationDivisionUnit.sv"

module TopLevel(
    input wire clock,
    input wire reset
);

    wire lw_stall, branch_succ, ID_EX_jump, busy; 
    
    wire [31:0] pc;
    wire [31:0] next_pc;
    wire pc_we = (lw_stall || busy) ? 0 : 1;
    
    //PC
    ProgramCounter pc_reg (
        .clock(clock),
        .reset(reset),
        .we(pc_we),
        .next_pc(next_pc),
        .pc(pc)
    );
    
    //IM
    wire [31:0] instr;
    
    InstructionMemory imem_inst(
        .addr(next_pc),
        .instr(instr)
    );
    
    //IF/ID
    wire [31:0] IF_ID_pc;
    wire [31:0] IF_ID_instr;
    wire IF_ID_we = (lw_stall || busy) ? 0 : 1;
    
    IF_ID if_id_reg(
        .clock(clock),
        .reset(reset),
        .we(IF_ID_we),
        .pc_in(next_pc),
        .instr_in(instr),
        
        .pc_out(IF_ID_pc),
        .instr_out(IF_ID_instr)
    );
    
    //ID
    wire [5:0] opcode = IF_ID_instr[31:26];
    wire [4:0] rs = IF_ID_instr[25:21];
    wire [4:0] rt = IF_ID_instr[20:16];
    wire [4:0] rd = IF_ID_instr[15:11];
    wire [15:0] immExt = IF_ID_instr[15:0];
    wire [4:0] shamt = IF_ID_instr[10:6];
    wire [5:0] funct = IF_ID_instr[5:0];
    
    wire regimm_rt = IF_ID_instr[16];
    
    
    //Countroller
    wire regWrite, regWrite_ra, memRead, memWrite, memToReg;
    wire aluSrcA, aluSrcB, regDst, branch;
    wire syscall;
    wire [4:0] aluCtrl;
    wire jump_ID;
    wire jump_EX, immSignEX;
    wire [2:0] memType;
    wire keepPC;
    wire mdu_start, mdu_read, mdu_write; 
    logic [2:0] mdu_op;
    
    Controller ctrl(
        .opcode(opcode),
        .funct(funct),
        .regWrite(regWrite),
        .regWrite_ra(regWrite_ra),
        .memRead(memRead),
        .memWrite(memWrite),
        .memToReg(memToReg),
        .aluSrcA(aluSrcA),
        .aluSrcB(aluSrcB),
        .regDst(regDst),
        .branch(branch),
        .jump_ID(jump_ID),
        .jump_EX(jump_EX),
        .aluCtrl(aluCtrl),
        .immSignEX(immSignEX),
        .memType(memType),
        .syscall(syscall),
        .regimm_rt(regimm_rt),
        .keepPC(keepPC),
        .mdu_start(mdu_start),
        .mdu_read(mdu_read),
        .mdu_write(mdu_write),
        .mdu_op(mdu_op)
    );
    
    
    //RF
    wire [31:0] rsData, rtData;
    
    wire [31:0] MEM_WB_pc;
    wire [31:0] MEM_WB_memData;
    wire [31:0] MEM_WB_aluOut;
    wire [4:0] MEM_WB_rd;
    wire MEM_WB_regWrite;
    wire MEM_WB_memToReg;
    wire [31:0] MEM_WB_addr, MEM_WB_memWriteData;
    wire MEM_WB_memWrite;
    
    wire MEM_WB_syscall;
    wire [31:0] syscall_v0;
    wire [31:0] syscall_a0;
    
    wire [31:0] wbData = MEM_WB_memToReg ? MEM_WB_memData : MEM_WB_aluOut;
    
    RegisterFile rf(
        .clock(clock),
        .we(MEM_WB_regWrite),
        .rs(rs),
        .rt(rt),
        .rd(MEM_WB_rd),
        .wdata(wbData),
        .rsData(rsData),
        .rtData(rtData),
        .syscall_v0(syscall_v0),
        .syscall_a0(syscall_a0)
    );
    
    //ID/EX
    
    wire [31:0] ID_EX_rsData_in = (MEM_WB_regWrite && MEM_WB_rd && MEM_WB_rd == rs) ? wbData : rsData;
    wire [31:0] ID_EX_rtData_in = (MEM_WB_regWrite && MEM_WB_rd && MEM_WB_rd == rt) ? wbData : rtData;
    
    wire [31:0] ID_EX_pc, ID_EX_rsData, ID_EX_rtData;
    wire [15:0] ID_EX_imm;
    wire [4:0] ID_EX_rs, ID_EX_rt, ID_EX_rd;
    wire ID_EX_regWrite, ID_EX_regWrite_ra, ID_EX_memRead, ID_EX_memWrite, ID_EX_memToReg;
    wire ID_EX_aluSrcA, ID_EX_aluSrcB, ID_EX_regDst, ID_EX_branch;
    wire [4:0] ID_EX_aluCtrl;
    wire ID_EX_immSignEX;
    wire [2:0] ID_EX_memType;
    wire [4:0] ID_EX_shamt;
    wire ID_EX_keepPC;
    wire ID_EX_mdu_start, ID_EX_mdu_read, ID_EX_mdu_write;
    logic [2:0] ID_EX_mdu_op;
    wire ID_EX_syscall;
    wire ID_EX_jump_ID;
    wire [31:0] ID_EX_instr;
    
    assign lw_stall = ID_EX_memRead && ID_EX_rt && (ID_EX_rt == rs || ID_EX_rt == rt); 
    
    wire ID_EX_we = busy ? 0 : 1;
    wire ID_EX_reset = reset || lw_stall;// || branch_succ || ID_EX_jump;
    ID_EX id_ex_reg(
        .clock(clock),
        .reset(ID_EX_reset),
        .we(ID_EX_we),
        .pc_in(IF_ID_pc),
        .rsData_in(ID_EX_rsData_in),
        .rtData_in(ID_EX_rtData_in),
        .imm_in(immExt),
        .rs_in(rs),
        .rt_in(rt),
        .rd_in(rd),

        .regWrite_in(regWrite),
        .regWrite_ra_in(regWrite_ra),
        .memRead_in(memRead),
        .memWrite_in(memWrite),
        .memToReg_in(memToReg),
        .aluSrcA_in(aluSrcA),
        .aluSrcB_in(aluSrcB),
        .regDst_in(regDst),
        .branch_in(branch),
        .jump_in(jump_EX),
        .aluCtrl_in(aluCtrl),
        .immSignEX_in(immSignEX),
        .shamt_in(shamt),
        .memType_in(memType),
        .keepPC_in(keepPC),
        
        .syscall_in(syscall),
        
        .mdu_start_in(mdu_start),
        .mdu_read_in(mdu_read),
        .mdu_write_in(mdu_write),
        .mdu_op_in(mdu_op),
        
        .jump_ID_in(jump_ID),
        .instr_in(IF_ID_instr),

        .pc_out(ID_EX_pc),
        .rsData_out(ID_EX_rsData),
        .rtData_out(ID_EX_rtData),
        .imm_out(ID_EX_imm),
        .rs_out(ID_EX_rs),
        .rt_out(ID_EX_rt),
        .rd_out(ID_EX_rd),

        .regWrite_out(ID_EX_regWrite),
        .regWrite_ra_out(ID_EX_regWrite_ra),
        .memRead_out(ID_EX_memRead),
        .memWrite_out(ID_EX_memWrite),
        .memToReg_out(ID_EX_memToReg),
        .aluSrcA_out(ID_EX_aluSrcA),
        .aluSrcB_out(ID_EX_aluSrcB),
        .regDst_out(ID_EX_regDst),
        .branch_out(ID_EX_branch),
        .jump_out(ID_EX_jump),
        .aluCtrl_out(ID_EX_aluCtrl),
        .immSignEX_out(ID_EX_immSignEX),
        .shamt_out(ID_EX_shamt),
        .memType_out(ID_EX_memType),
        .keepPC_out(ID_EX_keepPC),
        
         .mdu_start_out(ID_EX_mdu_start),
         .mdu_read_out(ID_EX_mdu_read),
         .mdu_write_out(ID_EX_mdu_write),
         .mdu_op_out(ID_EX_mdu_op),
         
         .syscall_out(ID_EX_syscall),
         
         .jump_ID_out(ID_EX_jump_ID),
         .instr_out(ID_EX_instr)
    );
    
    
    wire [31:0] EX_MEM_pc, EX_MEM_aluOut, EX_MEM_rtData;
    wire [4:0] EX_MEM_rd;
    wire EX_MEM_regWrite, EX_MEM_memRead, EX_MEM_memWrite, EX_MEM_memToReg, EX_MEM_branch;
    wire [2:0] EX_MEM_memType;
    wire EX_MEM_syscall;
    
    //EX
    
    wire [31:0] rs_mux = (MEM_WB_regWrite && MEM_WB_rd && MEM_WB_rd == ID_EX_rs) ? wbData : ID_EX_rsData;
    wire [31:0] EX_rsData = (EX_MEM_regWrite && EX_MEM_rd && EX_MEM_rd == ID_EX_rs) ? EX_MEM_aluOut : rs_mux;
    
    wire [31:0] rt_mux = (MEM_WB_regWrite && MEM_WB_rd && MEM_WB_rd == ID_EX_rt) ? wbData : ID_EX_rtData;
    wire [31:0] EX_rtData = (EX_MEM_regWrite && EX_MEM_rd && EX_MEM_rd == ID_EX_rt) ? EX_MEM_aluOut : rt_mux;
    
    wire [31:0] imm_tmp = ID_EX_immSignEX ? {{16{ID_EX_imm[15]}}, ID_EX_imm[15:0]} : {{16{1'b0}}, ID_EX_imm[15:0]};
    
    wire [31:0] aluA = ID_EX_aluSrcA ? {{27{1'b0}}, ID_EX_shamt[4:0]} : EX_rsData;
    wire [31:0] aluB = ID_EX_aluSrcB ? imm_tmp : EX_rtData;
    wire [31:0] alu_tmp, aluResult;
    wire zero;
   
    ALU alu_inst(
        .A(aluA),
        .B(aluB),
        .aluCtrl(ID_EX_aluCtrl),
        .result(alu_tmp),
        .zero(zero)
    );
    
//    assign busy = 0;
    wire [31:0] mdu_out;
    MultiplicationDivisionUnit mul_di_alu(
        .reset(reset),
        .clock(clock),
        .busy(busy),
        .operand1(aluA),
        .operand2(aluB),
        .operation(mdu_operation_t'(ID_EX_mdu_op)),
        .start(ID_EX_mdu_start),
        .dataRead(mdu_out)
    );
   
    wire [4:0] ex_writeReg = ID_EX_regWrite_ra ? 5'b11111 : 
                              ID_EX_regDst ? ID_EX_rd : ID_EX_rt;
    
    assign aluResult = (ID_EX_keepPC || ID_EX_regWrite_ra) ? ID_EX_pc + 8 : 
                        ID_EX_mdu_read ? mdu_out : alu_tmp;
    assign branch_succ = zero && ID_EX_branch;
    
    assign next_pc = branch_succ ? ID_EX_pc + 4 + (imm_tmp << 2) :
                ID_EX_jump ? EX_rsData :
                ID_EX_jump_ID ? {ID_EX_pc[31:28], ID_EX_instr[25:0], 2'b00} : pc;
   
   //EX/MEM
   
    wire EX_MEM_we = busy ? 0 : 1;
    EX_MEM ex_mem_reg(
        .clock(clock),
        .reset(reset),
        .we(EX_MEM_we),
        
        .pc_in(ID_EX_pc),
        .aluOut_in(aluResult),
        .rtData_in(EX_rtData),
        .rd_in(ex_writeReg),
        
        .regWrite_in(ID_EX_regWrite),
        .memRead_in(ID_EX_memRead),
        .memWrite_in(ID_EX_memWrite),
        .memToReg_in(ID_EX_memToReg),
        .branch_in(ID_EX_branch),
        .memType_in(ID_EX_memType),
        
        .syscall_in(ID_EX_syscall),
        
        .pc_out(EX_MEM_pc),
        .aluOut_out(EX_MEM_aluOut),
        .rtData_out(EX_MEM_rtData),
        .rd_out(EX_MEM_rd),
        
        .regWrite_out(EX_MEM_regWrite),
        .memRead_out(EX_MEM_memRead),
        .memWrite_out(EX_MEM_memWrite),
        .memToReg_out(EX_MEM_memToReg),
        .branch_out(EX_MEM_branch),
        .memType_out(EX_MEM_memType),
        
        .syscall_out(EX_MEM_syscall)
    );
   
   //MEM
    wire [31:0] memData, memWriteData;
    
    always @(posedge clock) begin
        if (MEM_WB_pc != 0 && MEM_WB_regWrite && !busy) begin
            $display("@%h: $%d <= %h", MEM_WB_pc, MEM_WB_rd, wbData);
        end
        if (MEM_WB_memWrite && !busy) begin
            $display("@%h: *%h <= %h", MEM_WB_pc, MEM_WB_addr, MEM_WB_memWriteData);
        end
        if (MEM_WB_syscall) begin
            case (syscall_v0)
                32'd1 : $display("%d", syscall_a0);
                32'd10: $finish;
            endcase
        end
    end
   
    DataMemory dmem_inst(
        .clock(clock),
        .we(EX_MEM_memWrite),
        .addr(EX_MEM_aluOut),
        .memType(EX_MEM_memType),
        .wdata(EX_MEM_rtData),
        .rdata(memData),
        .memWriteData(memWriteData)
    );
    
    wire MEM_WB_we = busy ? 0 : 1;
    
    MEM_WB mem_wb_reg(
        .clock(clock),
        .reset(reset),
        .we(MEM_WB_we),
        
        .pc_in(EX_MEM_pc),
        .memData_in(memData),
        .aluOut_in(EX_MEM_aluOut),
        .rd_in(EX_MEM_rd),
        
        .regWrite_in(EX_MEM_regWrite),
        .memToReg_in(EX_MEM_memToReg),
        
        .addr_in(EX_MEM_aluOut),
        .memWriteData_in(memWriteData),
        .memWrite_in(EX_MEM_memWrite),
        
        .syscall_in(EX_MEM_syscall),
        
        .pc_out(MEM_WB_pc),
        .memData_out(MEM_WB_memData),
        .aluOut_out(MEM_WB_aluOut),
        .rd_out(MEM_WB_rd),
        
        .regWrite_out(MEM_WB_regWrite),
        .memToReg_out(MEM_WB_memToReg),
        
        .addr_out(MEM_WB_addr),
        .memWriteData_out(MEM_WB_memWriteData),
        .memWrite_out(MEM_WB_memWrite),
        
        .syscall_out(MEM_WB_syscall)
    );
endmodule
