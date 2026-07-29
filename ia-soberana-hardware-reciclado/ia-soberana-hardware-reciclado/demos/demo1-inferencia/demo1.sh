#!/bin/bash
# ============================================================
#  DEMO 1 · "El chatbot soberano, midiendo tokens"
#  Taller: IA Soberana con Hardware Reciclado · Congreso IA-LATAM 2026
#
#  Uso (dentro del LXC con Ollama):
#     ./demo1.sh check      -> verificación pre-demo (correr 30 min antes)
#     ./demo1.sh calentar   -> carga el modelo en RAM (evita silencio incómodo)
#     ./demo1.sh bench      -> benchmark 8B vs 3B con log en archivo
#     ./demo1.sh aislar     -> corta internet del LXC (¡solo del LXC!)
#     ./demo1.sh probar     -> demuestra en vivo que no hay internet
#     ./demo1.sh restaurar  -> devuelve el gateway
# ============================================================

MODELO_GRANDE="llama3.1:8b"
MODELO_CHICO="llama3.2:3b"
PROMPT='Explicá qué es la soberanía tecnológica en exactamente 3 oraciones.'
LOG="$HOME/demo1_resultados_$(date +%Y%m%d).log"

# ⚠️ CONFIGURAR ANTES DEL ENSAYO: la IP de tu router
GATEWAY="192.168.1.1"

verde()  { echo -e "\e[32m✓ $1\e[0m"; }
rojo()   { echo -e "\e[31m✗ $1\e[0m"; }
titulo() { echo -e "\n\e[1;36m== $1 ==\e[0m"; }

case "$1" in

check)
    titulo "VERIFICACIÓN PRE-DEMO"

    titulo "1. Modelos descargados"
    for m in "$MODELO_GRANDE" "$MODELO_CHICO"; do
        if ollama list | grep -q "${m%%:*}"; then verde "$m presente"
        else rojo "$m FALTA -> ollama pull $m"; fi
    done

    titulo "2. Servicio Ollama"
    if systemctl is-active --quiet ollama; then verde "servicio activo"
    else rojo "servicio caído -> systemctl start ollama"; fi
    if systemctl cat ollama 2>/dev/null | grep -q "OLLAMA_KEEP_ALIVE"; then
        verde "KEEP_ALIVE configurado (el modelo no se descarga entre demos)"
    else rojo "falta OLLAMA_KEEP_ALIVE=30m -> systemctl edit ollama"; fi

    titulo "3. Modelo cargado en RAM"
    if ollama ps | grep -q "${MODELO_GRANDE%%:*}"; then
        verde "modelo caliente en RAM, respuesta inmediata"
    else rojo "modelo frío -> correr: ./demo1.sh calentar (tarda ~60s la 1ra vez)"; fi

    titulo "4. Memoria disponible"
    free -h | awk 'NR==2 {print "   RAM libre: " $7 " de " $2}'
    LIBRE=$(free -g | awk 'NR==2 {print $7}')
    if [ "$LIBRE" -ge 6 ]; then verde "suficiente para el 8B + contexto"
    else rojo "poca RAM libre: cerrar otros servicios/VMs del host"; fi

    titulo "5. Red del lab"
    IP=$(hostname -I | awk '{print $1}')
    echo "   IP del contenedor: $IP"
    echo "   Open WebUI: http://$IP:8080  <- probar desde el celular AHORA"
    if ip route | grep -q default; then verde "gateway presente (internet OK para arrancar)"
    else rojo "SIN gateway: ¿quedó aislado de un ensayo? -> ./demo1.sh restaurar"; fi

    titulo "6. Gateway configurado en este script"
    echo "   GATEWAY=$GATEWAY"
    ping -c1 -W2 "$GATEWAY" >/dev/null 2>&1 && verde "router responde" \
        || rojo "el router NO responde: editar la variable GATEWAY en este script"
    ;;

calentar)
    titulo "CALENTANDO MODELO (cargándolo a RAM)"
    ollama run "$MODELO_GRANDE" "Respondé solo: listo" --verbose 2>&1 | tail -5
    verde "Modelo en RAM. Verificar con: ollama ps"
    ;;

bench)
    titulo "BENCHMARK -> guardando en $LOG"
    {
      echo "===== $(date '+%F %T') ====="
      echo "--- Velocidad RAM configurada ---"
      dmidecode -t memory 2>/dev/null | grep "Configured Memory Speed" | head -2
      for m in "$MODELO_GRANDE" "$MODELO_CHICO"; do
        echo ""
        echo "--- Modelo: $m ---"
        ollama run "$m" "$PROMPT" --verbose 2>&1 | grep -E "eval count|eval rate|load duration|total duration"
      done
    } | tee -a "$LOG"
    titulo "Anotá el 'eval rate' de cada modelo: son TUS números para las slides 10 y 15"
    ;;

aislar)
    titulo "AISLANDO EL CONTENEDOR DE INTERNET"
    ip route del default 2>/dev/null && verde "gateway eliminado" \
        || rojo "no había gateway (¿ya estaba aislado?)"
    echo "   La red LOCAL sigue funcionando: el celular puede seguir chateando."
    echo "   Para demostrarlo en cámara: ./demo1.sh probar"
    ;;

probar)
    titulo "PRUEBA EN VIVO: ¿hay internet?"
    echo "\$ ping -c 3 8.8.8.8"
    ping -c 3 -W 2 8.8.8.8 && rojo "OJO: hay internet, la demo del corte no va a impresionar" \
        || verde "SIN INTERNET confirmado. Ahora preguntale algo al chatbot 😎"
    ;;

restaurar)
    titulo "RESTAURANDO INTERNET"
    ip route add default via "$GATEWAY" 2>/dev/null && verde "gateway restaurado via $GATEWAY" \
        || rojo "no se pudo (¿ya existía la ruta? ¿GATEWAY correcto?)"
    ping -c 2 -W 2 8.8.8.8 >/dev/null 2>&1 && verde "internet confirmado" \
        || rojo "sigue sin internet: verificar la variable GATEWAY"
    ;;

*)
    echo "Uso: $0 {check|calentar|bench|aislar|probar|restaurar}"
    ;;
esac
