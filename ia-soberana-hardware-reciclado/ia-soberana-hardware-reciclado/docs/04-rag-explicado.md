# 04 · RAG por dentro: anatomía del pipeline

RAG es ingeniería para meter en la ventana de contexto (limitada) exactamente
los tokens correctos. No podés meter 500 PDFs en 4K tokens; RAG elige los 3
párrafos que importan para cada pregunta.

## Fase 1 · Ingesta (el ETL del conocimiento)

Pasa una vez, offline, cuando cargás los documentos.

### 1. Extracción y limpieza
PDFs → texto plano. Acá muere el 50% de los proyectos RAG reales: PDFs escaneados
sin OCR, tablas que se destruyen, headers/footers que ensucian. Garbage in =
garbage out.

### 2. Chunking (troceado)
El documento se parte en fragmentos. La decisión más importante y menos glamorosa:

- **Chunks chicos (100-200 tokens):** búsqueda precisa, pero fragmentos sin
  contexto.
- **Chunks grandes (800-1000 tokens):** contexto rico, pero búsqueda difusa.
- **Sweet spot:** 300-500 tokens con **overlap** del 10-15% entre chunks.

> **Refinamiento clave:** respetar la estructura (no cortar a mitad de párrafo)
> y **anteponer metadata a cada chunk**: `[Manual v8, Cap 3] El comando...`. Ese
> prefijo viaja con el chunk hasta el prompt y le da al LLM el contexto que el
> troceado destruyó. (En el demo de la ley, troceamos POR ARTÍCULO.)

### 3. Embedding de cada chunk
Cada fragmento pasa por el modelo de embeddings → vector de N dimensiones. Para
español, usá un modelo multilingüe decente (**bge-m3**, multilingual-e5) — importa
tanto como el LLM.

### 4. Indexación
Vectores + texto + metadata van a la base vectorial (Qdrant, ChromaDB). Con
pocos miles de chunks la búsqueda es fuerza bruta y tarda milisegundos igual.

## Fase 2 · Consulta (el request path)

Pasa en cada pregunta, en tiempo real:

```
Pregunta del usuario
   |  (modelo de embeddings, ~50 ms)
   v
Vector de la pregunta
   |  (similitud coseno en la base vectorial, ~10 ms)
   v
Top-K chunks más cercanos (K = 3 a 5)
   |  (armado del prompt)
   v
  SYSTEM: Respondé usando SOLO el contexto. Si no está, decilo.
  CONTEXTO: [chunk 1] [chunk 2] [chunk 3]
  PREGUNTA: ...
   |  (inferencia — acá se van los segundos)
   v
Respuesta fundamentada
```

El system prompt "respondé SOLO con el contexto" es el freno anti-alucinación.
Convierte al LLM de "opinador" en "lector comprensivo".

## Analogía de arquitectura

| Componente RAG | Equivalente infra |
|---|---|
| Documentos fuente | Datos crudos |
| Chunking + embeddings | ETL |
| Base vectorial | Índice / motor de búsqueda |
| Retrieval top-K | Query al índice |
| Armado de prompt | Middleware que enriquece el request |
| LLM | Motor de renderizado stateless |

> El LLM es el componente *menos* importante del pipeline. Un RAG con retrieval
> excelente y un modelo mediocre le gana a un retrieval malo con GPT-4. **La
> calidad de un RAG se define en la búsqueda, no en la generación.**

## Dónde falla RAG (para no llevarse sorpresas)

1. **Síntesis global:** "¿el tema principal de estos 200 documentos?" — RAG
   recupera fragmentos puntuales, no lee todo.
2. **Vocabulario desalineado:** si preguntás con jerga que no está en los
   documentos, la similitud falla. Mitigación: **búsqueda híbrida** (vectorial +
   keyword/BM25).
3. **Lost in the middle:** los LLMs prestan menos atención al medio del contexto.
   Por eso K=3-5, no K=20.
4. **Datos que cambian:** RAG responde con lo indexado; si el documento cambió,
   hay que re-ingestar (invalidación de caché).

## En la práctica: Open WebUI trae RAG integrado

No necesitás montar Qdrant para empezar. Open WebUI hace chunking + embeddings +
retrieval solo:

1. Workspace → Knowledge → crear base → subir PDF
2. En el chat, escribí `#`, seleccioná la base
3. Preguntá — responde citando el documento

Para la versión "pro" con Qdrant + pipeline propio, ver
[`demos/demo2-rag/`](../demos/demo2-rag/).

---

Siguiente: [05 · Optimización](05-optimizacion.md)
