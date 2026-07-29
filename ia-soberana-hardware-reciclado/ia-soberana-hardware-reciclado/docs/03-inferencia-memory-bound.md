# 03 · Inferencia memory-bound: la física detrás de tus tokens/s

Este es el concepto que explica TODO: por qué las GPUs dominan, por qué la
cuantización acelera, por qué tu CPU va "lento" y por qué eso está bien.

## El ciclo fundamental

Para generar UN token, el modelo hace un forward pass completo: multiplica el
estado actual por **todas** las matrices de pesos. No hay forma de saltearse
pesos: los 8 mil millones de parámetros participan en cada token.

Esto significa que por cada token, el procesador **lee el modelo completo desde
la RAM**:

```
Token 1  ->  leer 4,9 GB de RAM
Token 2  ->  leer 4,9 GB de RAM
Token 3  ->  leer 4,9 GB de RAM
...
```

La caché L3 (unos MB) no ayuda: el modelo es mil veces más grande. Cada pasada
es un streaming completo desde DRAM.

## La fórmula servilleta

```
tokens/segundo (techo) = ancho de banda de RAM ÷ tamaño del modelo
```

Ejemplo real (Ryzen 5 3400G):
- DDR4-2400 dual channel: 2400 MT/s × 8 bytes × 2 canales = **38,4 GB/s**
- Modelo Llama 8B Q4: **4,9 GB**

```
38,4 GB/s ÷ 4,9 GB = 7,8 tokens/segundo (máximo físico)
```

En la práctica se mide el 70-80% de eso por overhead. **Medición real: 6,05
tok/s = 78% del techo.** La física funciona.

Consecuencias que se deducen de la fórmula:
- Modelo en Q8 (8,5 GB) → techo de 4,5 tok/s (más bytes = más lento)
- Modelo 3B Q4 (2 GB) → techo de ~19 tok/s (por eso los chicos vuelan)

## La tabla que explica el mercado de hardware IA

| Hardware | Ancho de banda | Techo con 8B Q4 |
|---|---|---|
| DDR4-2400 dual channel | 38 GB/s | ~8 tok/s |
| DDR5-6000 dual channel | 96 GB/s | ~19 tok/s |
| Tesla P40 (2016, usada) | 346 GB/s | ~70 tok/s |
| RTX 3090 (usada) | 936 GB/s | ~190 tok/s |
| Mac M2 Ultra | 800 GB/s | ~163 tok/s |

> **Iluminación:** una GPU de 2016 descartada de datacenter le gana 9× a un CPU
> moderno — no por sus núcleos, sino por su memoria GDDR5. Por eso "hardware
> reciclado" no es consuelo de pobre: las GPUs viejas de servidor tienen ancho
> de banda que la RAM de escritorio actual todavía no alcanza. También explica
> los Mac: su "unified memory" es RAM con ancho de banda de GPU.

## Prompt processing vs. generación

Con `--verbose` verás DOS métricas:

```
prompt eval rate:  14 tokens/s   <- procesar tu pregunta
eval rate:          6 tokens/s   <- generar la respuesta
```

¿Por qué procesar el prompt es más rápido? Porque los tokens del prompt **ya
existen todos** → se procesan en paralelo, en batch → es *compute-bound* (limitado
por CPU, que sobra). La generación es secuencial: no podés calcular el token 50
sin el 49. Un token a la vez, una lectura completa del modelo a la vez →
*memory-bound*.

**Consecuencia práctica:** un prompt largo (pegar 2 páginas) tarda en "arrancar"
pero no afecta la velocidad de generación.

## El KV cache

Para la atención sobre el contexto, el modelo cachea valores intermedios de cada
token previo. Cuesta RAM: ~0,5 MB por token en un 8B.

```
Contexto  4K  ->  ~2 GB de KV cache
Contexto 16K  ->  ~8 GB
Contexto 128K ->  ~64 GB
```

Por eso Ollama limita el contexto por defecto y las conversaciones largas se
ponen lentas. Se puede cuantizar el KV cache (`OLLAMA_KV_CACHE_TYPE=q8_0`) para
reducirlo a la mitad casi sin pérdida.

## Resumen

> La inferencia es un problema de **mover bytes, no de calcular**. El CPU pasa la
> mayoría del tiempo esperando a la RAM. Todo lo demás —cuantización, GPUs, dual
> channel, Macs, modelos chicos— son estrategias para el mismo cuello de botella:
> bytes por segundo entre la memoria y el procesador.

---

Siguiente: [04 · RAG explicado](04-rag-explicado.md)
