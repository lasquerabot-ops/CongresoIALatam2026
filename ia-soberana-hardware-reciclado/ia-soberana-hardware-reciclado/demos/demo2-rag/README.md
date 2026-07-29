# Demo 2 · RAG mata la alucinación

Demostrar cómo un modelo local pasa de **inventar** (alucinar) a **responder con
datos exactos** cuando le das un documento vía RAG — todo local, sin que los
datos salgan de tu red.

## Qué muestra

1. **La alucinación** — sin el documento, el modelo inventa un artículo y un dato
2. **El RAG** — con el documento cargado, cita el dato textual y correcto
3. **La soberanía** — todo el pipeline corre local: ideal para datos sensibles

## El documento-trampa

`protocolo_judicial.pdf` es un protocolo judicial **ficticio** (Poder Judicial de
Jujuy, Protocolo PDDJ-2026/047) con datos ultra-específicos inventados:

- Responsable: **Ing. Mariana Belén Quispe, Legajo T-8842**
- Formulario de supresión: **F-233/C**
- Plazos: 5 / 8 / 15 años según nivel de sensibilidad

Como los datos son inventados, el modelo **no puede conocerlos** → alucina
garantizado sin RAG, y acierta con RAG. Contraste infalible.

## Dos caminos

### Camino A · Open WebUI (fácil, recomendado)

No requiere nada extra. Open WebUI trae RAG integrado:

1. Workspace → Knowledge → crear base "Protocolo Judicial" → subir el PDF
2. **Sin el documento**, preguntá quién suprime los datos → alucina
3. **Con el documento** (escribí `#`, seleccioná la base), misma pregunta → acierta

Guion completo en [GUION.md](GUION.md).

### Camino B · Pipeline propio con Qdrant (pro)

Para mostrar el RAG "por dentro" (chunking por artículo, embeddings, retrieval
visible):

```bash
chmod +x demo2.sh
./demo2.sh instalar          # Qdrant + modelo de embeddings
python3 rag_ley.py ingestar  # trocea e indexa el documento

# La alucinación:
python3 rag_ley.py preguntar --sin-rag "¿Quién suprime los datos?"

# La verdad con RAG:
python3 rag_ley.py preguntar --con-rag "¿Quién suprime los datos?"
```

El script `rag_ley.py` está pensado para la ley 25.326, pero el chunking por
artículo sirve para cualquier normativa. Es legible a propósito: mostralo en
pantalla como material didáctico.

## Preguntas-trampa

| Pregunta | Respuesta correcta (Art.) |
|---|---|
| ¿Quién ejecuta la supresión? | Ing. Quispe, legajo T-8842, form. F-233/C (Art. 9) |
| ¿Cuánto se conservan datos de Nivel C? | 15 años (Art. 7) |
| ¿Plazo para notificar un incidente? | 72 horas, canal ValijaSegura (Art. 15) |

Ver [GUION.md](GUION.md) para el paso a paso completo.
