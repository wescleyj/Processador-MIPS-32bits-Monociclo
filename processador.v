/*
	Alunos: Rafael Eustáquio e Wescley Júnior
	Prática 6
	Módulo: processador
	Data: 22/10/2025
*/

module processador#(
    parameter INSTRUCTION_MEMORY_SIZE = 64,     // instruction memory size in bytes
    parameter DATA_MEMORY_SIZE = 64             // data memory size in bytes
)
(
    input clock,
    input reset,
    output [31:0] write_data_out,
    output [31:0] pc_out,
    output [31:0] read1_out,
    output [31:0] read2_out,
    output [31:0] imm_out,
    output alu_src,
    output [2:0] operation
);

localparam WIDTH = 32;

wire [WIDTH-1:0] PC;
wire [WIDTH-1:0] instruction;

// Partitionate instruction
wire [5:0] opcode = instruction[31:26];
wire [4:0] rs = instruction[25:21];
wire [4:0] rt = instruction[20:16];
wire [4:0] rd = instruction[15:11];
wire [5:0] funct = instruction[5:0];
wire [15:0] const_or_addr = instruction[15:0];
wire [25:0] jump_shift_addr = instruction[25:0];

// Sinais de controle
wire RegDst;
wire ALUSrc;
wire MemToReg;
wire RegWrite;
wire MemRead;
wire MemWrite;
wire Branch;
wire ALUOp1;
wire ALUOp0;
wire Jump;

wire [1:0] ALUOp = {ALUOp1, ALUOp0};

// Fios adicionais
wire [4:0] mux_write_reg_out;
wire [WIDTH-1:0] read_data1, read_data2;
wire [WIDTH-1:0] extensor_sinal_out;
wire [WIDTH-1:0] mux_alu_src_out;
wire [WIDTH-1:0] alu_result_out;
wire alu_zero_out, alu_overflow_out;
wire [WIDTH-1:0] data_mem_read_data, mux_write_data_out;
wire [WIDTH-1:0] PC_next, PC_plus4;
wire [WIDTH-1:0] adder_branch_out, adder_branch_op2;
wire adder_branch_cout, adder_branch_overflow;
wire [WIDTH-1:0] mux_jump_vs_pc_out, mux_nextpc;

// Constrói endereço final do jump 
wire [WIDTH-1:0] jump_addr = {PC_plus4[31:28], jump_shift_addr[25:0], 2'b0 };
assign adder_branch_op2 = {extensor_sinal_out[29:0] , 2'b0};

/*
    Unidade de controle principal
*/
controle controle_inst(
    .op(opcode),
    .RegDst(RegDst),
    .ALUSrc(ALUSrc),
    .MemToReg(MemToReg),
    .RegWrite(RegWrite),
    .MemRead(MemRead),
    .MemWrite(MemWrite),
    .Branch(Branch),
    .ALUOp1(ALUOp1),
    .ALUOp0(ALUOp0),
    .Jump(Jump)
);

/* 
    Unidade de controle ULA
*/

ALUControl ULA_control_inst(
    .funct(funct),
    .ALUOp(ALUOp),
    .operation(operation)
);

/*  
    Contador do PC
*/
contadorPC#(WIDTH) contadorPC_inst(
    .clock(clock),
    .reset(reset),
    .PC_next(PC_next),
    .PC(PC),
    .PC_plus4(PC_plus4)
);

/* 
    Memória de instruções
 */
instruction_memory#(
    .MEMORY_SIZE(INSTRUCTION_MEMORY_SIZE)
    ) instruction_memory_inst(
    .read_address(PC[5:0]),
	.clock(clock),
	.instruction(instruction)
);

/* 
    MUX para selecionar o write register
 */
mux232bits#(
    .WIDTH(5)
) mux_write_reg_inst(
    .op1(rt), 
    .op2(rd), 
    .S(RegDst), 
    .s(mux_write_reg_out)
);


/* 
    Banco de registradores
 */
bancoRegistradores#(
    .WIDTH(WIDTH)
) bancoRegistradores_inst(
    .Read1(rs),
    .Read2(rt),
    .WriteReg(mux_write_reg_out),
    .WriteData(mux_write_data_out),
    .RegWrite(RegWrite),
    .clock(clock),
    .reset(reset),
    .Data1(read_data1),
    .Data2(read_data2)
);


/* 
    Extensor de sinal
 */
Extensor16_32 extensor16_32_inst(
    .A(const_or_addr),
    .s(extensor_sinal_out)
);


/* 
    MUX para selecionar o segundo operando da ALU
 */ 
mux232bits#(
    .WIDTH(WIDTH)
) mux_alu_src_inst(
    .op1(read_data2), 
    .op2(extensor_sinal_out), 
    .S(ALUSrc), 
    .s(mux_alu_src_out)
);


/* 
    ULAla
 */
ULA32bits#(
    .WIDTH(WIDTH)
) ULA32bits_inst(
    .a(read_data1),
    .b(mux_alu_src_out),
    .ALUop(operation),
    .zero(alu_zero_out),
    .result(alu_result_out),
    .overflow(alu_overflow_out)
);

/*
    Lógica de desvio (Branch)
*/

// BEQ

assign pc_branch = alu_zero_out & Branch;

// MUX para proximo PC (pc_branch é o seletor)

mux232bits#(
    .WIDTH(WIDTH)
) mux_branch_inst(
    .op1(PC_plus4),
    .op2(adder_branch_out),
    .S(pc_branch),
    .s(mux_jump_vs_pc_out)
);

/* 
    Memoria de dados
*/

data_memory #(
    .MEMORY_SIZE(DATA_MEMORY_SIZE),
    .ADDRESS_SIZE(6)
) data_memory_inst(
    .address(alu_result_out[5:0]),
    .memWrite(MemWrite),
    .memRead(MemRead),
    .clock(clock),
    .reset(reset),
    .writeData(read_data2),
    .readData(data_mem_read_data)
);


/* 
    MUX para selecionar o writeData do banco de registradores
 */ 
mux232bits#(
    .WIDTH(WIDTH)
) mux_write_data(
    .op1(alu_result_out), 
    .op2(data_mem_read_data), 
    .S(MemToReg), 
    .s(mux_write_data_out)
);

adder32bits #(.WIDTH(WIDTH)) adder_branch_inst(
    .op1(PC_plus4),
    .op2(adder_branch_op2),
    .op3(1'b0),
    .cout(adder_branch_cout),
    .overflow(adder_branch_overflow),
    .sum(adder_branch_out)
);

/*
    MUX para selecionar o próximo valor do PC
*/
mux232bits#(
    .WIDTH(WIDTH)
) mux_jump_inst(
    .op1(mux_jump_vs_pc_out),
    .op2(jump_addr),
    .S(Jump),
    .s(PC_next)
);

// export alu result to top module
assign write_data_out = mux_write_data_out;

// export internal signals for display
assign pc_out = PC >> 2;
assign read1_out = read_data1;
assign read2_out = read_data2;
assign imm_out = extensor_sinal_out;
assign alu_src = ALUSrc;

endmodule
