/*
    Alunos: Rafael Eustáquio e Wescley Júnior
    Prática 8
    Módulo: divisorFrequencia
    Data: 18/11/2025
*/

/*
    Divisor de Frequência
    Divide o clock de entrada por MAX_COUNT
    
    IMPORTANTE PARA SIMULAÇÃO:
    - Para síntese na placa: MAX_COUNT = 25_000_000 (1 Hz)
    - Para simulação: MAX_COUNT = 4 (clock rápido para testbench)
*/
module divisorFrequencia #(
    // ALTERE ESTE VALOR CONFORME O USO:
    // Simulação: 4
    // Placa FPGA: 25_000_000
    parameter MAX_COUNT = 25_000_000  // <<<< ALTERADO PARA SIMULAÇÃO
)(
    input clock_in,
    input reset,
    output reg clock_out
);

reg [31:0] counter;

always @(posedge clock_in or posedge reset) begin
    if (reset) begin
        counter <= 32'd0;
        clock_out <= 1'b0;
    end else begin
        if (counter >= MAX_COUNT - 1) begin
            counter <= 32'd0;
            clock_out <= ~clock_out;
        end else begin
            counter <= counter + 1;
        end
    end
end

endmodule