module adder32bits#(parameter WIDTH = 32)(op1, op2, op3, cout, overflow, sum);
	input [WIDTH-1:0]op1, op2;
	input op3;
	output [WIDTH - 1:0]sum;
	output cout, overflow;

	wire [WIDTH:0] carry;
	
	assign carry[0] = op3;
	assign cout = carry[WIDTH];
	assign overflow = carry[WIDTH] ^ carry[WIDTH-1];
	
	genvar i;
	generate
		for (i = 0; i < WIDTH; i = i+1)
		begin : soma
			// module fulladder1b (A, B, TE, s, ts);
				fulladder1bit somaloop(op1[i], op2[i], carry[i], sum[i], carry[i+1]);
		end
	endgenerate

endmodule
