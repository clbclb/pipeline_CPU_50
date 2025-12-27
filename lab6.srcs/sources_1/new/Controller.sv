module Controller(
    input wire [5:0] opcode,
    input wire [5:0] funct,
    input wire regimm_rt,
    
    output reg regWrite,  //?????§Õ??????
    output reg memRead,   //??????
    output reg memWrite,  //§Õ?????
    output reg regWrite_ra, //jal????pc+4§Õ??31??????
    output reg memToReg,  //?????§Õ??????  
    output reg aluSrcA,   //alu??????????shamt
    output reg aluSrcB,   //alu????????????????
    output reg regDst,    //§Õ????????rd
    output reg branch,    //??????
    output reg jump_ID,   //??ID?????????
    output reg jump_EX,   //??EX?????????
    output reg [4:0] aluCtrl, //alu???????
    output reg immSignEX,  //?????????????
    output reg [2:0] memType, //??????????????
    output reg keepPC,
    output reg mdu_start,
    output reg mdu_read,
    output reg mdu_write,
    output logic [2:0] mdu_op,
    output reg syscall   //syscall
);
    always @(*) begin
        regWrite = 0; regWrite_ra = 0; memRead = 0; memWrite = 0; memToReg = 0;
        aluSrcA = 0; aluSrcB = 0; regDst = 0; branch = 0; jump_ID = 0; jump_EX = 0; aluCtrl = 0;
        immSignEX = 0; memType = 0; syscall = 0; keepPC = 0;
        mdu_start = 0; mdu_read = 0; mdu_write = 0; mdu_op = 0;
        
        
        case (opcode)
            //R?????
            6'b000000: begin
                case(funct)
                    6'b100000: begin regWrite = 1; regDst = 1; aluCtrl = 5'b00000; end //add
                    6'b100001: begin regWrite = 1; regDst = 1; aluCtrl = 5'b00000; end //addu
                    6'b100010: begin regWrite = 1; regDst = 1; aluCtrl = 5'b00001; end //sub
                    6'b100011: begin regWrite = 1; regDst = 1; aluCtrl = 5'b00001; end //subu
                    
                    6'b000000: begin regWrite = 1; regDst = 1; aluCtrl = 5'b00010; aluSrcA = 1; end //sll
                    6'b000010: begin regWrite = 1; regDst = 1; aluCtrl = 5'b00011; aluSrcA = 1; end //srl
                    6'b000011: begin regWrite = 1; regDst = 1; aluCtrl = 5'b00100; aluSrcA = 1; end //sra
                    6'b000100: begin regWrite = 1; regDst = 1; aluCtrl = 5'b00010; end //sllv
                    6'b000110: begin regWrite = 1; regDst = 1; aluCtrl = 5'b00011; end //srlv
                    6'b000111: begin regWrite = 1; regDst = 1; aluCtrl = 5'b00100; end //srav
                    
                    6'b100100: begin regWrite = 1; regDst = 1; aluCtrl = 5'b00101; end //and
                    6'b100101: begin regWrite = 1; regDst = 1; aluCtrl = 5'b00110; end //or
                    6'b100110: begin regWrite = 1; regDst = 1; aluCtrl = 5'b00111; end //xor
                    6'b100111: begin regWrite = 1; regDst = 1; aluCtrl = 5'b01000; end //nor
                    
                    6'b101010: begin regWrite = 1; regDst = 1; aluCtrl = 5'b01001; end //slt
                    6'b101011: begin regWrite = 1; regDst = 1; aluCtrl = 5'b01010; end //sltu
                                      
                    6'b001000: begin jump_EX = 1; end //jr
                    6'b001001: begin jump_EX = 1; regWrite = 1; regDst = 1; keepPC = 1; end //jalr
                    
                    6'b011000: begin mdu_start = 1; mdu_op = 3'd4; end //mult
                    6'b011001: begin mdu_start = 1; mdu_op = 3'd5; end //multu
                    6'b011010: begin mdu_start = 1; mdu_op = 3'd6; end //div
                    6'b011011: begin mdu_start = 1; mdu_op = 3'd7; end //divu
                    6'b010000: begin mdu_read = 1; mdu_op = 3'd0; regDst = 1; regWrite = 1; end //mfhi
                    6'b010010: begin mdu_read = 1; mdu_op = 3'd1; regDst = 1; regWrite = 1; end //mflo
                    6'b010001: begin mdu_write = 1; mdu_op = 3'd2; end //mthi
                    6'b010011: begin mdu_write = 1; mdu_op = 3'd3; end //mthi
                    
                    6'b001100: begin syscall=1; end //syscall
                endcase
            end
            
            6'b001111: begin regWrite = 1; aluSrcB = 1; aluCtrl = 5'b01011; end // lui
            
            //I?????
            6'b001000: begin regWrite = 1; aluSrcB = 1; immSignEX = 1; aluCtrl = 5'b00000; end //addi
            6'b001001: begin regWrite = 1; aluSrcB = 1; immSignEX = 1; aluCtrl = 5'b00000; end //addiu
            6'b001100: begin regWrite = 1; aluSrcB = 1; aluCtrl = 5'b00101; end //andi
            6'b001101: begin regWrite = 1; aluSrcB = 1; aluCtrl = 5'b00110; end // ori
            6'b001110: begin regWrite = 1; aluSrcB = 1; aluCtrl = 5'b00111; end // xori
            6'b001010: begin regWrite = 1; aluSrcB = 1; immSignEX = 1; aluCtrl = 5'b01001; end // slti
            6'b001011: begin regWrite = 1; aluSrcB = 1; immSignEX = 1;aluCtrl = 5'b01010; end // sltiu
            
            //??????
            //load
            6'b100000: begin regWrite = 1; memRead = 1; memToReg = 1; aluSrcB = 1; aluCtrl = 5'b00000; immSignEX = 1; memType = 3'b000; end // lb
            6'b100100: begin regWrite = 1; memRead = 1; memToReg = 1; aluSrcB = 1; aluCtrl = 5'b00000; immSignEX = 1; memType = 3'b001; end // lbu
            6'b100001: begin regWrite = 1; memRead = 1; memToReg = 1; aluSrcB = 1; aluCtrl = 5'b00000; immSignEX = 1; memType = 3'b010; end // lh
            6'b100101: begin regWrite = 1; memRead = 1; memToReg = 1; aluSrcB = 1; aluCtrl = 5'b00000; immSignEX = 1; memType = 3'b011; end // lhu
            6'b100011: begin regWrite = 1; memRead = 1; memToReg = 1; aluSrcB = 1; aluCtrl = 5'b00000; immSignEX = 1; memType = 3'b100; end // lw
            //store
            6'b101000: begin memWrite = 1; aluSrcB = 1; aluCtrl = 5'b00000; immSignEX = 1; memType = 3'b101; end // sb
            6'b101001: begin memWrite = 1; aluSrcB = 1; aluCtrl = 5'b00000; immSignEX = 1; memType = 3'b110; end // sh
            6'b101011: begin memWrite = 1; aluSrcB = 1; aluCtrl = 5'b00000; immSignEX = 1; memType = 3'b111; end // sw
            
            //??????
            6'b000100: begin branch = 1; aluCtrl = 5'b00001; immSignEX = 1; end // beq
            6'b000101: begin branch = 1; aluCtrl = 5'b10000; immSignEX = 1; end //bne
            6'b000110: begin branch = 1; aluCtrl = 5'b10001; immSignEX = 1; end //blez
            6'b000111: begin branch = 1; aluCtrl = 5'b10010; immSignEX = 1; end //bgtz
            6'b000001: begin 
                branch = 1; aluCtrl = regimm_rt ? 5'b10011 : 5'b10100; immSignEX = 1;  //bgez , bltz
            end
            
            
            6'b000010: begin jump_ID = 1; end // j
            6'b000011: begin jump_ID = 1; regWrite = 1; regWrite_ra = 1; end // jal
            
        endcase
    end
endmodule
