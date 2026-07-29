#!/bin/bash
# ============================================================
#  benchmark.sh — Mide la velocidad de inferencia de tu hardware
#  Parte del repo: IA Soberana con Hardware Reciclado
#
#  Uso:  ./benchmark.sh [modelo]
#        ./benchmark.sh                 # usa llama3.1:8b por defecto
#        ./benchmark.sh llama3.2:3b     # mide otro modelo
# ============================================================

MODELO="${1:-llama3.1:8b}"
PROMPT="Explicá qué es la soberanía tecnológica en 3 oraciones."
LOG="benchmark_$(date +%Y%m%d_%H%M).log"

echo "=========================================="
echo " Benchmark de inferencia"
echo " Modelo: $MODELO"
echo " Fecha:  $(date '+%F %T')"
echo "=========================================="

# Info del sistema
echo ""
echo "--- Hardware ---"
echo "Núcleos disponibles: $(nproc)"
if grep -q avx2 /proc/cpuinfo; then
    echo "AVX2: presente ✓"
else
    echo "AVX2: AUSENTE ✗ (la inferencia irá lentísima; revisá cpu:host en la VM)"
fi
echo "RAM disponible: $(free -h | awk 'NR==2{print $7}')"
if command -v dmidecode >/dev/null 2>&1; then
    SPEED=$(dmidecode -t memory 2>/dev/null | grep "Configured Memory Speed" | head -1 | awk '{print $4, $5}')
    [ -n "$SPEED" ] && echo "Velocidad RAM configurada: $SPEED"
fi

# Benchmark
echo ""
echo "--- Ejecutando inferencia (con calentamiento previo) ---"
ollama run "$MODELO" "listo" >/dev/null 2>&1   # calentar

echo "Corriendo benchmark real..."
{
    echo "=== $(date '+%F %T') · $MODELO ==="
    ollama run "$MODELO" "$PROMPT" --verbose 2>&1 | \
        grep -E "eval count|eval rate|load duration|total duration"
} | tee -a "$LOG"

echo ""
echo "=========================================="
echo " Resultado guardado en: $LOG"
echo ""
echo " Interpretá tu número:"
echo "  - eval rate = tu velocidad de generación (tokens/segundo)"
echo "  - Techo teórico = (ancho de banda RAM GB/s) ÷ (tamaño modelo GB)"
echo "  - Un buen resultado es ~70-80% del techo teórico"
echo "=========================================="
