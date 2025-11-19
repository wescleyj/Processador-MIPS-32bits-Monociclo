# Prática 9: Instruções de Desvio (BEQ e J) - Guia de Teste

Este documento descreve o roteiro de execução para validar as instruções de desvio `beq` e `j` no processador MIPS implementado.

## 1. Configuração Inicial

Antes de iniciar a execução, os seguintes valores devem ser configurados:

### Registradores Iniciais

- **$8**: 5
- **$9**: 5
- **$10**: 1
- **$12**: 4

### Programa a ser Executado

O programa a seguir será executado para testar as instruções de desvio:

| Endereço | Instrução Assembly | Código Máquina (Hex) |
| -------- | ------------------ | -------------------- |
| 0        | `beq $8, $9, 1`    | `0x11090001`         |
| 4        | `addi $8, $8, 2`   | `0x21080002`         |
| 8        | `sw $8, 0($12)`    | `0xAD080000`         |
| 12       | `lw $16, 0($12)`   | `0x8D100000`         |
| 16       | `sub $8, $16, $10` | `0x021A4022`         |
| 20       | `j 0`              | `0x08000000`         |

---

## 2. Roteiro de Execução e Valores Esperados

A tabela a seguir detalha o estado do processador em cada ciclo de clock.

| PC     | Instrução          | `$8` | `$9` | `$10` | `$12` | `$16` | ReadData1 | ReadData2 | Zero | ALUResult | WriteDataMem | WriteDataRegs | Próximo PC |
| ------ | ------------------ | ---- | ---- | ----- | ----- | ----- | --------- | --------- | ---- | --------- | ------------ | ------------- | ---------- |
| **0**  | `beq $8, $9, 1`    | 5    | 5    | 1     | 4     | X     | 5         | 5         | 1    | X         | X            | X             | **8**      |
| **8**  | `sw $8, 0($12)`    | 5    | 5    | 1     | 4     | X     | 5         | 4         | 0    | 4         | 5            | X             | **12**     |
| **12** | `lw $16, 0($12)`   | 5    | 5    | 1     | 4     | X     | X         | 4         | 0    | 4         | X            | 5             | **16**     |
| **16** | `sub $8, $16, $10` | 5    | 5    | 1     | 4     | 5     | 5         | 1         | 0    | 4         | X            | 4             | **20**     |
| **20** | `j 0`              | 4    | 5    | 1     | 4     | 5     | X         | X         | X    | X         | X            | X             | **0**      |
| **0**  | `beq $8, $9, 1`    | 4    | 5    | 1     | 4     | 5     | 4         | 5         | 0    | X         | X            | X             | **4**      |
| **4**  | `addi $8, $8, 2`   | 4    | 5    | 1     | 4     | 5     | 4         | X         | 0    | 6         | X            | 6             | **8**      |
| **8**  | `sw $8, 0($12)`    | 6    | 5    | 1     | 4     | 5     | 6         | 4         | 0    | 4         | 6            | X             | **12**     |

### Análise da Execução

- **PC = 0:** `beq $8, $9, 1`

  - Como `$8` (5) é igual a `$9` (5), o desvio é tomado.
  - O `PC` salta para o endereço `8` (`PC+4 + 1*4`).

- **PC = 8:** `sw $8, 0($12)`

  - O valor de `$8` (5) é armazenado na memória no endereço contido em `$12` (4). `Mem[4]` agora é 5.

- **PC = 12:** `lw $16, 0($12)`

  - O valor da memória no endereço de `$12` (4), que é 5, é carregado em `$16`.

- **PC = 16:** `sub $8, $16, $10`

  - `$8` é atualizado para `$16` (5) - `$10` (1) = 4.

- **PC = 20:** `j 0`

  - O processador salta incondicionalmente para o endereço `0`.

- **PC = 0 (2ª vez):** `beq $8, $9, 1`

  - Agora `$8` (4) é diferente de `$9` (5), então o desvio **não** é tomado.
  - O `PC` avança para `4`.

- **PC = 4:** `addi $8, $8, 2`

  - A instrução que foi pulada na primeira iteração é executada.
  - `$8` é atualizado para `$8` (4) + 2 = 6.

- **PC = 8 (2ª vez):** `sw $8, 0($12)`
  - O novo valor de `$8` (6) é armazenado em `Mem[4]`.

O ciclo então se repete.

---

## 3. Como Testar na Placa FPGA

### Mapeamento de Pinos

- **SW[17]:** Reset Global
- **SW[0]:** Hold Clock (segura em 0)
- **LEDR[0]:** Clock dividido
- **HEX7:** PC[3:0]
- **HEX6:** Operação da ULA
- **HEX5:** ReadData1[3:0]
- **HEX4:** ReadData2[3:0] ou Imm[3:0]
- **HEX3..0:** WriteData / Resultado

### Passo a Passo

1. **Compile e grave** o projeto na placa.
2. **Resete o sistema** usando o `SW[17]`.
3. **Libere o clock** com `SW[0]` e observe a sequência de execução nos displays, comparando com a tabela de valores esperados.

**Alunos:** Rafael Eustáquio e Wescley Júnior
