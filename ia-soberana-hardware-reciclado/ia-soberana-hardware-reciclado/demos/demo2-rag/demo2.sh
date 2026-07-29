#!/bin/bash
# ============================================================
#  DEMO 2 · "Matar la alucinación con la ley argentina"
#  Infraestructura RAG: Qdrant + embeddings + verificación
#
#  Uso (dentro del LXC, mismo donde corre Ollama y Docker):
#     ./demo2.sh instalar   -> levanta Qdrant + baja modelo de embeddings
#     ./demo2.sh check      -> verificación pre-demo
#     ./demo2.sh ley        -> intenta descargar la ley 25.326 (con fallback manual)
# ============================================================

EMBED_MODEL="bge-m3"          # multilingüe, excelente en español (dim 1024)
LLM_MODEL="qwen2.5:7b"        # rinde muy bien en español
LEY_FILE="$HOME/ley25326.txt"

verde()  { echo -e "\e[32m✓ $1\e[0m"; }
rojo()   { echo -e "\e[31m✗ $1\e[0m"; }
titulo() { echo -e "\n\e[1;36m== $1 ==\e[0m"; }

case "$1" in

instalar)
    titulo "1. Levantando Qdrant (base vectorial) en Docker"
    if docker ps --format '{{.Names}}' | grep -q '^qdrant$'; then
        verde "Qdrant ya está corriendo"
    else
        docker run -d --name qdrant \
          -p 6333:6333 \
          -v qdrant_data:/qdrant/storage \
          --restart always \
          qdrant/qdrant && verde "Qdrant levantado en puerto 6333"
    fi

    titulo "2. Bajando modelo de embeddings ($EMBED_MODEL, ~1.2 GB)"
    ollama pull "$EMBED_MODEL" && verde "embeddings listos"

    titulo "3. Verificando LLM ($LLM_MODEL)"
    ollama list | grep -q "${LLM_MODEL%%:*}" && verde "LLM presente" \
        || { echo "   bajando..."; ollama pull "$LLM_MODEL"; }

    titulo "4. Dependencia Python"
    python3 -c "import requests" 2>/dev/null && verde "requests OK" \
        || pip3 install requests --break-system-packages

    echo ""
    verde "Infraestructura lista. Siguiente paso: ./demo2.sh ley"
    ;;

ley)
    titulo "Descargando Ley 25.326 (Protección de Datos Personales)"
    URL="http://servicios.infoleg.gob.ar/infolegInternet/anexos/60000-64999/64790/texact.htm"
    if curl -fsL "$URL" -o /tmp/ley.htm 2>/dev/null; then
        # limpiar HTML a texto plano
        python3 - << 'PYEOF'
import re, html
raw = open('/tmp/ley.htm', encoding='latin-1', errors='ignore').read()
txt = re.sub(r'<script.*?</script>|<style.*?</style>', ' ', raw, flags=re.S|re.I)
txt = re.sub(r'<[^>]+>', ' ', txt)
txt = html.unescape(txt)
txt = re.sub(r'[ \t]+', ' ', txt)
txt = re.sub(r'\n\s*\n+', '\n\n', txt)
import os
out = os.path.expanduser('~/ley25326.txt')
open(out, 'w', encoding='utf-8').write(txt.strip())
print(f"guardado {out} ({len(txt)} caracteres)")
PYEOF
        verde "Ley descargada y limpiada -> $LEY_FILE"
    else
        rojo "No se pudo descargar automáticamente (infoleg a veces bloquea)."
        echo "   PLAN B manual (5 minutos):"
        echo "   1. Abrí en el navegador: $URL"
        echo "   2. Seleccioná todo el texto de la ley y copialo"
        echo "   3. Pegalo en: nano $LEY_FILE"
    fi
    ;;

check)
    titulo "VERIFICACIÓN PRE-DEMO 2"

    titulo "1. Qdrant"
    if curl -fs http://localhost:6333/collections >/dev/null 2>&1; then
        verde "Qdrant responde en :6333"
        curl -s http://localhost:6333/collections | python3 -c \
          "import sys,json; c=[x['name'] for x in json.load(sys.stdin)['result']['collections']]; print('   colecciones:', c or 'ninguna todavía')"
    else
        rojo "Qdrant no responde -> ./demo2.sh instalar"
    fi

    titulo "2. Modelos en Ollama"
    for m in "$EMBED_MODEL" "$LLM_MODEL"; do
        ollama list | grep -q "${m%%:*}" && verde "$m" || rojo "$m FALTA"
    done

    titulo "3. Texto de la ley"
    if [ -s "$LEY_FILE" ]; then
        verde "ley25326.txt presente ($(wc -c < "$LEY_FILE") bytes)"
        grep -c "ARTICULO" "$LEY_FILE" | xargs -I{} echo "   artículos detectados: {}"
    else
        rojo "falta $LEY_FILE -> ./demo2.sh ley"
    fi

    titulo "4. Índice RAG"
    N=$(curl -s http://localhost:6333/collections/ley25326 2>/dev/null | \
        python3 -c "import sys,json;print(json.load(sys.stdin)['result']['points_count'])" 2>/dev/null)
    if [ -n "$N" ] && [ "$N" -gt 0 ]; then
        verde "colección 'ley25326' indexada con $N fragmentos"
    else
        rojo "sin indexar -> python3 rag_ley.py ingestar"
    fi
    ;;

*)
    echo "Uso: $0 {instalar|ley|check}"
    ;;
esac
