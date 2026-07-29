# 02 · Instalación desde cero

Guía completa para montar el lab: Proxmox → VM → Ollama → Open WebUI.
Si ya tenés una VM o servidor Linux, saltá directo al paso 2.

---

## Paso 0 · La VM en Proxmox (opcional pero recomendado)

Si usás Proxmox, creá una VM con recursos generosos. **Dos parámetros son
críticos** (aprendidos a los golpes, ver [05-optimizacion.md](05-optimizacion.md)):

```bash
# Desde el shell del host Proxmox. Reemplazá <VMID>.
qm set <VMID> --cores 4          # núcleos físicos, no la mitad
qm set <VMID> --cpu host         # CRÍTICO: expone AVX2 a la VM
qm set <VMID> --memory 16384     # RAM holgada (16 GB)
```

> ⚠️ **El error que cuesta el 90% del rendimiento:** si el CPU de la VM queda en
> `kvm64` (el default viejo), la VM **no ve las instrucciones AVX2** y Ollama
> corre en modo lentísimo de compatibilidad. Siempre `cpu: host`.

Verificá dentro de la VM:
```bash
nproc                                    # debe mostrar 4
grep -o avx2 /proc/cpuinfo | head -1     # debe mostrar "avx2"
free -h                                   # confirma la RAM
```

---

## Paso 1 · Instalar Ollama

Ollama es el motor que corre los modelos. Una línea:

```bash
curl -fsSL https://ollama.com/install.sh | sh
```

### Configuración importante del servicio

Por defecto Ollama solo escucha en localhost y descarga el modelo de RAM entre
consultas. Ajustá:

```bash
systemctl edit ollama
```

Agregá en el bloque de override:

```ini
[Service]
Environment="OLLAMA_HOST=0.0.0.0:11434"        # escuchar en toda la red (para Open WebUI y otros equipos)
Environment="OLLAMA_KEEP_ALIVE=30m"            # mantener el modelo caliente en RAM (evita recargas)
Environment="OLLAMA_MAX_LOADED_MODELS=1"       # cuántos modelos calientes a la vez (subí a 2 si tenés RAM)
```

Aplicá:
```bash
systemctl daemon-reload
systemctl restart ollama
systemctl show ollama | grep -i environment   # verificar
```

> 💡 **Sobre MAX_LOADED_MODELS:** cada modelo caliente ocupa su tamaño en RAM.
> Con 12 GB dejalo en 1. Con 16+ GB podés poner 2 para saltar entre modelos sin
> recargas. Si se te llena la RAM y va a swap, la inferencia se desploma
> (es memory-bound).

---

## Paso 2 · Descargar modelos

```bash
ollama pull llama3.2:3b      # ~2 GB · rápido, para arrancar
ollama pull llama3.1:8b      # ~4.9 GB · más calidad
ollama pull qwen2.5:7b       # ~4.7 GB · excelente en español
ollama list                  # tu inventario
```

Los modelos se guardan en `/usr/share/ollama/.ollama/models` (como root) usando
un sistema de blobs con hash. No los ordenes a mano; usá `ollama list`.

### Primer benchmark

```bash
ollama run llama3.1:8b --verbose "Explicá qué es la soberanía tecnológica en 3 oraciones"
```

Al final, dos métricas clave:
- `prompt eval rate` → velocidad de procesar tu pregunta (rápida, paralela)
- `eval rate` → velocidad de generar la respuesta (tu número estrella)

Ver [03-inferencia-memory-bound.md](03-inferencia-memory-bound.md) para entender
qué esperar según tu hardware.

---

## Paso 3 · Open WebUI (interfaz tipo ChatGPT)

Requiere Docker. Si no lo tenés:

```bash
apt install -y ca-certificates curl gnupg
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/debian/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/debian bookworm stable" > /etc/apt/sources.list.d/docker.list
apt update && apt install -y docker-ce docker-ce-cli containerd.io
```

Levantá Open WebUI conectado a tu Ollama:

```bash
docker run -d \
  --network host \
  -e OLLAMA_BASE_URL=http://127.0.0.1:11434 \
  -v open-webui:/app/backend/data \
  --name open-webui \
  --restart always \
  ghcr.io/open-webui/open-webui:main
```

Verificá:
```bash
docker ps      # open-webui debe decir "Up ... (healthy)"
hostname -I    # anotá la IP de tu máquina
```

Abrí en el navegador: `http://IP-DE-TU-MAQUINA:8080`

1. Creá la cuenta de admin (queda **local**, no sale nada a internet)
2. Elegí un modelo en el selector de arriba
3. ¡Chateá! Tu ChatGPT soberano está andando 🎉

> **Tip para demos:** hacé preguntas directas ("¿qué es X?"), no órdenes de rol
> ("actuá como..."). Los modelos base a veces se resisten a las órdenes de rol.

---

Siguiente: [03 · Inferencia memory-bound](03-inferencia-memory-bound.md) ·
[05 · Optimización](05-optimizacion.md)
