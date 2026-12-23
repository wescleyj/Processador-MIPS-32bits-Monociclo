# Processador MIPS Monociclo em Verilog

Este repositório contém a implementação completa de um processador MIPS de ciclo único (Single-Cycle), desenvolvido em Verilog HDL. O projeto foi consolidado a partir de atividades práticas da disciplina de Laboratório de Arquitetura e Organização de Computadores I (CEFET-MG).

O processador implementa uma arquitetura Harvard (memórias de instrução e dados separadas) e suporta um subconjunto fundamental do conjunto de instruções MIPS32.

## Características da Arquitetura

* **Tipo:** Processador Monociclo (Single-Cycle).
* **Largura de Dados:** 32 bits.
* **Memória:** Arquitetura Harvard (Instruction Memory e Data Memory separadas).
* **Banco de Registradores:** 32 registradores de 32 bits (R0 a R31).
* **ULA:** Suporte a operações aritméticas (soma, subtração), lógicas (AND, OR) e comparação (SLT).
* **Controle:** Unidade de Controle Principal e Controle da ULA decodificando Opcode e Funct.

## Conjunto de Instruções Suportado (ISA)

O processador suporta as seguintes instruções:

| Tipo | Instrução | Opcode (Hex) | Funct (Hex) | Descrição |
| :--- | :--- | :--- | :--- | :--- |
| **R-Type** | `add` | 00 | 20 | Soma registradores |
| | `sub` | 00 | 22 | Subtrai registradores |
| | `and` | 00 | 24 | E lógico bit a bit |
| | `or` | 00 | 25 | OU lógico bit a bit |
| | `slt` | 00 | 2A | Set on Less Than |
| **I-Type** | `lw` | 23 | - | Load Word (Memória -> Reg) |
| | `sw` | 2B | - | Store Word (Reg -> Memória) |
| | `beq` | 04 | - | Branch on Equal |
| | `addi` | 08 | - | Add Immediate |
| **J-Type** | `j` | 02 | - | Jump incondicional |

## Estrutura dos Arquivos

Os principais módulos Verilog do projeto são:

* **`TopProjeto.v`**: Módulo de topo para síntese em FPGA. Mapeia as I/Os do processador para os periféricos da placa (Displays de 7 segmentos, LEDs, Switches).
* **`processador.v`**: Datapath principal. Instancia e conecta a Unidade de Controle, ULA, Memórias e Banco de Registradores.
* **`controle.v`**: Unidade de Controle Principal. Gera sinais como `RegDst`, `ALUSrc`, `MemtoReg`, `RegWrite`, etc.
* **`ALUControl.v`**: Decodifica o campo `funct` e gera o sinal de operação para a ULA.
* **`ULA32bits.v`**: Unidade Lógica e Aritmética parametrizável.
* **`bancoRegistradores.v`**: Banco de 32 registradores com leitura assíncrona e escrita síncrona.
* **`instruction_memory.v`**: Memória de instruções (ROM) inicializada com o programa de teste.
* **`data_memory.v`**: Memória de dados (RAM) para operações de Load/Store.
* **`TopProjeto_tb.v`**: Testbench para validação funcional via simulação.

## Simulação

O projeto inclui um testbench (`TopProjeto_tb.v`) e um script de automação para o ModelSim (`simulate.do`).

### Pré-requisitos
* ModelSim-Altera (ou equivalente).

### Executando a Simulação
1.	Abra o ModelSim e navegue até o diretório do projeto.
2.	Execute o script de simulação no console:
	```tcl
	do simulate.do
	```
3.	O script irá compilar todos os arquivos `.v`, carregar o testbench e configurar a janela de *Waveform* com os sinais relevantes (PC, Instrução, Registradores \$8, \$9, \$16 e saídas da ULA).

## Implementação em FPGA

O projeto foi configurado para a placa **Altera DE2 (Cyclone II EP2C35F672C6)**.

### Pinagem e Interface
* **Clock:** `CLOCK_50` (50MHz).
* **Reset:** `SW[17]` (Reset global do processador).
* **Clock Control:** `SW[0]` (Hold/Pause do divisor de clock).
* **Displays 7-Seg:**
    * `HEX7`: Exibe o nibble menos significativo do PC (Program Counter).
    * `HEX6`: Exibe a operação da ULA (caracteres simbólicos: A=Add, E=And, O=Or, b=Sub, S=Slt).
    * `HEX5`: Registrador de leitura 1 (bits 3-0).
    * `HEX4`: Registrador de leitura 2 ou Imediato (bits 3-0).
    * `HEX3` a `HEX0`: Resultado da escrita (WriteData).

### Síntese
Utilize o arquivo `TopProjeto.qpf` (Quartus Project File) para abrir o projeto no Quartus II Web Edition (v13.0sp1 recomendado para Cyclone II).

## Programa de Teste Atual

A memória de instruções (`instruction_memory.v`) está pré-carregada com o seguinte programa assembly para validação das instruções de desvio (`beq`, `j`) e transferência de dados:

| Endereço | Instrução Assembly | Hexadecimal | Comentário |
| :--- | :--- | :--- | :--- |
| `0x00` | `beq $8, $9, 1` | `0x11090001` | Se $8 == $9, salta para PC+4+4 (Endereço 8) |
| `0x04` | `addi $8, $8, 2` | `0x21080002` | Incrementa $8 (executado se o branch falhar) |
| `0x08` | `sw $8, 0($12)` | `0xAD080000` | Salva $8 na memória |
| `0x0C` | `lw $16, 0($12)` | `0x8D100000` | Lê da memória para $16 |
| `0x10` | `sub $8, $16, $10` | `0x021A4022` | Subtração R-Type |
| `0x14` | `j 0` | `0x08000000` | Loop infinito (volta para 0) |

### Estado Inicial Esperado
Para a execução correta deste teste, o banco de registradores (`bancoRegistradores.v`) inicializa:
* `$8 = 5`
* `$9 = 5`
* `$10 = 1`
* `$12 = 4`

## Autores
* **Rafael Eustáquio**
* **Wescley Júnior** — [wescley.dev](https://wescley.dev)
