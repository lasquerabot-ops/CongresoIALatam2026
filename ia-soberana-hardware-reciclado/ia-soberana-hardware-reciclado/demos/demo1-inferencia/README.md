# Demo 1 · El chatbot soberano, midiendo tokens

Demostrar inferencia local en vivo: correr un LLM en tu hardware, medir su
velocidad real, y probar que funciona **sin internet**.

## Qué muestra

1. **Benchmark en crudo** — el modelo generando, con las métricas de tokens/s
2. **Contraste de modelos** — el 8B (lento, completo) vs el 3B (rápido, liviano)
3. **La interfaz linda** — Open WebUI, un ChatGPT que corre en tu fierro
4. **El clímax** — cortar internet y ver que el chatbot sigue respondiendo

## Archivos

- **`demo1.sh`** — script con subcomandos para toda la demo
- **`RUNBOOK.md`** — guion cronometrado beat por beat + plan B

## Uso rápido

```bash
chmod +x demo1.sh

# Antes de la demo (verificación):
./demo1.sh check

# Calentar el modelo (evita silencios):
./demo1.sh calentar

# El benchmark (guarda resultados en log):
./demo1.sh bench

# El corte de internet (¡solo del LXC!):
./demo1.sh aislar
./demo1.sh probar        # muestra el ping fallando
./demo1.sh restaurar     # devuelve el gateway
```

> ⚠️ **Editá la variable `GATEWAY`** en `demo1.sh` con la IP de tu router antes
> de usar el corte de internet.

## Números de referencia (Ryzen 5 3400G)

| Modelo | eval rate |
|---|---|
| Llama 3.1 8B | ~6 tok/s |
| Llama 3.2 3B | ~13.6 tok/s |

Ver el [RUNBOOK](RUNBOOK.md) para el guion completo.
