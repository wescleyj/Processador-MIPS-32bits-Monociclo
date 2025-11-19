/*
 * Módulo: aluop_7seg
 * Descrição: Converte ALUOp[2:0] para padrão de 7 segmentos (ativo em 0)
 * Mapeamento sugerido:
 *   000 (AND) -> "E"
 *   001 (OR)  -> "O" (usa padrão do dígito 0)
 *   010 (ADD) -> "A"
 *   110 (SUB) -> "b"
 *   111 (SLT) -> "S" (aproximação do dígito 5)
 *   default   -> '-' (apenas segmento central)
 */
module aluop_7seg(
    input  [2:0] aluop,
    output reg [0:6] seg
);
    always @(*) begin
        case (aluop)
            3'b000: seg = 7'b0110000; // E
            3'b001: seg = 7'b0000001; // O (0)
            3'b010: seg = 7'b0001000; // A
            3'b110: seg = 7'b1100000; // b
            3'b111: seg = 7'b0100100; // S (5)
            default: seg = 7'b1111110; // '-'
        endcase
    end
endmodule
