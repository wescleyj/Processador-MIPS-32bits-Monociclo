/*
	Alunos: Rafael Eustáquio e Wescley Júnior
	Prática 9
	Módulo: ALUControl
	Data: 19/11/2025
*/

module ALUControl (
    input [5:0] funct,
    input [1:0] ALUOp,
    output reg [2:0] operation
);

    // Mapeamento de ALUOp
    localparam ALUOP_LW_SW = 2'b00;
    localparam ALUOP_BEQ   = 2'b01;
    localparam ALUOP_RTYPE = 2'b10;

    // Mapeamento do campo funct para instruções R-type
    localparam FUNCT_ADD = 6'b100000;
    localparam FUNCT_SUB = 6'b100010;
    localparam FUNCT_AND = 6'b100100;
    localparam FUNCT_OR  = 6'b100101;
    localparam FUNCT_SLT = 6'b101010;

    // Mapeamento das operações da ULA
    localparam ULA_AND = 3'b000;
    localparam ULA_OR  = 3'b001;
    localparam ULA_ADD = 3'b010;
    localparam ULA_SUB = 3'b110;
    localparam ULA_SLT = 3'b111;

    always @(*) begin
        case (ALUOp)
            ALUOP_LW_SW: begin // lw/sw/addi
                operation = ULA_ADD;
            end
            ALUOP_BEQ: begin // beq
                operation = ULA_SUB;
            end
            ALUOP_RTYPE: begin // Instruções R-type
                case (funct)
                    FUNCT_ADD: operation = ULA_ADD;
                    FUNCT_SUB: operation = ULA_SUB;
                    FUNCT_AND: operation = ULA_AND;
                    FUNCT_OR:  operation = ULA_OR;
                    FUNCT_SLT: operation = ULA_SLT;
                    default:   operation = 3'bxxx; // Operação indefinida
                endcase
            end
            default: begin
                operation = 3'bxxx; // ALUOp indefinido
            end
        endcase
    end

endmodule
