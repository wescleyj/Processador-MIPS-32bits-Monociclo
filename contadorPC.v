/*
	Alunos: Rafael Eustáquio e Wescley Júnior
	Prática 6
	Módulo: processafor
	Data: 22/10/2025
*/

module contadorPC#(
    parameter WIDTH = 32
)(
    input clock,
    input reset,
    input [WIDTH - 1:0] PC_next,
    output reg [WIDTH - 1:0] PC,
    output [WIDTH-1:0] PC_plus4
);

    wire [WIDTH - 1:0] soma4_adder_sum;
    wire soma4_adder_cout, soma4_adder_overflow;

    // value 4 as a WIDTH-bit vector
    wire [WIDTH-1:0] four = {{(WIDTH-3){1'b0}}, 3'd4};

    adder32bits #(.WIDTH(WIDTH)) SOMA4(
        .op1(PC),
        .op2(four),
        .op3(1'b0),
        .cout(soma4_adder_cout),
        .overflow(soma4_adder_overflow),
        .sum(soma4_adder_sum)
    );

    assign PC_plus4 = soma4_adder_sum;

    initial begin
        PC = {WIDTH{1'b0}};
    end

    always@(posedge clock or posedge reset) begin
        if (reset) begin
            PC <= {WIDTH{1'b0}};
        end else begin
            PC <= PC_next;        
        end
    end

endmodule
