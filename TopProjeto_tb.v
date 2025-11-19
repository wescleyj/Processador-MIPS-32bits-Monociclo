/*
    Alunos: Rafael Eustáquio e Wescley Júnior
    Prática 8
    Módulo: TopProjeto_tb
    Data: 18/11/2025
    Descrição: Bancada de testes com valores PEQUENOS e LIMPOS (sem letras).
               Memória = 0010, Registrador = 0005.
*/

`timescale 1ns / 1ps

module TopProjeto_tb;

    // --- Parâmetros do Teste ---
    parameter CLK_PERIOD = 20;      // Período do clock de 50MHz (20ns)

    // --- Sinais de Teste ---
    reg CLOCK_50_tb;
    reg [17:0] SW_tb;

    // Saídas do DUT
    wire [0:6] HEX0_tb, HEX1_tb, HEX2_tb, HEX3_tb, HEX4_tb, HEX5_tb, HEX6_tb, HEX7_tb;
    wire [17:0] LEDR_tb;

    // --- Variáveis de Controle do Testbench ---
    integer test_count = 0;
    integer error_count = 0;
    integer instruction_num = 0;

    // Instancia o TopProjeto (Device Under Test - DUT)
    TopProjeto dut (
        .CLOCK_50(CLOCK_50_tb),
        .SW(SW_tb),
        .HEX0(HEX0_tb), .HEX1(HEX1_tb), .HEX2(HEX2_tb), .HEX3(HEX3_tb),
        .HEX4(HEX4_tb), .HEX5(HEX5_tb), .HEX6(HEX6_tb), .HEX7(HEX7_tb),
        .LEDR(LEDR_tb)
    );

    // --- Gerador de Clock ---
    initial begin
        CLOCK_50_tb = 1'b0;
        forever #(CLK_PERIOD / 2) CLOCK_50_tb = ~CLOCK_50_tb;
    end

    // --- Task: Converte segmentos 7-seg para valor hexadecimal ---
    function [3:0] seg_to_hex;
        input [0:6] seg;
        begin
            case (seg)
                7'b0000001: seg_to_hex = 4'h0;
                7'b1001111: seg_to_hex = 4'h1;
                7'b0010010: seg_to_hex = 4'h2;
                7'b0000110: seg_to_hex = 4'h3;
                7'b1001100: seg_to_hex = 4'h4;
                7'b0100100: seg_to_hex = 4'h5;
                7'b0100000: seg_to_hex = 4'h6;
                7'b0001111: seg_to_hex = 4'h7;
                7'b0000000: seg_to_hex = 4'h8;
                7'b0000100: seg_to_hex = 4'h9;
                7'b0001000: seg_to_hex = 4'hA;
                7'b1100000: seg_to_hex = 4'hB;
                7'b0110001: seg_to_hex = 4'hC;
                7'b1000010: seg_to_hex = 4'hD;
                7'b0110000: seg_to_hex = 4'hE;
                7'b0111000: seg_to_hex = 4'hF;
                default: seg_to_hex = 4'hX;
            endcase
        end
    endfunction

    // --- Task: Lê o valor de 16 bits dos displays HEX3-0 ---
    function [15:0] read_hex_display;
        input dummy;
        begin
            read_hex_display = {seg_to_hex(HEX3_tb), seg_to_hex(HEX2_tb), 
                               seg_to_hex(HEX1_tb), seg_to_hex(HEX0_tb)};
        end
    endfunction

    // --- Task: Aguarda N ciclos do clock lento ---
    task wait_slow_clocks;
        input integer n_cycles;
        integer i;
        reg old_clock;
        begin
            for (i = 0; i < n_cycles; i = i + 1) begin
                old_clock = dut.clock;
                @(posedge dut.clock);
                $display("   [Clock %0d] PC = 0x%08h", i+1, dut.PROCESSADOR.pc_out);
            end
        end
    endtask

    // --- Task: Aguarda N ciclos do clock rápido ---
    task wait_fast_clocks;
        input integer n_cycles;
        integer i;
        begin
            for (i = 0; i < n_cycles; i = i + 1) begin
                @(posedge CLOCK_50_tb);
            end
        end
    endtask

    // --- Task: Verifica um registrador do banco ---
    task check_register;
        input [4:0] reg_addr;
        input [31:0] expected_value;
        input [8*60:1] test_name;
        reg [31:0] actual_value;
        begin
            test_count = test_count + 1;
            actual_value = dut.PROCESSADOR.bancoRegistradores_inst.registers[reg_addr];
            
            if (actual_value !== expected_value) begin
                error_count = error_count + 1;
                $display("================================================================");
                $display("[%0d] FAIL: %s", test_count, test_name);
                $display("   Register:    $%0d", reg_addr);
                $display("   Expected:    0x%08h", expected_value);
                $display("   Actual:      0x%08h", actual_value);
                $display("================================================================");
            end else begin
                $display("[%0d] PASS: %s", test_count, test_name);
                $display("   Register $%0d = 0x%08h", reg_addr, actual_value);
            end
        end
    endtask

    // --- Task: Verifica uma posição da memória ---
    task check_memory;
        input [5:0] byte_addr;
        input [31:0] expected_value;
        input [8*60:1] test_name;
        reg [31:0] actual_value;
        begin
            test_count = test_count + 1;
            // Lê 4 bytes consecutivos da memória
            actual_value = {dut.PROCESSADOR.data_memory_inst.memory[byte_addr],
                           dut.PROCESSADOR.data_memory_inst.memory[byte_addr+1],
                           dut.PROCESSADOR.data_memory_inst.memory[byte_addr+2],
                           dut.PROCESSADOR.data_memory_inst.memory[byte_addr+3]};
            
            if (actual_value !== expected_value) begin
                error_count = error_count + 1;
                $display("================================================================");
                $display("[%0d] FAIL: %s", test_count, test_name);
                $display("   Memory Addr: 0x%02h", byte_addr);
                $display("   Expected:    0x%08h", expected_value);
                $display("   Actual:      0x%08h", actual_value);
                $display("================================================================");
            end else begin
                $display("[%0d] PASS: %s", test_count, test_name);
                $display("   Memory[0x%02h] = 0x%08h", byte_addr, actual_value);
            end
        end
    endtask

    // --- Task: Verifica o PC ---
    task check_pc;
        input [31:0] expected_pc;
        input [8*60:1] test_name;
        reg [31:0] actual_pc;
        begin
            test_count = test_count + 1;
            actual_pc = dut.PROCESSADOR.pc_out;
            
            if (actual_pc !== expected_pc) begin
                error_count = error_count + 1;
                $display("================================================================");
                $display("[%0d] FAIL: %s", test_count, test_name);
                $display("   Expected PC: 0x%08h", expected_pc);
                $display("   Actual PC:   0x%08h", actual_pc);
                $display("================================================================");
            end else begin
                $display("[%0d] PASS: %s", test_count, test_name);
                $display("   PC = 0x%08h", actual_pc);
            end
        end
    endtask

    // --- Task: Verifica o display HEX (writeData) ---
    task check_hex_display;
        input [15:0] expected_value;
        input [8*60:1] test_name;
        reg [15:0] actual_value;
        begin
            test_count = test_count + 1;
            actual_value = read_hex_display(0);
            
            if (actual_value !== expected_value) begin
                error_count = error_count + 1;
                $display("================================================================");
                $display("[%0d] FAIL: %s", test_count, test_name);
                $display("   Expected Display: 0x%04h", expected_value);
                $display("   Actual Display:   0x%04h", actual_value);
                $display("================================================================");
            end else begin
                $display("[%0d] PASS: %s", test_count, test_name);
                $display("   HEX Display = 0x%04h", actual_value);
            end
        end
    endtask

    // --- Task: Mostra o estado completo do processador ---
    task display_processor_state;
        input [8*80:1] label;
        begin
            $display("\n****************************************************************");
            $display("   %s", label);
            $display("****************************************************************");
            $display("   PC = 0x%08h", dut.PROCESSADOR.pc_out);
            $display("   Instruction = 0x%08h", dut.PROCESSADOR.instruction_memory_inst.instruction);
            $display("   ---");
            $display("   $8  (t0) = 0x%08h", dut.PROCESSADOR.bancoRegistradores_inst.registers[8]);
            $display("   $9  (t1) = 0x%08h", dut.PROCESSADOR.bancoRegistradores_inst.registers[9]);
            $display("   $16 (s0) = 0x%08h", dut.PROCESSADOR.bancoRegistradores_inst.registers[16]);
            $display("   ---");
            $display("   Mem[0x00] = 0x%02h%02h%02h%02h", 
                     dut.PROCESSADOR.data_memory_inst.memory[0], dut.PROCESSADOR.data_memory_inst.memory[1],
                     dut.PROCESSADOR.data_memory_inst.memory[2], dut.PROCESSADOR.data_memory_inst.memory[3]);
            $display("   Mem[0x04] = 0x%02h%02h%02h%02h",
                     dut.PROCESSADOR.data_memory_inst.memory[4], dut.PROCESSADOR.data_memory_inst.memory[5],
                     dut.PROCESSADOR.data_memory_inst.memory[6], dut.PROCESSADOR.data_memory_inst.memory[7]);
            $display("   ---");
            $display("   HEX Display (writeData) = 0x%04h", read_hex_display(0));
            $display("****************************************************************\n");
        end
    endtask

    // --- Bloco Principal de Testes ---
    initial begin
        $display("\n\n");
        $display("####################################################################");
        $display("###   TESTBENCH: Pratica 8 - Processador MIPS Monociclo        ###");
        $display("####################################################################");
        $display("\n");

        // === INICIALIZAÇÃO ===
        SW_tb = 18'b0;
        SW_tb[17] = 1'b1; // Ativa reset global
        SW_tb[0] = 1'b1;  // Ativa reset do divisor

        $display(">>> Aplicando reset...");
        wait_fast_clocks(20);

        SW_tb[17] = 1'b0; // Libera reset global
        SW_tb[0]  = 1'b0; // Libera divisor de clock
        $display(">>> Reset liberado. Processador iniciando...\n");

        // Aguarda inicialização
        wait_fast_clocks(2);
        
        display_processor_state("ESTADO INICIAL (Apos Reset)");

        // ================================================================
        // INSTRUÇÃO 1: lw $8, 0($16)
        // Carrega Mem[0] (0x10) -> $8
        // ================================================================
        instruction_num = instruction_num + 1;
        $display("\n\n");
        $display("====================================================================");
        $display("   INSTRUCAO 1: lw $8, 0($16)");
        $display("   PC = 0x00");
        $display("====================================================================");
        
        // LW mostra o dado lido -> 0010 (Valor limpo)
        check_hex_display(16'h0010, "Display mostra writeData = Mem[0] (0010)");
        
        wait_slow_clocks(1);
        wait_fast_clocks(2);
        
        display_processor_state("APOS INSTRUCAO 1");
        check_pc(32'h00000001, "PC apos lw");
        check_register(8, 32'h00000010, "Registrador $8 apos lw (0010)");

        // ================================================================
        // INSTRUÇÃO 2: sw $9, 0($16)
        // Salva $9 (0x05) -> Mem[0]
        // ================================================================
        instruction_num = instruction_num + 1;
        $display("\n\n");
        $display("====================================================================");
        $display("   INSTRUCAO 2: sw $9, 0($16)");
        $display("   PC = 0x04");
        $display("====================================================================");
        
        // SW mostra o endereço calculado pela ULA (0x0000)
        check_hex_display(16'h0000, "Display mostra ALU Result (Address 0)");
        
        wait_slow_clocks(1);
        wait_fast_clocks(2);
        
        display_processor_state("APOS INSTRUCAO 2");
        check_pc(32'h00000002, "PC apos sw");
        check_memory(6'h00, 32'h00000005, "Memoria[0] apos sw (0005)");

        // ================================================================
        // INSTRUÇÃO 3: add $8, $16, $9
        // $8 = $16 (0) + $9 (5) = 5
        // ================================================================
        instruction_num = instruction_num + 1;
        $display("\n\n");
        $display("====================================================================");
        $display("   INSTRUCAO 3: add $8, $16, $9");
        $display("   PC = 0x08");
        $display("====================================================================");
        
        // ADD mostra o resultado da ULA (0 + 5 = 0005)
        check_hex_display(16'h0005, "Display mostra resultado add (0005)");
        
        wait_slow_clocks(1);
        wait_fast_clocks(2);
        
        display_processor_state("APOS INSTRUCAO 3");
        check_pc(32'h00000003, "PC apos add");
        check_register(8, 32'h00000005, "Registrador $8 apos add (0005)");

        // ================================================================
        // INSTRUÇÃO 4: sw $8, 4($16)
        // Salva $8 (5) -> Mem[4]
        // ================================================================
        instruction_num = instruction_num + 1;
        $display("\n\n");
        $display("====================================================================");
        $display("   INSTRUCAO 4: sw $8, 4($16)");
        $display("   PC = 0x0C");
        $display("====================================================================");
        
        // SW mostra o endereço calculado (0+4 = 0x0004)
        check_hex_display(16'h0004, "Display mostra ALU Result (Address 4)");
        
        wait_slow_clocks(1);
        wait_fast_clocks(2);
        
        display_processor_state("APOS INSTRUCAO 4");
        check_pc(32'h00000004, "PC apos sw");
        check_memory(6'h04, 32'h00000005, "Memoria[4] apos sw (0005)");

        // ================================================================
        // INSTRUÇÃO 5: lw $9, 4($16)
        // Carrega Mem[4] (5) -> $9
        // ================================================================
        instruction_num = instruction_num + 1;
        $display("\n\n");
        $display("====================================================================");
        $display("   INSTRUCAO 5: lw $9, 4($16)");
        $display("   PC = 0x10");
        $display("====================================================================");
        
        // LW mostra o dado lido da memória (0005)
        check_hex_display(16'h0005, "Display mostra writeData = $9[15:0] (0005)");
        
        wait_slow_clocks(1);
        wait_fast_clocks(2);
        
        display_processor_state("APOS INSTRUCAO 5");
        check_pc(32'h00000005, "PC apos lw");
        check_register(9, 32'h00000005, "Registrador $9 apos lw (0005)");

        // ================================================================
        // ESTADO FINAL
        // ================================================================
        $display("\n\n");
        display_processor_state("ESTADO FINAL DO PROCESSADOR");

        // --- Relatório Final ---
        $display("\n\n");
        $display("####################################################################");
        if (error_count == 0) begin
            $display("###   RESULTADO: TODOS OS %0d TESTES PASSARAM!                 ###", test_count);
        end else begin
            $display("###   RESULTADO: %0d DE %0d TESTES FALHARAM!                   ###", error_count, test_count);
        end
        $display("####################################################################");
        $display("\n");

        wait_fast_clocks(50);
        $finish;
    end

endmodule