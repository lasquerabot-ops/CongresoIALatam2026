#!/bin/bash
# ============================================================
#  diagnostico.sh — Chequea si tu hardware está listo para IA local
#  Parte del repo: IA Soberana con Hardware Reciclado
# ============================================================

verde()  { echo -e "\e[32m  ✓ $1\e[0m"; }
rojo()   { echo -e "\e[31m  ✗ $1\e[0m"; }
amar()   { echo -e "\e[33m  ⚠ $1\e[0m"; }
tit()    { echo -e "\n\e[1;36m== $1 ==\e[0m"; }

echo "=========================================="
echo " Diagnóstico de hardware para IA local"
echo "=========================================="

tit "CPU"
CORES=$(nproc)
echo "  Núcleos disponibles: $CORES"
[ "$CORES" -ge 4 ] && verde "suficientes núcleos" || amar "pocos núcleos ($CORES); ideal 4+"
if grep -q avx2 /proc/cpuinfo; then
    verde "AVX2 presente (Ollama va a rendir bien)"
else
    rojo "AVX2 AUSENTE — la inferencia irá lentísima"
    echo "     Si es una VM, configurá cpu:host en el hypervisor."
fi

tit "Memoria RAM"
TOTAL_G=$(free -g | awk 'NR==2{print $2}')
AVAIL_G=$(free -g | awk 'NR==2{print $7}')
echo "  RAM total: ${TOTAL_G} GB · disponible: ${AVAIL_G} GB"
if [ "$TOTAL_G" -ge 8 ]; then
    verde "suficiente para modelos de 3B-8B"
else
    amar "RAM justa; te alcanza para modelos de 1B-3B"
fi
SWAP_USED=$(free -m | awk '/Swap|Inter/{print $3}')
if [ -n "$SWAP_USED" ] && [ "$SWAP_USED" -gt 100 ]; then
    rojo "swap en uso (${SWAP_USED} MB) — la inferencia se ralentiza"
else
    verde "sin swap en uso"
fi

tit "Ancho de banda de RAM (dual channel)"
if command -v dmidecode >/dev/null 2>&1; then
    MODULOS=$(dmidecode -t memory 2>/dev/null | grep -c "^\s*Size: [0-9]")
    echo "  Módulos poblados: $MODULOS"
    [ "$MODULOS" -ge 2 ] && verde "dual channel probable (más ancho de banda)" \
        || amar "un solo módulo: perdés ~50% de ancho de banda"
    dmidecode -t memory 2>/dev/null | grep -E "Speed:|Configured" | grep -v Unknown | head -2 | sed 's/^\s*/  /'
else
    amar "dmidecode no disponible (corré con sudo para ver detalles de RAM)"
fi

tit "Software"
command -v ollama >/dev/null 2>&1 && verde "Ollama instalado" || rojo "Ollama NO instalado (ver docs/02-instalacion.md)"
command -v docker >/dev/null 2>&1 && verde "Docker instalado (para Open WebUI)" || amar "Docker no instalado (opcional, para la interfaz web)"

if command -v ollama >/dev/null 2>&1; then
    tit "Modelos descargados"
    ollama list 2>/dev/null | tail -n +2 | awk '{print "  · " $1 " (" $3 " " $4 ")"}' || echo "  (ninguno todavía)"
fi

echo ""
echo "=========================================="
echo " Diagnóstico completo."
echo " Siguiente paso: ./benchmark.sh para medir tu velocidad"
echo "=========================================="
