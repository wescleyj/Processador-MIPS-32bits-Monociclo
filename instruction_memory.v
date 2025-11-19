/*
	Aluno: Rafael Eustáquio e Wescley Júnior
	Prática 4/6
	Módulo: instruction_memory
	Data: 14/10/2025 (atualizado)
*/

/*
	Implementação da memória de instruções como memória byte-endereçada.
	- Endereça por bytes (8 bits)
	- Lê 4 bytes "em paralelo" e monta uma word de 32 bits (big-endian)
	- Assume que os endereços recebidos estão alinhados em palavra (múltiplos de 4)
*/
module instruction_memory#(
	parameter MEMORY_SIZE = 64,                // Tamanho total em bytes
	parameter ADDRESS_SIZE = 6,                // Numero de bits do endereço -> log2(MEMORY_SIZE)
	parameter WORD_SIZE = 32                   // Tamanho de cada palavra em bits
)(
	input [ADDRESS_SIZE-1:0] read_address,     // endereço em bytes
	input clock,
	output [WORD_SIZE-1:0] instruction
);
	localparam BYTES_PER_WORD = WORD_SIZE / 8;

	// Memória byte-endereçada (cada posição guarda 8 bits)
	reg [7:0] memory [0:MEMORY_SIZE-1];
	
	// Instruções de teste como constantes (fora do bloco initial)
	localparam [31:0] INST0 = 32'b00010001000010010000000000000001; // beq $8, $9, 1 (Endereço 0)
	localparam [31:0] INST1 = 32'b00100001000010000000000000000010; // addi $8, $8, 2 (Endereço 4)
	localparam [31:0] INST2 = 32'b10101101100010000000000000000000; // sw $8, 0($12) (Endereço 8)
	localparam [31:0] INST3 = 32'b10001101100100000000000000000000; // lw $16, 0($12) (Endereço 12)
	localparam [31:0] INST4 = 32'b00000010000010100100000000100010; // sub $8, $16, $10 (Endereço 16)
	localparam [31:0] INST5 = 32'b00001000000000000000000000000000; // j 0 (Endereço 20)

	// Base do endereço da palavra (assume-se alinhado)
	wire [ADDRESS_SIZE-1:0] base = read_address;

	// Leitura assíncrona: junta 4 bytes em ordem big-endian
		assign instruction = { memory[base + 0], memory[base + 1], memory[base + 2], memory[base + 3] };

	// Inicialização da memória de instruções com instruções de teste
	initial begin: INICIALIZACAO
		integer i;
		for(i = 0; i < MEMORY_SIZE; i = i+1) begin
			memory[i] = 8'b0;
		end

		// Instruções de teste pré-carregadas (big-endian por byte)

		memory[0] = INST0[31:24];
		memory[1] = INST0[23:16];
		memory[2] = INST0[15:8];
		memory[3] = INST0[7:0];

		memory[4] = INST1[31:24];
		memory[5] = INST1[23:16];
		memory[6] = INST1[15:8];
		memory[7] = INST1[7:0];

		memory[8] = INST2[31:24];
		memory[9] = INST2[23:16];
		memory[10] = INST2[15:8];
		memory[11] = INST2[7:0];

		memory[12] = INST3[31:24];
		memory[13] = INST3[23:16];
		memory[14] = INST3[15:8];
		memory[15] = INST3[7:0];

		memory[16] = INST4[31:24];
		memory[17] = INST4[23:16];
		memory[18] = INST4[15:8];
		memory[19] = INST4[7:0];

		memory[20] = INST5[31:24];
		memory[21] = INST5[23:16];
		memory[22] = INST5[15:8];
		memory[23] = INST5[7:0];
	end

endmodule
