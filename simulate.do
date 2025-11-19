# ==============================================================================
# Script de Simulação para a Prática 8
# Alunos: Rafael Eustáquio e Wescley Júnior
#
# Descrição:
# Este script compila todos os módulos da Prática 8, inicia uma simulação
# com a bancada de testes 'TopProjeto_tb', e prepara a janela de ondas
# com os sinais mais importantes para a depuração.
#
# Como usar:
# 1. Abra o ModelSim.
# 2. No console do ModelSim, navegue para o diretório da prática 8.
#    Exemplo: cd C:/.../praticas-laoc1-mips/pratica8_WescleyJ_RafaelEustaquio
# 3. Execute o script digitando no console:
#    do simulate.do
# ==============================================================================

puts "====================================================================="
puts "===> INICIANDO SCRIPT DE SIMULAÇÃO PARA A PRÁTICA 8"
puts "====================================================================="

# Define o nome da biblioteca de trabalho
set WORK_LIB "work_pratica8"

# 1. Limpa a biblioteca de trabalho anterior
if {[file exists $WORK_LIB]} {
    puts "--> Limpando a biblioteca de trabalho antiga '$WORK_LIB'..."
    vdel -lib $WORK_LIB -all
}

# 2. Cria a nova biblioteca de trabalho
puts "--> Criando a nova biblioteca de trabalho '$WORK_LIB'..."
vlib $WORK_LIB

# 3. Compila todos os arquivos Verilog (*.v) para a biblioteca
puts "--> Compilando todos os arquivos de design (*.v)..."
vlog -work $WORK_LIB *.v

# 4. Inicia a simulação, carregando o testbench principal
puts "--> Carregando o design para simulação (TopProjeto_tb)..."
vsim -lib $WORK_LIB -voptargs=+acc $WORK_LIB.TopProjeto_tb

# 5. Configura a janela de ondas com sinais importantes
puts "--> Configurando a janela de ondas (wave)..."

# Sinais Globais
add wave -divider "Controles Globais"
add wave -radix binary sim:/TopProjeto_tb/dut/clock
add wave -radix binary sim:/TopProjeto_tb/dut/reset_global

# Caminho de Instrução
add wave -divider "Caminho de Instrução"
add wave -radix hexadecimal sim:/TopProjeto_tb/dut/PROCESSADOR/pc_out
add wave -radix hexadecimal sim:/TopProjeto_tb/dut/PROCESSADOR/instruction_memory_inst/instruction

# Banco de Registradores
add wave -divider "Banco de Registradores"
add wave -radix binary sim:/TopProjeto_tb/dut/PROCESSADOR/bancoRegistradores_inst/RegWrite
add wave -radix decimal sim:/TopProjeto_tb/dut/PROCESSADOR/bancoRegistradores_inst/WriteReg
add wave -radix hexadecimal sim:/TopProjeto_tb/dut/PROCESSADOR/bancoRegistradores_inst/WriteData
add wave -radix hexadecimal {sim:/TopProjeto_tb/dut/PROCESSADOR/bancoRegistradores_inst/registers[8]}
add wave -radix hexadecimal {sim:/TopProjeto_tb/dut/PROCESSADOR/bancoRegistradores_inst/registers[9]}
add wave -radix hexadecimal {sim:/TopProjeto_tb/dut/PROCESSADOR/bancoRegistradores_inst/registers[16]}

# ULA (ALU)
add wave -divider "ULA"
add wave -radix hexadecimal sim:/TopProjeto_tb/dut/PROCESSADOR/ULA32bits_inst/a
add wave -radix hexadecimal sim:/TopProjeto_tb/dut/PROCESSADOR/ULA32bits_inst/b
add wave -radix binary sim:/TopProjeto_tb/dut/PROCESSADOR/ULA32bits_inst/ALUop
add wave -radix hexadecimal sim:/TopProjeto_tb/dut/PROCESSADOR/ULA32bits_inst/result

# Memória de Dados
add wave -divider "Memória de Dados"
add wave -radix binary sim:/TopProjeto_tb/dut/PROCESSADOR/data_memory_inst/memRead
add wave -radix binary sim:/TopProjeto_tb/dut/PROCESSADOR/data_memory_inst/memWrite
add wave -radix hexadecimal sim:/TopProjeto_tb/dut/PROCESSADOR/data_memory_inst/address
add wave -radix hexadecimal sim:/TopProjeto_tb/dut/PROCESSADOR/data_memory_inst/writeData
add wave -radix hexadecimal sim:/TopProjeto_tb/dut/PROCESSADOR/data_memory_inst/readData

# Posições da memória de dados (bytes 0-7)
add wave -radix hexadecimal {sim:/TopProjeto_tb/dut/PROCESSADOR/data_memory_inst/memory[0]}
add wave -radix hexadecimal {sim:/TopProjeto_tb/dut/PROCESSADOR/data_memory_inst/memory[1]}
add wave -radix hexadecimal {sim:/TopProjeto_tb/dut/PROCESSADOR/data_memory_inst/memory[2]}
add wave -radix hexadecimal {sim:/TopProjeto_tb/dut/PROCESSADOR/data_memory_inst/memory[3]}
add wave -radix hexadecimal {sim:/TopProjeto_tb/dut/PROCESSADOR/data_memory_inst/memory[4]}
add wave -radix hexadecimal {sim:/TopProjeto_tb/dut/PROCESSADOR/data_memory_inst/memory[5]}
add wave -radix hexadecimal {sim:/TopProjeto_tb/dut/PROCESSADOR/data_memory_inst/memory[6]}
add wave -radix hexadecimal {sim:/TopProjeto_tb/dut/PROCESSADOR/data_memory_inst/memory[7]}

# 6. Executa a simulação
puts "--> Executando a simulação. Use os botões da GUI para avançar ou digite 'run <tempo>'."
run -all

# 7. Mensagem final
puts "====================================================================="
puts "===> SIMULAÇÃO CONCLUÍDA. Verifique o console e a janela Wave."
puts "====================================================================="