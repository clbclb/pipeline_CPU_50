姓名：陈礼邦

学号：2023201805

# 0、测试结果

我的代码能够通过所有的测试点，包括随机测试点和给定的测试点。个人觉得随机测试比给定的测试强度更大，会覆盖全部的语法，稍微有瑕疵都会过不了。

```
add-1.asm : my output is 49995000 ; answer is 49995000 ac
add-2.asm : my output is 49995000 ; answer is 49995000 ac
add-4.asm : my output is 49995000 ; answer is 49995000 ac
add-8.asm : my output is 49995000 ; answer is 49995000 ac
floyd.asm : my output is 1314 ; answer is 1314 ac
gcd-hardmul.asm : my output is 1 ; answer is 1 ac
gcd-softmul.asm : my output is 1 ; answer is 1 ac
lfsr.asm : my output is 1431655935 ; answer is 1431655935 ac
pointer-chasing.asm : my output is 1040 ; answer is 1040 ac
```

文件目录中test.cpp是用来测试的脚本需要预先配置好iverilog和vvp（windows系统）。

需要注意的是随机测试点里面有一大堆死循环，需要修改mips_tb.v的循环数，否则会爆炸。


# 1、处理R型指令（ALU）

这一些ALU指令都是R型的

## R型指令格式（32位）

| 位置 | 31-26 | 25-21 | 20-16 | 15-11 | 10-6 | 5-0 |
|------|-------|-------|-------|-------|------|-----|
| 字段 | opcode | rs    | rt    | rd    | shamt| funct |
| 位数 | 6位   | 5位   | 5位   | 5位   | 5位  | 6位  |

## 各字段含义：
- **opcode**：操作码，对于所有R型指令都是`000000`（二进制）
- **rs**：第一个源操作数寄存器
- **rt**：第二个源操作数寄存器
- **rd**：目的寄存器
- **shamt**：移位量（仅移位指令使用）
- **funct**：功能码 - 这是区分不同R型指令的关键

## 具体指令的功能码示例：
| 指令 | funct（二进制） | 说明 |
|------|----------------|------|
| ADD  | 100000 | 有符号加法 |
| ADDU | 100001 | 无符号加法 |
| SUB  | 100010 | 有符号减法 |
| SUBU | 100011 | 无符号减法 |
| SLL  | 000000 | 逻辑左移（shamt指定移位量） |
| SRL  | 000010 | 逻辑右移（shamt指定移位量） |
| SRA  | 000011 | 算术右移（shamt指定移位量） |
| SLLV | 000100 | 变量逻辑左移（rs指定移位量） |
| SRLV | 000110 | 变量逻辑右移（rs指定移位量） |
| SRAV | 000111 | 变量算术右移（rs指定移位量） |
| AND  | 100100 | 按位与 |
| OR   | 100101 | 按位或 |
| XOR  | 100110 | 按位异或 |
| NOR  | 100111 | 按位或非 |
| SLT  | 101010 | 有符号比较（小于则置1） |
| SLTU | 101011 | 无符号比较（小于则置1） |

对于ADD,ADDU,SUB,SUBU来说，有没有符号都是不影响答案的（因为不用考虑异常）。

对于移位操作，都是用rt寄存器作为源操作数

目前ALU需要的操作有：

    1.加法 0000
    2.减法 0001
    3.左移 0010
    4.逻辑右移 0011
    5.算数右移 0100
    6. 与 0101
    7. 或 0110
    8. 异或 0111
    9. 或非 1000
    10. 有符号比较 1001
    11. 无符号比较 1010
    12. 加载立即数到高位 1011

给ALU加上这些操作即可。

# 2、 处理I型指令（ALU）

## I型指令标准格式（32位）

| 位置 | 31-26 | 25-21 | 20-16 | 15-0 |
|------|-------|-------|-------|------|
| 字段 | opcode | rs | rt | immediate |
| 位数 | 6位 | 5位 | 5位 | 16位 |

## 具体指令的opcode值：

| 指令 | opcode（二进制/十六进制） | 功能描述 |
|------|-------------------------|----------|
| ADDI | 001000 (0x08) | 有符号立即数加法（检查溢出） |
| ADDIU | 001001 (0x09) | 无符号立即数加法（不检查溢出） |
| ANDI | 001100 (0x0C) | 立即数与运算（零扩展） |
| ORI | 001101 (0x0D) | 立即数或运算（零扩展） |
| XORI | 001110 (0x0E) | 立即数异或运算（零扩展） |
| SLTI | 001010 (0x0A) | 有符号立即数比较（小于则置1） |
| SLTIU | 001011 (0x0B) | 无符号立即数比较（小于则置1） |

## 格式细节：

### 通用语法：`指令 rt, rs, immediate`
- **rs**：源寄存器（提供第一个操作数）
- **rt**：目标寄存器（存储运算结果）
- **immediate**：16位立即数（第二个操作数）

信号：

```v
module Controller(
    input wire [5:0] opcode,
    input wire [5:0] funct,
    
    output reg regWrite,  //将结果写回寄存器
    output reg memRead,   //读取内存
    output reg memWrite,  //写回内存
    output reg regWrite_ra, //jal，将pc+4写入31号寄存器
    output reg memToReg,  //将内存写入寄存器  
    output reg aluSrcA,   //alu第一个数要用shamt
    output reg aluSrcB,   //alu第二个数要用立即数
    output reg regDst,    //写入的寄存器为rd
    output reg branch,    //分支指令
    output reg jump_ID,   //在ID发生的跳转
    output reg jump_EX,   //在EX发生的跳转
    output reg [3:0] aluCtrl, //alu的运算方式
    output reg immSignEX,  //符号扩展立即数
    output reg syscall   //syscall
);
```

因为原来已经写了ALU第二个port选择寄存器或者立即数，因此依然可以沿用，主要是还需要一个判断立即数是否符号扩展的信号。

# 3、处理读取，写入内存操作

首先引入信号量 wire [2:0] memType;

需要的操作有：

    1. LB 000
    2. LBU 001
    3. LH 010
    4. LHU 011
    5. LW 100
    6. SB 101
    7. SH 110
    8. SW 111

还有输出的方式也需要改变，需要在MEM/WB阶段记录一下写入的字节的值。让写回寄存器，写入内存都在WB阶段输出。

因此我给MEM/WB阶段多加入3个信号

```v
wire [31:0] MEM_WB_addr, MEM_WB_memWriteData;
wire MEM_WB_memWrite;
```

然后需要根据不同的指令以及最后两位的值讨论一下。

# 4、 处理分支和跳转

目前我一共写了4个全局信号

```
wire lw_stall, branch_succ;
wire jump_ID, ID_EX_jump; 
```

优先级是 lw_stall = branch_succ = ID_EX_jump > jump_ID

先写一下我原来对于每个元件对信号的处理

PC : 
```v
wire pc_we = lw_stall ? 0 : 1; //只有lw_stall的时候阻塞写入

assign next_pc = branch_succ ? ID_EX_pc + 4 + (imm_tmp << 2) :
                ID_EX_jump ? EX_rsData :
                jump_ID ? {IF_ID_pc[31:28], IF_ID_instr[25:0], 2'b00} :
                pc + 4;
```

IF/ID :

```v
wire IF_ID_we = lw_stall ? 0 : 1;
wire IF_ID_rst = rst || branch_succ || (!lw_stall && jump_ID) || ID_EX_jump;
```

ID/EX :

```v
wire ID_EX_rst = rst || lw_stall || branch_succ || ID_EX_jump;
```

思考了一下，貌似原来的框架是对的，可以不用修改。

## 加入分支指令

### 标准分支指令：

| 指令 | opcode（6位二进制） | rs | rt | 功能描述 |
|------|-------------------|----|----|----------|
| **BEQ** | `000100` | 寄存器1 | 寄存器2 | if (rs == rt) 分支 |
| **BNE** | `000101` | 寄存器1 | 寄存器2 | if (rs != rt) 分支 |
| **BLEZ** | `000110` | 寄存器 | `00000` | if (rs <= 0) 分支 |
| **BGTZ** | `000111` | 寄存器 | `00000` | if (rs > 0) 分支 |

### REGIMM类型分支指令：
| 指令 | opcode（6位二进制） | rs | rt（5位二进制） | 功能描述 |
|------|-------------------|----|----------------|----------|
| **BGEZ** | `000001` | 寄存器 | `00001` | if (rs >= 0) 分支 |
| **BLTZ** | `000001` | 寄存器 | `00000` | if (rs < 0) 分支 |

只需要增加ALU的操作种类即可

我原来写的是
```v
assign branch_succ = zero && ID_EX_branch;
```

只需要让符合条件的时候为0就可以了

增加5条ALU操作

    1. A != B ? 0 : 1 //10000
    2. A <= 0 ? 0 : 1 //10001
    3. A > 0 ? 0 : 1 //10010
    4. A >= 0 ? 0 : 1 //10011
    5. A < 0 ? 0 : 1 //10100


# 5、乘除法

这里有一个比较大的问题是Operation接口接不上，mdu_operation_t类型定义在文件里面，又不给修改文件，我尝试了很久都没有成功，chatgpt也觉得这是不可以解决的，因此我就稍微修改了一下文件，将operation接口改成了logic类型，然后在函数内部进行类型转换。

```
MultiplicationDivisionUnit mul_di_alu(
    .reset(reset),
    .clock(clock),
    .busy(busy),
    .operand1(aluA),
    .operand2(aluB),
    .operation_l(ID_EX_mdu_op),
    .start(ID_EX_mdu_start),
    .dataRead(mdu_out)
);
```

首先肯定是要引入一个全局信号busy,表示乘除法器正忙，如果busy=1的话PC,IF/ID,ID/EX都保持不变，并且清空EX/MEM

然后就是使用寄存器的信号。

```v
wire mdu_start, mdu_read, mdu_write; 
logic[2:0] mdu_op;
```

# 6、syscall

需要使用随流水线传播的信号syscall

然后再MEM_WB阶段直接读取寄存器堆的值判断

```v
always @(posedge clock) begin
        if (MEM_WB_regWrite && MEM_WB_rd != 0) begin
            $display("@0x%h: $%d <= 0x%h", MEM_WB_pc, MEM_WB_rd, wbData);
        end
        if (MEM_WB_memWrite) begin
            $display("@0x%h: *0x%h <= 0x%h", MEM_WB_pc, MEM_WB_addr, MEM_WB_memWriteData);
        end
        if (MEM_WB_syscall) begin
            case (syscall_v0)
                32'd1 : $display("%d\n", syscall_a0);
                32'd10: $finish;
            endcase
        end
    end
```

# 7、 补上延迟槽

理论上到6已经是正确的了，但是完全跑不了助教给的测试，后面助教告诉我应该加上延迟槽，我才突然意识到延迟槽就是执行分支指令的时候顺便把下一条指令也执行了。

这样比我原来的方法要简单很多，把分支和跳转都放在EX阶段处理即可，这样就不需要在预测错误的时候重置PC，IF/ID，ID/EX了，也就是说只有乘除法和lw-stall的时候需要阻塞，分支和跳转完全不需要任何的阻塞，真是一个好方法。我只需要稍微修改一下信号和控制就可以了。

我需要做如下的修改：

让j和jal的jump_ID等到EX阶段再进行处理。

修改next_pc的变量

修改清空寄存器的逻辑：在EX阶段的分支跳转不清空IF_ID，ID_EX

```v
wire ID_EX_reset = reset || lw_stall;
```

修改pc： 我让next_pc指向pc或者跳转的地址，然后IF阶段用next_pc寻址，时钟沿让pc=next_pc+4，需要注意的是，jal，jalr等保存地址需要保存pc+8,因为pc+4已经使用过了。

# 8、Debug

虽然很轻松的过了给定的测试，但是随机测试遇到了几个问题。

比较大的一个是乘除法的时候必须要把所有的寄存器全部堵塞住，不能只堵塞前面几个，因为busy的时候下一条指令已经到达了 ID/EX 需要借助旁路，因此需要堵塞全部的寄存器，确保旁路是不变的。

还有一个就是unsigned，和0比较大小的时候必须要加入unsigned，否则肯定是>=0的。