/*
	Alunos: Rafael Eustáquio e Wescley Júnior
	Prática 5
	Módulo: bancoRegistradores
	Data: 20/10/2025
*/

/*
	Implementação do Banco de Registradores
	Permite parametrizar o número de registradores eo tamanho de cada registrador	
*/
module bancoRegistradores#(
	parameter WIDTH = 32,			// WIDTH de cada registrador em bits
	parameter REG_NUM = 32,			// número de registradores
	parameter ADDRESS_SIZE = 5		// tamanho do endereço dos registradores em bits = log2(REG_NUM)
)(
	input [ADDRESS_SIZE-1:0] Read1, Read2, WriteReg,
	input [WIDTH-1:0] WriteData,
	input RegWrite, clock, reset,
	output [WIDTH-1:0] Data1, Data2
);

reg [WIDTH-1:0] registers [0:REG_NUM-1];	// vetor de registradores

// leitura dos registradores; ocorre de forma assíncrona
assign Data1 = registers[Read1];
assign Data2 = registers[Read2];

// escrita do re@gistrador; com reset assíncrono
always @(posedge clock or posedge reset) begin: WRITE_BLOCK
	integer j;
	if (reset) begin
		// Zera todos e reconfigura valores de teste como no initial
		for (j = 0; j < REG_NUM; j = j + 1) begin
			registers[j] <= {WIDTH{1'b0}};
		end
		// Inicializa registradores para teste
		registers[8] <= 32'd5; // R[8] = 5
		registers[9] <= 32'd5; // R[9] = 5
		registers[10] <= 32'd1; // R[10] = 1
		registers[12] <= 32'd4; // R[12] = 4
		
	end else if(RegWrite) begin
		registers[WriteReg] <= WriteData;
	end
end

endmodule