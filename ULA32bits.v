module ULA32bits#(parameter WIDTH = 32)(a, b, ALUop, zero, result, overflow);
	input [WIDTH-1:0] a, b;
	input [2:0] ALUop;
	output [WIDTH-1:0] result;
	output overflow, zero;
	
	wire [WIDTH-1:0] ANDS, ORS, SOMASUBS, B_barrado, slt_out;
	wire carryfinal;
	
	// module AND32 (op1, op2, s);
	and32bits #(.WIDTH(WIDTH)) andfinal(a, b, ANDS);
	
	// module OR32 (op1, op2, s);
	or32bits #(.WIDTH(WIDTH)) orfinal(a, b, ORS);
	
	// module MUX21(I0, I1, S, s);
	mux232bits #(.WIDTH(WIDTH)) mux2132bfinal(b, ~b, ALUop[2], B_barrado);
	
	// module adder32b(op1, op2, op3, cout, overflow, sum);
	adder32bits #(.WIDTH(WIDTH)) somasubfinal(a, B_barrado, ALUop[2], carryfinal, overflow, SOMASUBS);

	assign slt_out = { {WIDTH-1{1'b0}}, overflow ^ SOMASUBS[WIDTH-1] };

	// module MUX81( I0,   I1,  I2,       I3,    I4,    I5,    I6,       I7,   S,     s);
	mux832bits #(.WIDTH(WIDTH)) mux81final(ANDS, ORS, SOMASUBS, {WIDTH{1'b0}}, {WIDTH{1'b0}}, {WIDTH{1'b0}}, SOMASUBS, slt_out, ALUop, result);
	
	assign zero = ~| result;	
endmodule