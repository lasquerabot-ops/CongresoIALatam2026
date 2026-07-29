# 06 · Glosario (chuleta rápida)

Una frase por término, para consulta rápida.

| Término | En una frase |
|---|---|
| **Parámetros** | Los pesos numéricos del modelo; su "tamaño de cerebro" (ej: 8B = 8 mil millones). |
| **Inferencia** | Ejecutar el modelo ya entrenado; leer pesos de RAM, no modificarlos. |
| **Entrenamiento** | Crear los pesos; cuesta millones y semanas de GPU. No se hace en casa. |
| **Token** | Unidad mínima de texto (~¾ de palabra); todo se mide en tokens. |
| **Tokenización** | Convertir texto a tokens según el vocabulario del modelo. |
| **Contexto** | La "RAM" del modelo: lo único que ve en cada momento. |
| **Ventana de contexto** | Máximo de tokens que el modelo tiene presentes a la vez (ej: 4K, 128K). |
| **KV cache** | Caché de atención sobre tokens previos; crece con el contexto (~0,5 MB/token en un 8B). |
| **Temperatura** | Perilla de aleatoriedad al elegir el próximo token (0 = determinista). |
| **Alucinación** | Texto probable pero falso; consecuencia del diseño, no un bug. |
| **Embedding** | Vector numérico que captura el significado de un texto. |
| **Base vectorial** | Motor que responde "dame los K vectores más cercanos" en milisegundos (Qdrant, ChromaDB). |
| **RAG** | Buscar tus documentos relevantes e inyectarlos en el contexto antes de responder. |
| **Chunking** | Trocear documentos en fragmentos (300-500 tokens) con overlap. |
| **Cuantización** | Compresión con pérdida de los pesos (el JPEG de los modelos). |
| **GGUF** | Formato de archivo estándar para inferencia en CPU (llama.cpp / Ollama). |
| **Q4_K_M** | Nivel de cuantización estándar: ~97% de calidad, un tercio del tamaño. |
| **FP16** | Precisión original de entrenamiento (16 bits por parámetro). |
| **LoRA** | Fine-tuning barato: adaptadores pequeños sobre un modelo congelado. |
| **QLoRA** | LoRA sobre el modelo cuantizado a 4 bits; entra en GPUs de 8-12 GB. |
| **Fine-tuning** | Reentrenar parcialmente para cambiar comportamiento/estilo (distinto de RAG). |
| **Memory-bound** | Limitado por ancho de banda de RAM, no por cómputo; la ley física de la inferencia. |
| **Compute-bound** | Limitado por el CPU/GPU; es el caso del procesamiento del prompt (paralelo). |
| **prompt eval rate** | Velocidad de procesar tu pregunta (rápida, paralela). |
| **eval rate** | Velocidad de generar la respuesta (secuencial, memory-bound); el número estrella. |
| **load duration** | Tiempo de cargar el modelo del disco a la RAM (el "silencio inicial"). |
| **AVX2** | Instrucciones del CPU que Ollama necesita; sin ellas corre lentísimo. |
| **Ancho de banda de RAM** | GB/s que el CPU puede leer de memoria; define tu techo de tokens/s. |
| **Dual channel** | Dos módulos de RAM en paralelo = doble ancho de banda. |
| **Pesos abiertos** | Modelos cuyo binario podés descargar y correr localmente (Llama, Qwen, Mistral). |
| **Soberanía de datos** | El modelo corre en TU fierro, con TUS datos, sin que nada salga de tu red. |

---

Volver al [índice](../README.md)
