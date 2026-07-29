# 🧠 IA Soberana con Hardware Reciclado

> **Mi lab casero para Dev IA** — Taller del Congreso IA-LATAM 2026
>
> ¿Es posible correr Inteligencia Artificial en la PC que tu oficina dio de
> baja el año pasado? Spoiler: **sí**. Y este repo te muestra cómo, paso a paso.

![Estado](https://img.shields.io/badge/estado-funcionando-brightgreen)
![Hardware](https://img.shields.io/badge/hardware-reciclado-orange)
![Licencia](https://img.shields.io/badge/licencia-MIT-blue)

---

## 🎯 De qué se trata

Este repositorio documenta cómo montar un laboratorio de IA **100% soberano**
—donde el modelo corre en tu propio hardware, con tus datos, sin depender de
APIs extranjeras— usando equipos reciclados y software libre.

Todo lo que hay acá fue **medido en fierro real**: un Ryzen 5 3400G sin GPU
dedicada, virtualizado con Proxmox. Sin GPUs de 2.000 dólares, sin nube, sin
suscripciones.

### Lo que vas a encontrar

- 📚 **Base teórica** explicada para gente de infraestructura (analogías de
  sysadmin, no de paper)
- 🛠️ **Comandos concretos** para montar todo desde cero
- 🧪 **Dos demos reproducibles**: chatbot local + RAG que no alucina
- 📊 **Benchmarks reales** con la fórmula para calcular el rendimiento de TU hardware

---

## 🖥️ El hardware del lab

| Equipo | Rol | Qué corre |
|---|---|---|
| Ryzen 5 3400G · 16 GB · Proxmox | Servidor de inferencia + RAG | Ollama · Open WebUI · modelos 3B-8B |
| APU A4 · 8 GB (2013) | Nodo edge (opcional) | Modelos 1B · Whisper |
| Core Duo · 4 GB (sin AVX) | Monitoreo (opcional) | Grafana |

> **Requisito mínimo real:** 8 GB de RAM y un CPU con **AVX2** (cualquier cosa
> de los últimos ~10 años). Con eso ya corrés un modelo de 3B decente.

---

## 🚀 Inicio rápido

```bash
# 1. Instalar Ollama
curl -fsSL https://ollama.com/install.sh | sh

# 2. Bajar un modelo (elegí según tu RAM)
ollama pull llama3.2:3b      # liviano, rápido (~2 GB)
ollama pull llama3.1:8b      # más calidad (~4.9 GB)

# 3. Probar + medir tu velocidad
ollama run llama3.1:8b --verbose "Explicá qué es la soberanía tecnológica en 3 oraciones"

# 4. Interfaz web tipo ChatGPT (requiere Docker)
docker run -d --network host \
  -e OLLAMA_BASE_URL=http://127.0.0.1:11434 \
  -v open-webui:/app/backend/data \
  --name open-webui --restart always \
  ghcr.io/open-webui/open-webui:main
# Abrí http://IP-DE-TU-MAQUINA:8080
```

Guía completa en [`docs/02-instalacion.md`](docs/02-instalacion.md).

---

## 📊 Benchmarks reales (Ryzen 5 3400G, sin GPU)

| Modelo | Tamaño | Velocidad | Techo teórico |
|---|---|---|---|
| Llama 3.1 8B (Q4) | 4.9 GB | **6.05 tok/s** | 7.8 tok/s (78%) |
| Llama 3.2 3B (Q4) | 2.0 GB | **13.60 tok/s** | ~19 tok/s |

**La fórmula que lo predice todo:**

```
tokens/segundo (techo) = ancho de banda de RAM ÷ tamaño del modelo
```

Con DDR4-2400 dual channel (38.4 GB/s) ÷ 4.9 GB = 7.8 tok/s de máximo físico.
Medimos 6.05 = el 78% del techo. **La física funciona.**

> 💡 **Anécdota real:** la VM arrancó corriendo a **0.45 tok/s** porque estaba
> configurada con CPU `kvm64` (sin AVX2) y solo 2 núcleos. Cambiando a CPU `host`
> y 4 núcleos saltó a **6 tok/s — 13× más rápido, sin gastar un peso.**
> Ver [`docs/05-optimizacion.md`](docs/05-optimizacion.md).

---

## 📂 Estructura del repo

```
.
├── docs/                      # Base teórica y guías paso a paso
│   ├── 01-conceptos.md        # Tokens, inferencia, RAG, cuantización...
│   ├── 02-instalacion.md      # Proxmox, Ollama, Open WebUI desde cero
│   ├── 03-inferencia-memory-bound.md  # La física detrás de los tokens/s
│   ├── 04-rag-explicado.md    # Cómo funciona RAG por dentro
│   ├── 05-optimizacion.md     # Exprimir el fierro (BIOS, vCPU, RAM)
│   └── 06-glosario.md         # Chuleta de términos
├── scripts/                   # Utilidades de terminal
│   ├── benchmark.sh           # Mide tu velocidad de inferencia
│   ├── setup-ollama.sh        # Instala y configura Ollama
│   └── diagnostico.sh         # Chequea RAM, CPU, dual channel
├── demos/
│   ├── demo1-inferencia/      # Chatbot soberano + corte de internet
│   └── demo2-rag/             # RAG que mata la alucinación
├── slides/                    # Material de la ponencia
└── assets/                    # Imágenes y recursos
```

---

## 🧭 Por dónde empezar

1. **¿Nuevo en el tema?** Leé [`docs/01-conceptos.md`](docs/01-conceptos.md)
2. **¿Querés montarlo ya?** Seguí [`docs/02-instalacion.md`](docs/02-instalacion.md)
3. **¿Querés entender por qué tu CPU va lento?** [`docs/03-inferencia-memory-bound.md`](docs/03-inferencia-memory-bound.md)
4. **¿Querés reproducir las demos?** Andá a [`demos/`](demos/)

---

## 🤝 Espíritu del proyecto

> *"Ellos entrenan los modelos; nosotros los ponemos a trabajar.
> Cada fierro viejo es un nodo de soberanía esperando su rol."*

Este material nació para la comunidad de IA de Latinoamérica, donde el hardware
importado es caro y los datos sensibles no siempre pueden salir del país. La IA
soberana no es un lujo: es una necesidad práctica, legal y económica.

Compartí, replicá, mejorá. **Pull requests bienvenidos.**

---

## 📄 Licencia

MIT — usá esto como quieras. Ver [`LICENSE`](LICENSE).

## 🙏 Créditos

Taller presentado en el **Congreso IA-LATAM 2026**.
Documentación técnica desarrollada con hardware reciclado y mucho mate. 🧉
