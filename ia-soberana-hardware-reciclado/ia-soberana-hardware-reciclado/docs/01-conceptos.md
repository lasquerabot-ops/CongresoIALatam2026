# 01 · Conceptos base (para gente de infraestructura)

Casi todos estos conceptos tienen un análogo directo en el mundo de servidores.
Esta guía usa esas analogías para que no memorices definiciones, sino que las
entiendas.

## El modelo (LLM) y sus parámetros

Un LLM (Large Language Model) es, en esencia, un archivo gigante de números.
Cuando decimos "Llama 3.1 8B", los **8B son 8 mil millones de parámetros**: los
pesos de la red neuronal, ajustados durante el entrenamiento. Es una base de
datos estadística comprimida del lenguaje: no guarda textos, guarda las
relaciones probabilísticas entre palabras.

> **Analogía sysadmin:** el modelo es un binario compilado. No podés leerlo ni
> modificarlo directamente; solo ejecutarlo. Por eso los modelos con **pesos
> abiertos** (Llama, Qwen, Mistral) son la base de la soberanía: el binario es
> tuyo, corre en tu fierro, nadie te lo puede revocar.

## Entrenamiento vs. Inferencia

- **Entrenamiento:** crear los parámetros. Requiere clusters de GPUs durante
  semanas y costos millonarios. Nunca lo hacés en casa.
- **Inferencia:** *usar* el modelo ya entrenado. Le das texto, produce texto.
  Es lo que hace tu Ryzen con Ollama. Los pesos no cambian: el modelo no
  "aprende" de tus conversaciones.

> **Analogía:** entrenar es compilar; inferir es ejecutar en producción. Tu lab
> es un entorno de ejecución, no de compilación.

## Tokens

El modelo no procesa palabras ni caracteres: procesa **tokens**, fragmentos de
texto de longitud variable. Regla práctica: **1 token ≈ 0,75 palabras en
inglés**, algo menos en español (los tokenizadores están optimizados para
inglés, así que el español "gasta" 20-30% más tokens).

Todo se mide en tokens: la velocidad (tokens/segundo), el costo de las APIs
(dólares por millón de tokens) y la memoria de la conversación.

## Ventana de contexto y KV cache

La **ventana de contexto** es la cantidad máxima de tokens que el modelo "tiene
presente" a la vez: tu pregunta + la conversación + los documentos + su
respuesta en curso.

> **Analogía:** es la RAM del proceso. Lo que está en contexto, el modelo lo ve;
> lo que quedó afuera, no existe. El modelo **no tiene memoria entre sesiones**:
> cada conversación arranca de cero.

El contexto consume RAM extra en el **KV cache** (~0,5 MB por token en un 8B).
Por eso conversaciones largas se ponen lentas: el KV cache crece y compite por
ancho de banda.

## Temperatura y alucinaciones

El modelo genera texto prediciendo el **próximo token** una y otra vez, eligiendo
de una distribución de probabilidad.

- **Temperatura:** perilla de aleatoriedad. 0 = siempre el más probable
  (determinista, ideal para tareas técnicas). Alta (0.8-1.2) = más variado y
  "creativo", más riesgo de disparates.
- **Alucinación:** texto plausible pero falso. No es un bug: el modelo optimiza
  *probabilidad lingüística*, no *verdad*. Si le preguntás por una ley que no
  conoce bien, inventa el texto más probable que parezca esa ley. **No sabe que
  no sabe.** Esta es la motivación de RAG.

## Embeddings

Un **embedding** es un texto representado como vector numérico (384-1024
dimensiones) donde **la cercanía geométrica captura similitud semántica**.
"Falla el disco" y "el HDD no responde" quedan cerca aunque no compartan
palabras.

> **Analogía:** es un grep conceptual — búsqueda por significado en vez de por
> coincidencia de strings.

## RAG (Retrieval-Augmented Generation)

Resuelve que el modelo no conoce TUS datos y alucina. La solución no es
reentrenar (caro), sino **inyectar la información relevante en el contexto justo
antes de preguntar**:

1. **Ingesta (una vez):** tus documentos → fragmentos (chunks) → embeddings →
   base vectorial.
2. **Consulta (cada pregunta):** la pregunta → embedding → se buscan los chunks
   más cercanos → se pegan en el prompt → el modelo responde citando ese material.

> **Analogía:** le pasaste los apuntes antes del examen. El modelo es stateless;
> RAG le monta un volumen de datos externo.

Es la **killer app de la IA soberana**: tus documentos sensibles nunca salen de
tu red. Ver [`04-rag-explicado.md`](04-rag-explicado.md).

## Cuantización

Los parámetros se entrenan en 16 bits (FP16): 8B × 2 bytes = 16 GB. Inviable en
hardware modesto. La **cuantización** reduce la precisión (a 8, 5 o 4 bits),
achicando el modelo a cambio de una pizca de calidad.

`llama3.1:8b` en Ollama es en realidad **Q4_K_M**: ~4,5 bits por parámetro →
~4,9 GB. **GGUF** es el formato de archivo; Q4/Q5/Q8 son niveles de precisión.

> **Analogía:** es el JPEG de los modelos. Q8 = calidad 95 (indistinguible),
> Q4 = calidad 80 (excelente para casi todo). Doble beneficio: entra en tu RAM
> Y se lee más rápido → más tokens/segundo.

## Fine-tuning, LoRA y QLoRA

- **Fine-tuning:** reentrenar parcialmente un modelo para especializarlo (jerga,
  formato, idioma). A diferencia de RAG (que inyecta *información*), modifica
  *comportamiento*.
- **LoRA:** en vez de tocar los 8B parámetros, congela el modelo y entrena un
  "adaptador" pequeño (~50-200 MB). Como un overlay filesystem.
- **QLoRA:** lo mismo pero sobre el modelo cuantizado a 4 bits → ~8-12 GB de
  VRAM. La técnica que popularizó el fine-tuning casero.

> **¿RAG o fine-tuning?** Si el problema es *conocimiento* (datos que faltan) →
> RAG. Si es *comportamiento* (formato, estilo, idioma) → fine-tuning. A veces,
> ambos.

---

Siguiente: [02 · Instalación](02-instalacion.md) ·
[Glosario completo](06-glosario.md)
