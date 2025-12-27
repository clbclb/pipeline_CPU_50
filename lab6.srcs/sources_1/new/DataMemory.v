module DataMemory(
    input  wire        clock,
    input  wire        we,
    input  wire [31:0] addr,
    input  wire [31:0] wdata,
    input  wire [2:0]  memType,
    output reg [31:0]  rdata,
    output reg [31:0]  memWriteData
);
    reg [31:0] mem [0:1023];
    
    integer i;
    initial begin
        for (i = 0; i < 1024; i = i + 1) mem[i] = 0;
    end
    
    wire [31:0] data = mem[addr[11:2]];
    
    always @(*) begin
        rdata = 0;
        memWriteData = mem[addr[11:2]];
        case (memType)
            3'b000: begin
                case (addr[1:0])
                    2'b00: rdata = {{24{data[7]}}, data[7:0]};
                    2'b01: rdata = {{24{data[15]}}, data[15:8]};
                    2'b10: rdata = {{24{data[23]}}, data[23:16]};
                    2'b11: rdata = {{24{data[31]}}, data[31:24]};
                endcase
            end
            3'b001: begin
                case (addr[1:0])
                    2'b00: rdata = {{24{1'b0}}, data[7:0]};
                    2'b01: rdata = {{24{1'b0}}, data[15:8]};
                    2'b10: rdata = {{24{1'b0}}, data[23:16]};
                    2'b11: rdata = {{24{1'b0}}, data[31:24]};
                endcase
            end
            3'b010: begin
                case (addr[1])
                    1'b0: rdata = {{16{data[15]}}, data[15:0]};
                    1'b1: rdata = {{16{data[31]}}, data[31:16]};
                endcase
            end
            3'b011: begin
                case (addr[1])
                    1'b0: rdata = {{16{1'b0}}, data[15:0]};
                    1'b1: rdata = {{16{1'b0}}, data[31:16]};
                endcase
            end
            3'b100: begin
                rdata = data;
            end
            3'b101: begin
                case (addr[1:0])
                    2'b00: memWriteData[7:0] = wdata[7:0];
                    2'b01: memWriteData[15:8] = wdata[7:0];
                    2'b10: memWriteData[23:16] = wdata[7:0];
                    2'b11: memWriteData[31:24] = wdata[7:0]; 
                endcase
            end
            3'b110: begin
                case (addr[1])
                     1'b0: memWriteData[15:0] = wdata[15:0];
                     1'b1: memWriteData[31:16] = wdata[15:0];  
                endcase
            end
            3'b111: begin
                memWriteData = wdata;
            end
        endcase
    end
    
    always @(posedge clock) begin
        if(we) begin
            case (memType)
                3'b101: begin
                    case (addr[1:0])
                        2'b00: mem[addr[11:2]][7:0] <= wdata[7:0];
                        2'b01: mem[addr[11:2]][15:8] <= wdata[7:0];
                        2'b10: mem[addr[11:2]][23:16] <= wdata[7:0];
                        2'b11: mem[addr[11:2]][31:24] <= wdata[7:0]; 
                    endcase
                end
                3'b110: begin
                    case (addr[1])
                         1'b0: mem[addr[11:2]][15:0] <= wdata[15:0];
                         1'b1: mem[addr[11:2]][31:16] <= wdata[15:0];  
                    endcase
                end
                3'b111: begin
                    mem[addr[11:2]] <= wdata;
                end
            endcase
        end
    end
endmodule
