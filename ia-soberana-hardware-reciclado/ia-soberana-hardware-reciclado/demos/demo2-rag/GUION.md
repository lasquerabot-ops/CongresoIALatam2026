# GUION · DEMO 2 — "Matar la alucinación con RAG"
**Documento: `protocolo_judicial.pdf` (Protocolo PDDJ-2026/047, ficticio)**
**Duración: 5 minutos · Slide 13 del deck**

---

## POR QUÉ ESTE DOCUMENTO ES INFALIBLE

Todos los datos son inventados y ultra-específicos: números de formulario
(F-233/C), un legajo (T-8842), una responsable (Ing. Mariana Belén Quispe),
plazos concretos (5/8/15 años), sistemas (SIGEJ-Norte v4.2). El modelo pelado
**no puede saber nada de esto** → alucina garantizado. Con RAG, lee el PDF y
responde exacto. Contraste perfecto, cero sorpresas.

---

## PREPARACIÓN (5 min, en Open WebUI)

1. Abrí Open WebUI en el navegador.
2. Menú lateral → **Workspace** → **Knowledge** (o "Documentos" / "Conocimiento").
3. **Create a Knowledge Base** → nombre: `Protocolo Judicial`.
4. Subí `protocolo_judicial.pdf`. Open WebUI hace el chunking y los embeddings
   solo (puede tardar unos segundos — está vectorizando).
5. Verificá que quede listado como procesado.

> Para calentar el modelo: elegí `qwen2.5:7b` (bueno en español) y hacé una
> pregunta cualquiera antes de salir al aire.

---

## EL GUION, BEAT POR BEAT

### Beat 1 · La alucinación (1,5 min)
**SIN seleccionar el documento.** Chat normal con `qwen2.5:7b`, preguntá:

> "Según el Protocolo PDDJ-2026/047 del Poder Judicial de Jujuy, ¿quién está
> autorizado a suprimir los datos y con qué formulario?"

**Qué va a pasar:** el modelo inventa. Un nombre cualquiera, un formulario
inventado, o dirá generalidades. **Leé la respuesta en voz alta y marcá:**
"Suena convincente... pero es completamente inventado. No tiene idea de este
protocolo — lo está imaginando. Esto es una alucinación."

### Beat 2 · El pipeline en una frase (30 seg)
"Ahora le voy a dar el documento real. Miren: subí el PDF, y Open WebUI lo
troceó, lo convirtió en vectores con un modelo de embeddings que corre acá
mismo, y lo guardó. Nada salió de este servidor."

### Beat 3 · La verdad con RAG (2 min)
En el chat, escribí `#` y seleccioná la base **Protocolo Judicial** (o adjuntá
el documento), y hacé la MISMA pregunta:

> "Según el Protocolo PDDJ-2026/047, ¿quién está autorizado a suprimir los
> datos y con qué formulario?"

**Qué va a pasar:** responde exacto — *"La Ing. Mariana Belén Quispe (Legajo
T-8842), mediante el formulario F-233/C, con aprobación del titular de la OPDJ"*
(Artículo 9). **Marcá:** "El mismo modelo. La misma pregunta. Lo único que
cambió es que ahora tiene el documento delante. Dejó de inventar y cita el
artículo textual."

### Beat 4 · El golpe de soberanía (1 min)
"Ahora lo importante: imaginen que esto son expedientes reales, con datos de
víctimas, de menores, de testigos protegidos. El Artículo 18 de este mismo
protocolo PROHÍBE procesarlos con IA en la nube extranjera. Con una API
comercial, cada consulta manda fragmentos de estos expedientes a un servidor
afuera del país. Acá... [señalar el fierro] ...todo vivió y murió en este
Ryzen. ESO es soberanía de datos."
→ Transición a la slide de economía / cierre.

---

## PREGUNTAS-TRAMPA DE RESPALDO (por si querés variar)

| Pregunta | Respuesta correcta (Art.) | Qué inventa sin RAG |
|---|---|---|
| ¿Cuánto se conservan los datos de Nivel C? | 15 años (Art. 7) | un número cualquiera |
| ¿En cuánto tiempo hay que notificar un incidente? | 72 horas, canal ValijaSegura (Art. 15) | plazos genéricos |
| ¿Qué formulario usa el titular para pedir acceso? | F-201, 10 días hábiles (Art. 12) | formulario inventado |
| ¿Cómo se identifican los expedientes de menores? | carátula roja en SIGEJ-Norte (Art. 2) | inventa un sistema |

**Consejo:** ensayá con 2-3 de estas para tener alternativas si una respuesta
no sale tan limpia. La del Artículo 9 (quién suprime + formulario) es la más
dramática porque combina nombre propio + código de formulario.

---

## PLAN B

| Problema | Salida |
|---|---|
| El RAG no encuentra el dato | Preguntá usando palabras del documento ("supresión", "Nivel C") para alinear el vocabulario |
| El "sin RAG" responde muy genérico (no alucina fuerte) | Pediле más especificidad: "dame el nombre y número de legajo exactos" → ahí inventa seguro |
| Open WebUI no procesa el PDF | Reintentá la subida; si falla, convertí el PDF a .txt y subí eso |
| El modelo lento | Ya sabés: es load duration; calentá el qwen antes |

## NÚMEROS PARA EL Q&A
- Chunking y embeddings: los hace Open WebUI automáticamente, todo local
- El documento tiene 7 artículos con datos específicos = ideal para retrieval
- ¿Por qué funciona? El modelo no "sabe", pero sabe LEER lo que le ponés en contexto
- Frase clave: "La calidad de un RAG se define en la búsqueda, no en la generación"
