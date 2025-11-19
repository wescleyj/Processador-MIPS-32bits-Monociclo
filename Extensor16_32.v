module Extensor16_32(A, s);
	input [15:0]A;
	output [31:0]s;

	assign s = {{16{A[15]}}, A};

endmodule
