#!/bin/bash
# filepath: /home/rafael/Desktop/praticas-laoc1-mips/pratica8_WescleyJ_RafaelEustaquio/concat_verilog.sh
# ==============================================================================
# Script para concatenar todos os arquivos Verilog da Prática 8
# Alunos: Rafael Eustáquio e Wescley Júnior
# Data: 18/11/2025
#
# Descrição:
# Este script concatena todos os arquivos .v do diretório atual em um único
# arquivo chamado 'all_verilog_files.txt', incluindo o nome de cada arquivo
# antes de seu conteúdo.
#
# Uso:
#   chmod +x concat_verilog.sh
#   ./concat_verilog.sh
# ==============================================================================

# Define o nome do arquivo de saída
OUTPUT_FILE="all_verilog_files.txt"

# Remove o arquivo de saída anterior, se existir
if [ -f "$OUTPUT_FILE" ]; then
    echo "Removendo arquivo anterior: $OUTPUT_FILE"
    rm "$OUTPUT_FILE"
fi

# Cria cabeçalho do arquivo
echo "================================================================================" >> "$OUTPUT_FILE"
echo "CONCATENAÇÃO DE TODOS OS ARQUIVOS VERILOG - PRÁTICA 8" >> "$OUTPUT_FILE"
echo "Alunos: Rafael Eustáquio e Wescley Júnior" >> "$OUTPUT_FILE"
echo "Data: $(date '+%d/%m/%Y %H:%M:%S')" >> "$OUTPUT_FILE"
echo "Diretório: $(pwd)" >> "$OUTPUT_FILE"
echo "================================================================================" >> "$OUTPUT_FILE"
echo "" >> "$OUTPUT_FILE"

# Contador de arquivos
file_count=0

# Itera sobre todos os arquivos .v no diretório atual (ordenados alfabeticamente)
for file in *.v; do
    # Verifica se o arquivo existe (evita erro quando não há arquivos .v)
    if [ -f "$file" ]; then
        file_count=$((file_count + 1))
        
        echo "Processando: $file"
        
        # Adiciona separador e nome do arquivo
        echo "" >> "$OUTPUT_FILE"
        echo "################################################################################" >> "$OUTPUT_FILE"
        echo "# ARQUIVO: $file" >> "$OUTPUT_FILE"
        echo "################################################################################" >> "$OUTPUT_FILE"
        echo "" >> "$OUTPUT_FILE"
        
        # Adiciona o conteúdo do arquivo
        cat "$file" >> "$OUTPUT_FILE"
        
        # Adiciona linha em branco no final
        echo "" >> "$OUTPUT_FILE"
    fi
done

# Adiciona rodapé
echo "" >> "$OUTPUT_FILE"
echo "================================================================================" >> "$OUTPUT_FILE"
echo "FIM DA CONCATENAÇÃO" >> "$OUTPUT_FILE"
echo "Total de arquivos processados: $file_count" >> "$OUTPUT_FILE"
echo "================================================================================" >> "$OUTPUT_FILE"

# Mensagem final
echo ""
echo "=========================================="
echo "✓ Concatenação concluída com sucesso!"
echo "  Arquivo gerado: $OUTPUT_FILE"
echo "  Total de arquivos: $file_count"
echo "  Tamanho: $(wc -l < "$OUTPUT_FILE") linhas"
echo "=========================================="
echo ""
