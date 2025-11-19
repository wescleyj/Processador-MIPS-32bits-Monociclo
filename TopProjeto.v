/*
    Alunos: Rafael Eustáquio e Wescley Júnior
    Prática 6
    Módulo: TopProjeto
    Data: 22/10/2025

    Guia de pinagem / Controles:
    - CLOCK_50: clock principal da placa (~50 MHz)
    - SW[0]    : Hold do clock dividido (segura o clock lento em 0 enquanto pressionado)
    - SW[17]   : Reset global do sistema (reseta PC, registradores e memória de dados)

    Displays de 7 segmentos :
    - HEX7: PC[3:0] (nibble menos significativo do PC)
    - HEX6: ALUOp como letra (A/E/O/b/S/-)

    - HEX5: primeiro operando: Read1[3:0]
    - HEX4: segundo operando: Read2[3:0] ou Imm[3:0] se ALUSrc=1

    - HEX3..HEX0: valor do writeData (valor que será guardado em ) em hexadecimal (result[15:0])

    LEDs vermelhos (LEDR[17:0]):
    - LEDR[0]: clock dividido (pisca indicando 0/1)
    - LEDR[17:1]: desligados (0)
*/

module TopProjeto(
    input CLOCK_50,
    input [17:0] SW,
    output [0:6] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7,
    output [17:0] LEDR
);
    /*
        Sinais internos
    */
    wire clock;
    wire reset_clk;     // SW0: segura o clock dividido (mantém clock=0 enquanto pressionado)
    wire reset_global;  // SW17: reset do sistema (PC, regs, data memory)
    wire [31:0] write_data;
    wire [31:0] pc_value;
    wire [31:0] read1_value;
    wire [31:0] read2_value;
    wire [31:0] imm_value;
    wire [2:0] alu_op;
    wire ALUSrc;

    assign reset_clk    = SW[0];
    assign reset_global = SW[17];

    /*
        Instâncias dos módulos
    */
    divisorFrequencia #(.MAX_COUNT(25_000_000)) FREQUENCIA(CLOCK_50, reset_clk, clock);
	processador PROCESSADOR(
		.clock(clock),
        .reset(reset_global),
        .write_data_out(write_data),
        .pc_out(pc_value),
        .read1_out(read1_value),
        .read2_out(read2_value),
        .imm_out(imm_value),
        .alu_src(ALUSrc),
        .operation(alu_op)
	);

    /*
        Displays
    */

    // HEX7: valor atual do PC (apenas 4 LSB)
    hex_display HEX7_DISPLAY(pc_value[3:0], HEX7);

    // HEX6: ALUOp como letra (A/E/O/b/S/-)
    aluop_7seg HEX6_DISPLAY(.aluop(alu_op), .seg(HEX6));

    // HEX5: primeiro operando lido (Read1)
    hex_display HEX5_DISPLAY(read1_value[3:0], HEX5);

    // HEX4: segundo operando lido (Read2) ou constante (Imm) se ALUSrc=1
    wire [3:0] op2_nibble;
    assign op2_nibble = ALUSrc ? imm_value[3:0] : read2_value[3:0];
    hex_display HEX4_DISPLAY(op2_nibble, HEX4);

    // Resultado da ALU (16 LSB) nos displays HEX3..HEX0
    hex_display HEX0_DISPLAY(write_data[3:0], HEX0);
    hex_display HEX1_DISPLAY(write_data[7:4], HEX1);
    hex_display HEX2_DISPLAY(write_data[11:8], HEX2);
    hex_display HEX3_DISPLAY(write_data[15:12], HEX3);

    // LEDs: LEDR[0] indica clock lento; demais desligados
    assign LEDR[0] = clock;
    assign LEDR[17:1] = {17{1'b0}};
	
endmodule

