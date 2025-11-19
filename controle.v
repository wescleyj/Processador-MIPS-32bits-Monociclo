/*
Alunos: Rafael Eustáquio e Wescley Júnior
Prática 7
Módulo: controle
Data: 05/11/2025
*/

module controle(
input [5:0] op,
output RegDst,
output ALUSrc,
output MemToReg,
output RegWrite,
output MemRead,
output MemWrite,
output Branch,
output ALUOp1,
output ALUOp0,
output Jump
);

wire is_r_format = (~op[5]) & (~op[4]) & (~op[3]) & (~op[2]) & (~op[1]) & (~op[0]);
wire is_lw = (op[5]) & (~op[4]) & (~op[3]) & (~op[2]) & (op[1]) & (op[0]);
wire is_sw = (op[5]) & (~op[4]) & (op[3]) & (~op[2]) & (op[1]) & (op[0]);
wire is_beq = (~op[5]) & (~op[4]) & (~op[3]) & (op[2]) & (~op[1]) & (~op[0]);
wire is_addi = (~op[5]) & (~op[4]) & (op[3]) & (~op[2]) & (~op[1]) & (~op[0]);
wire is_jump = (~op[5]) & (~op[4]) & (~op[3]) & (~op[2]) & (op[1]) & (~op[0]);

assign Jump = is_jump;
assign RegDst = is_r_format;
assign ALUSrc = is_lw | is_sw | is_addi;
assign MemToReg = is_lw;
assign RegWrite = is_r_format | is_lw | is_addi;
assign MemRead = is_lw;
assign MemWrite = is_sw;
assign Branch = is_beq;
assign ALUOp1 = is_r_format;
assign ALUOp0 = is_beq;
endmodule