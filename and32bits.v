module and32bits#(parameter WIDTH = 32)(op1, op2, s);
	input [WIDTH-1:0]op1, op2;
	output [WIDTH-1:0]s;
		
	genvar i;
	generate
		for (i = 0; i < WIDTH; i = i+1)
		begin : and32
			// module AND(A, B, s);
				and1bit andloop(op1[i], op2[i], s[i]);
		end
	endgenerate

endmodule
