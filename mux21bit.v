module mux21bit(I0, I1, S, s);
input I0, I1, S;
output s;

assign s = (I0 & ~S) | (I1 & S);

endmodule
