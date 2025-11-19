module mux232bits#(parameter WIDTH = 32)(op1, op2, S, s);
	input [WIDTH-1:0]op1, op2;
	input S;
	output [WIDTH-1:0]s;
	
	genvar i;
	generate
		for (i = 0; i < WIDTH; i = i+1)
		begin : mux2132b
			// module MUX21(I0, I1, S, s);
				mux21bit mux21loop(op1[i], op2[i], S, s[i]);
		end
	endgenerate

endmodule
