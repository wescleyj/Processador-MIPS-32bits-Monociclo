module fulladder1bit(A, B, TE, s, ts);
 
input  A, B, TE;
output s, ts;

assign s = (A ^ B) ^ TE;
assign ts = (A & B) | (A & TE) | (B & TE);

endmodule
