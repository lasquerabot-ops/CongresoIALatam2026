#!/bin/bash
# ============================================================
#  setup-ollama.sh — Instala y configura Ollama de forma óptima
#  Parte del repo: IA Soberana con Hardware Reciclado
#
#  Configura: escuchar en la red, mantener modelos calientes,
#  y limitar modelos cargados para no saturar la RAM.
# ============================================================

set -e
echo "=========================================="
echo " Setup de Ollama para IA soberana"
echo "=========================================="

# 1. Instalar si no está
if ! command -v ollama >/dev/null 2>&1; then
    echo "→ Instalando Ollama..."
    curl -fsSL https://ollama.com/install.sh | sh
else
    echo "✓ Ollama ya está instalado"
fi

# 2. Detectar RAM para decidir MAX_LOADED_MODELS
RAM_G=$(free -g | awk 'NR==2{print $2}')
if [ "$RAM_G" -ge 16 ]; then
    MAXMODELS=2
    echo "→ Detectados ${RAM_G} GB de RAM: permitiendo 2 modelos calientes"
else
    MAXMODELS=1
    echo "→ Detectados ${RAM_G} GB de RAM: 1 modelo caliente (conservador)"
fi

# 3. Configurar el servicio (override de systemd)
echo "→ Configurando el servicio de Ollama..."
mkdir -p /etc/systemd/system/ollama.service.d
cat > /etc/systemd/system/ollama.service.d/override.conf << EOF
[Service]
Environment="OLLAMA_HOST=0.0.0.0:11434"
Environment="OLLAMA_KEEP_ALIVE=30m"
Environment="OLLAMA_MAX_LOADED_MODELS=${MAXMODELS}"
EOF

systemctl daemon-reload
systemctl restart ollama
sleep 2

echo ""
echo "→ Configuración aplicada:"
systemctl show ollama | grep -i environment | tr ' ' '\n' | grep OLLAMA | sed 's/^/  /'

echo ""
echo "=========================================="
echo " Listo. Ahora descargá un modelo:"
echo "   ollama pull llama3.2:3b     # liviano"
echo "   ollama pull llama3.1:8b     # más calidad"
echo ""
echo " Y medí tu velocidad:"
echo "   ./benchmark.sh"
echo "=========================================="
