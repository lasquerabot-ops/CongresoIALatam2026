# RUNBOOK · DEMO 1 — "El chatbot soberano, midiendo tokens"
**Duración objetivo: 8 minutos · Slides 10 y 15 del deck oficial**

---

## LA NOCHE ANTERIOR

- [ ] `./demo1.sh check` → todo en verde
- [ ] Editar la variable `GATEWAY` del script con la IP real de tu router
- [ ] `./demo1.sh bench` → anotar los eval rate y **actualizar slides 10 y 15**
- [ ] Ensayo completo cronometrado, grabando screencast (OBS o asciinema) → ese video es tu Plan B
- [ ] Probar cómo se ve el celular en el streaming (compartir pantalla del teléfono o cámara)
- [ ] Terminal: fuente 18pt+, tema de alto contraste
- [ ] Apagar VMs/containers que no participen (compiten por ancho de banda de RAM)

## 30 MINUTOS ANTES DE SALIR AL AIRE

- [ ] `./demo1.sh check` de nuevo
- [ ] `./demo1.sh calentar` → el modelo queda en RAM (evita 60s de silencio)
- [ ] `ollama ps` → confirmar que figura cargado
- [ ] Abrir DOS terminales del LXC visibles: una para inferencia, otra para red
- [ ] Celular conectado a Open WebUI, sesión iniciada

---

## EL GUION, BEAT POR BEAT

### Beat 1 · El benchmark en crudo (2 min)
Terminal 1:
```
ollama run llama3.1:8b --verbose "Explicá qué es la soberanía tecnológica en exactamente 3 oraciones."
```
**Mientras gotean las palabras:** "Esto que ven, palabra por palabra, es el CPU
leyendo 4,9 gigas de RAM por cada token."
**Al terminar, señalar `eval rate`:** "La fórmula de la slide anterior decía
máximo 7,8... medimos ___. La física funciona."
> ⚡ Ese momento predicción→verificación es el corazón pedagógico del taller.

### Beat 2 · El modelo chico vuela (1 min)
```
ollama run llama3.2:3b --verbose "Explicá qué es la soberanía tecnológica en exactamente 3 oraciones."
```
**Narrativa:** "Menos bytes que leer, más tokens por segundo. La cuantización
y el tamaño no son magia: son aritmética."

### Beat 3 · El celular del público (2 min)
Abrir Open WebUI desde el teléfono, hacer una consulta en cámara.
**Narrativa:** "Interfaz tipo ChatGPT... corriendo en un Ryzen con Proxmox.
Esto mismo podría servir a 10 usuarios de una oficina."

### Beat 4 · El clímax sin internet (2 min)
Terminal 2:
```
./demo1.sh aislar
./demo1.sh probar        # ping a 8.8.8.8 fallando EN CÁMARA
```
Volver al chat (celular o WebUI) y hacer UNA pregunta más. Pausa.
**Frase exacta:** "Sin internet. Sin dólares. Sin permiso de nadie."

### Beat 5 · Transición a Demo 2 (30 seg)
**Puente:** "Ahora bien... este modelo no conoce NUESTRAS leyes, NUESTROS
documentos. Y cuando no sabe... inventa. Miren esto." → Demo 2 (RAG)

### Al bajar del aire (¡no olvidar!)
```
./demo1.sh restaurar
```

---

## PLAN B (si el fierro se pone caprichoso)

| Problema | Salida |
|---|---|
| El 8B carga lento o traba | Degradar al 3B sin drama: el argumento memory-bound se demuestra igual |
| El modelo se va por las ramas | El prompt ya pide "exactamente 3 oraciones"; si insiste: Ctrl+C y reintentar |
| Falla todo | Mostrar el screencast del ensayo: "esto es de ayer, el fierro está caprichoso hoy" — el público técnico perdona todo menos el humo |
| Se corta tu streaming | El corte de internet es SOLO del LXC (gateway), tu PC de transmisión no se toca |

## NÚMEROS PARA TENER EN LA CABEZA (Q&A)

- Techo teórico 8B Q4 @ 2400 MT/s: **7,8 tok/s** · @ 2667: **8,7 tok/s**
- Fórmula: `tok/s = GB/s de RAM ÷ GB del modelo`
- prompt eval (paralelo, compute-bound) ≫ eval rate (secuencial, memory-bound)
- Mis números medidos: 8B = ___ tok/s · 3B = ___ tok/s · carga en frío = ___ s
