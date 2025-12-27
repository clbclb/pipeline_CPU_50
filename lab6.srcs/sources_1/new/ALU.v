module ALU(
    input wire [31:0] A,
    input wire [31:0] B,
    input wire [4:0] aluCtrl,
    output reg [31:0] result,
    output wire zero
);

    always @(*) begin
        case(aluCtrl)
            5'b00000: result = A + B;
            5'b00001: result = A - B;
            5'b00010: result = B << A[4:0];
            5'b00011: result = B >> A[4:0];
            5'b00100: result = $signed(B) >>> A[4:0];
            5'b00101: result = A & B;
            5'b00110: result = A | B;
            5'b00111: result = A ^ B;
            5'b01000: result = ~(A | B);
            5'b01001: result = $signed(A) < $signed(B) ? 32'd1 : 32'd0;
            5'b01010: result = A < B ? 32'd1 : 32'd0;
            5'b01011: result = B << 16;
            5'b10000: result = A != B ? 32'd0 : 32'd1;
            5'b10001: result = $signed(A) <= 0 ? 32'd0 : 32'd1;
            5'b10010: result = $signed(A) > 0 ? 32'd0 : 32'd1;
            5'b10011: result = $signed(A) >= 0 ? 32'd0 : 32'd1;
            5'b10100: result = $signed(A) < 0 ? 32'd0 : 32'd1;
            default: result = 0;
        endcase
    end
    
    assign zero = (result == 0);
endmodule
