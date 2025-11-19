module mux832bits#(parameter WIDTH = 32)(I0, I1, I2, I3, I4, I5, I6, I7, S, s);
	input [WIDTH-1:0] I0, I1, I2, I3, I4, I5, I6, I7;
	input [2:0] S;
	output [WIDTH-1:0] s;

	wire [WIDTH-1:0]tmp[5:0];
	
	genvar i;
	generate
		for (i = 0; i < WIDTH; i = i+1)
		begin : mux81
			// module MUX2(I0, I1, S, s);
			mux21bit MUX8001(I0[i], I1[i], S[0], tmp[0][i]);
			mux21bit MUX8002(I2[i], I3[i], S[0], tmp[1][i]);
			mux21bit MUX8003(I4[i], I5[i], S[0], tmp[2][i]);
			mux21bit MUX8004(I6[i], I7[i], S[0], tmp[3][i]);
			mux21bit MUX8011(tmp[0][i], tmp[1][i], S[1], tmp[4][i]);
			mux21bit MUX8012(tmp[2][i], tmp[3][i], S[1], tmp[5][i]);
			mux21bit MUX8101(tmp[4][i], tmp[5][i], S[2], s[i]);
		end
	endgenerate

endmodule
