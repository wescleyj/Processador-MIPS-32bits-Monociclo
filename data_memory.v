/*
	Aluno: Rafael Eustáquio e Wescley Júnior
	Prática 4
	Módulo: data_memory
	Data: 14/10/2025
*/

/*
	Implementação da memória de dados
	. Endereça a memória por bytes
	. Assume que as words terão tamanhos que são potências de dois
	. Assume que todos os endereços recebidos estão alinhados
*/
module data_memory#(
	parameter MEMORY_SIZE = 64,				// Tamanho total em bytes
	parameter ADDRESS_SIZE = 6				// Numero de bits do endereço -> log2(MEMORY_SIZE)
)(
	input [ADDRESS_SIZE-1:0] address,
	input memWrite, memRead, clock, reset,
	input [31:0] writeData,
	output [31:0] readData
);
	// aqui está a memória, um array de registradores, cada um guardando um byte
	reg [7:0] memory [0:MEMORY_SIZE-1];

	// constroi o endereço de cada byte da palavra
	wire [ADDRESS_SIZE-1:0] first_byte_addr = address;
	wire [ADDRESS_SIZE-1:0] second_byte_addr = address+1;
	wire [ADDRESS_SIZE-1:0] third_byte_addr = address+2;
	wire [ADDRESS_SIZE-1:0] fourth_byte_addr = address+3;

	// Assign único para readData
	assign readData = {memory[first_byte_addr], memory[second_byte_addr], memory[third_byte_addr], memory[fourth_byte_addr]};

	always@(posedge clock or posedge reset) begin: DataMemory
		integer k;
		if (reset) begin
			// coloca todos os bytes em zero
			for (k = 0; k < MEMORY_SIZE; k = k + 1) begin
				memory[k] <= 8'b0;
			end
		end
		else if(memWrite) begin
			memory[first_byte_addr] <= writeData[31:24];
			memory[second_byte_addr] <= writeData[23:16];
			memory[third_byte_addr] <= writeData[15:8];
			memory[fourth_byte_addr] <= writeData[7:0];
		end
	end
endmodule
