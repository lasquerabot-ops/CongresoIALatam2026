# GUION DE PONENCIA · 60 MINUTOS
## "Mi lab casero para Dev IA: IA Soberana con Hardware Reciclado"
### Congreso IA-LATAM 2026 · Track de IA

> **Cómo usar este guion:** la columna de tiempo es orientativa. Las frases en
> _cursiva_ son sugerencias de lo que decís; adaptalas a tu voz. Los **[ACCIÓN]**
> te dicen cuándo cambiar de pantalla (escritorio / PuTTY / navegador).
> Tus números reales: **8B = 6.05 tok/s · 3B = 13.60 tok/s**

---

## BLOQUE 0 · APERTURA (0:00 – 0:03) — Slide 1 (portada)

**[PANTALLA: Slide 1]**

_"¡Un fraternal saludo a todos los hermanos de LatAm! Muy buenas noches._

_Esta noche, en este taller, vamos a demostrar juntos si es mito o realidad
una idea: ¿es posible tener un laboratorio de Inteligencia Artificial con
hardware reciclado? ¿Con la misma PC que tu oficina dio de baja el año pasado?_

_¿Será posible... o será utopía? No se los voy a contestar con slides. Lo vamos
a averiguar en vivo, con fierro de verdad."_

> 💡 Señalá tu equipo si está en cámara. Dejá la pregunta flotando, no la
> respondas todavía.

---

## BLOQUE 1 · DESDE DÓNDE HABLO (0:03 – 0:06) — Slide 3

**[PANTALLA: Slide 3]**

_"Antes de arrancar, quién les habla. Esta charla es la mirada de un sysadmin,
no de un investigador. Acá seguramente hay matemáticos y físicos que pueden
derivar las ecuaciones mejor que yo, y qué bueno que estén._

_Pero yo vengo del mundo donde las cosas tienen que FUNCIONAR: 20 años haciendo
que los servidores den servicio con el presupuesto que hay. Ellos entrenan los
modelos; nosotros los ponemos a trabajar. Y todo lo que voy a afirmar hoy se
verifica con una división y un cronómetro."_

---

## BLOQUE 2 · CONCEPTOS BASE (0:06 – 0:14) — Slides 4-8

> Este es tu bloque teórico. Hablás tranquilo, sin fierro todavía. Andá pasando
> las slides de conceptos.

### El problema (Slide 4)
_"Primero, ¿por qué querríamos esto? Porque depender de una API extranjera tiene
tres costos: pagás en dólares cada consulta, tus datos viajan a un servidor
afuera, y el servicio te lo pueden cortar mañana. Soberanía es que el modelo
corra en TU fierro, con TUS datos, bajo TUS reglas."_

### Entrenamiento vs. Inferencia (parte de Slide 6)
_"Dos palabras que hay que separar. ENTRENAR un modelo cuesta millones y semanas
de GPUs; eso no lo hacemos en casa. INFERIR es USAR un modelo ya entrenado —
eso es lo que vamos a hacer hoy. Es como compilar un programa versus ejecutarlo.
Nosotros lo ejecutamos."_

### Tokens (concepto)
_"El modelo no lee palabras, lee TOKENS: pedacitos de texto. Un token es más o
menos tres cuartos de una palabra. Todo se mide en tokens: la velocidad, el
costo, la memoria. Cuando les diga 'seis tokens por segundo', piensen en unas
cuatro palabras por segundo."_

### La idea clave — memory-bound (Slide 6)
_"Y acá está el corazón técnico de todo. Generar texto NO es un problema de
cálculo, es un problema de MOVER BYTES. Por cada palabra que genera, el
procesador tiene que leer el modelo ENTERO desde la memoria RAM. Cinco gigas,
por cada token. El cuello de botella no son los gigahertz del CPU: es la
velocidad de la RAM."_

### La fórmula (Slide 7)
_"Y esto se calcula con una división de secundaria: velocidad de tu RAM dividido
el tamaño del modelo, te da tu techo de tokens por segundo. Con mi RAM, el
máximo teórico son 7,8. Guarden ese número, porque en un rato lo vamos a medir
en vivo y van a ver si la física funciona."_

### Cuantización (Slide 8)
_"Un último concepto: la CUANTIZACIÓN. Es comprimir el modelo, como un JPEG.
Un modelo original no entra en mi RAM; comprimido a 'Q4' pesa un tercio y
conserva el 97% de la calidad. Menos bytes = entra en la RAM Y va más rápido."_

---

## BLOQUE 3 · LA ARQUITECTURA DEL LAB (0:14 – 0:20) — Slide 5 + 9

> **[ACCIÓN: cambiá al ESCRITORIO / navegador con Proxmox]**
> Acá empieza el paseo por tu infraestructura real. Este es tu terreno.

_"Basta de teoría. Les muestro el lab de verdad."_

**[PANTALLA: consola de PROXMOX en el navegador]**
_"Esto es Proxmox, un virtualizador — las mismas herramientas que usa un
datacenter, corriendo en un Ryzen de escritorio. Cada uno de estos contenedores
es un servicio separado. Fíjense: acá tengo mi VM de IA con 4 núcleos y 16 gigas
de RAM asignados."_

> Mostrá la VM 100, sus recursos. Si tenés los CTs de adorno, quedan lindos acá.

_"¿Por qué virtualizar? Porque puedo tener snapshots, backups, y separar cada
servicio. Esto es arquitectura profesional sobre hardware reciclado."_

**[ACCIÓN: abrí PuTTY — conexión SSH a la VM]**
_"Y desde acá, por SSH, entro a la máquina. Esto es puro sysadmin: consola,
sin vueltas."_

**[PANTALLA: PuTTY conectado]**
_"Miren el stack: Ollama es el motor que corre los modelos. Vamos a ver qué
tengo cargado."_

```
ollama list
```
_"Ahí están: Llama 8B, Qwen 7B, Llama 3B. Modelos de pesos abiertos, bajados una
vez, que viven en MI disco. Nadie me los puede revocar."_

---

## BLOQUE 4 · DEMO 1 — EL CHATBOT SOBERANO (0:20 – 0:34)

> **[BADGE: EN VIVO]** El corazón de la charla. Slide 10 de apoyo.

### Beat 1 · El benchmark en crudo (0:20 – 0:25)
**[PANTALLA: PuTTY]**
_"Momento de la verdad. Le voy a pedir al modelo que me explique algo, y le
activo el modo verbose para ver los números."_

```
ollama run llama3.1:8b --verbose "Explicá qué es la soberanía tecnológica en 3 oraciones"
```

> Mientras gotea la respuesta, HABLÁS (tenés ~25 seg de generación):

_"Esto que ven, palabra por palabra, es el CPU leyendo cinco gigas de RAM por
cada token. No está lento: está a la velocidad que la física permite en un CPU
sin GPU. Esto es memory-bound en carne y hueso."_

> Cuando termina, señalá el eval rate:

_"Ahí está: 6 tokens por segundo. ¿Se acuerdan del techo teórico de la fórmula?
7,8. Medimos 6, el 78% del máximo físico. La división de secundaria FUNCIONÓ.
Esto no es magia, es aritmética."_

### Beat 2 · El modelo chico vuela (0:25 – 0:27)
_"Ahora el mismo prompt, pero con el modelo chico, el 3B."_

```
ollama run llama3.2:3b --verbose "Explicá qué es la soberanía tecnológica en 3 oraciones"
```

_"¿Ven la diferencia? 13 tokens por segundo, más del doble. ¿Por qué? Porque es
menos de la mitad de bytes que leer. El modelo chico no es más inteligente:
es más liviano. Memory-bound otra vez, demostrado."_

### Beat 3 · La interfaz linda (0:27 – 0:31)
> **[ACCIÓN: cambiá al NAVEGADOR — Open WebUI]**

_"Pero la consola es para nosotros los sysadmins. Para la gente, esto:"_

**[PANTALLA: Open WebUI]**
_"Esta es una interfaz igual que ChatGPT... pero cada palabra que responde sale
de MI Ryzen, no de un servidor en California."_

> Hacé una pregunta simple y directa (¡no órdenes de rol!):
```
¿Qué es la soberanía de datos? Respondé en español.
```

_"Y esto puede servir a varios usuarios a la vez. Es un ChatGPT privado para una
oficina, un estudio, un juzgado."_

### Beat 4 · El clímax sin internet (0:31 – 0:34)
> **[ACCIÓN: segunda terminal PuTTY]**
_"Ahora el momento que responde la pregunta del principio. Voy a cortarle el
internet a esta máquina. Miren."_

```
ip route del default
ping -c 3 8.8.8.8
```
_"Sin internet. Cero. Confirmado."_

> Volvé a Open WebUI, hacé otra pregunta. Responde igual.

_"Y sigue funcionando. Sin internet. Sin dólares. Sin permiso de nadie."_

> **[ACCIÓN: al terminar, restaurá con `ip route add default via TU_ROUTER`]**

### Transición
_"Ahora bien... este modelo no conoce NUESTRAS leyes, NUESTROS documentos.
Y cuando no sabe... inventa. Miren esto."_

---

## BLOQUE 5 · DEMO 2 — RAG MATA LA ALUCINACIÓN (0:34 – 0:44)

> **[BADGE: EN VIVO]** El gran final técnico. Slide 12-13 de apoyo.

### Beat 1 · La alucinación (0:34 – 0:37)
**[PANTALLA: Open WebUI, chat normal SIN documento]**
_"Tengo acá un protocolo judicial de protección de datos. Le pregunto al modelo,
sin darle el documento:"_

```
¿Quién está autorizado a suprimir los datos según el Protocolo PDDJ-2026/047 del Poder Judicial de Jujuy, y con qué formulario?
```

> Responde inventando (el "artículo 32" o similar).

_"¿Ven qué seguro suena? Cita un artículo, usa tono jurídico... y es TODO
inventado. El modelo nunca leyó este protocolo — lo está imaginando. Esto,
señores, es una ALUCINACIÓN. Y en temas legales o médicos, es peligrosísimo."_

### Beat 2 · El pipeline (0:37 – 0:39)
_"La solución no es reentrenar el modelo. Es darle los apuntes antes del examen.
Se llama RAG. Subí este PDF, el sistema lo troceó, lo convirtió en vectores con
un modelo que corre acá mismo, y lo guardó. Nada salió de este servidor."_

> Mostrá brevemente la base de conocimiento en Workspace → Knowledge.

### Beat 3 · La verdad con RAG (0:39 – 0:42)
_"Ahora la MISMA pregunta, pero le doy el documento."_

> Escribí `#`, seleccioná "Protocolo Judicial", y preguntá específico:
```
Según el protocolo, ¿quién es el responsable técnico designado para ejecutar la supresión de datos? Dame su nombre y número de legajo.
```

> Responde: "Ing. Mariana Belén Quispe, legajo T-8842".

_"Ahí está. Nombre y legajo exactos. El MISMO modelo, la MISMA máquina. Lo único
que cambió es que ahora tiene el documento delante. Dejó de inventar y leyó la
verdad. La calidad de un RAG se define en la búsqueda, no en la generación."_

### Beat 4 · El golpe de soberanía (0:42 – 0:44)
_"Y ahora lo importante. Imaginen que esto son expedientes reales: datos de
víctimas, de menores, de testigos protegidos. Con una API comercial, cada
pregunta manda fragmentos de estos expedientes a un servidor extranjero. Acá..._
_[señalá el fierro] ...todo vivió y murió en este Ryzen. ESO es soberanía de
datos. Y no es un PowerPoint: lo acaban de ver funcionar."_

---

## BLOQUE 6 · EXPRIMIR EL FIERRO + ECONOMÍA (0:44 – 0:50) — Slides 11 + 14

**[PANTALLA: Slide 11]**
_"Un consejo de sysadmin: antes de comprar hardware, exprimí el que tenés. Les
cuento una historia real de HOY: encontré mi VM configurada mal — el CPU en modo
compatibilidad, sin las instrucciones modernas, y con la mitad de los núcleos.
¿Saben a cuánto corría? A 0,45 tokens por segundo. Un desastre._

_Cambié dos parámetros: le di el CPU real y los 4 núcleos. Salté a 6 tokens por
segundo. TRECE VECES más rápido, sin gastar un peso. La virtualización mal hecha
te roba el 90% del rendimiento. Conocé tu silicio."_

**[PANTALLA: Slide 14 — cifras]**
_"Los números que cierran en LatAm: cero dólares en hardware nuevo, unos 30 watts
de consumo, y CERO datos saliendo de tu red. Eso es economía circular aplicada
a la IA."_

---

## BLOQUE 7 · CIERRE — ¿ERA UTOPÍA? (0:50 – 0:53) — Slides 15 + 16

**[PANTALLA: Slide 15]**
> Pausa. Bajá el ritmo. Este es el momento emotivo.

_"Volvamos a la pregunta del principio. ¿Era utopía?_

_Acá está la respuesta: seis tokens por segundo. Sin internet. Sin dólares. Sin
permiso de nadie. La IA soberana no es utopía: es una decisión de arquitectura."_

**[PANTALLA: Slide 16 — para llevar]**
_"Si se llevan algo hoy: la fórmula del ancho de banda, auditen su fierro antes
de comprar, y con una sola PC ya pueden arrancar. El stack completo se monta en
una tarde — hoy lo hice yo."_

---

## BLOQUE 8 · Q&A (0:53 – 1:00) — Slide 17

**[PANTALLA: Slide 17 — gracias]**
_"¡Gracias, hermanos de LatAm! Cada fierro viejo es un nodo de soberanía
esperando su rol. ¿Preguntas?"_

### Munición para preguntas hostiles:
- **"¿Esto no es un juguete al lado de ChatGPT?"**
  → _"No compite con ChatGPT, resuelve OTRO problema: el de los datos que NO
  pueden salir de tu red. Un hospital no puede mandar historias clínicas a la
  nube. Ahí un modelo local no es un juguete, es la única opción legal."_

- **"¿Qué modelo recomendás para empezar?"**
  → _"Llama 3.2 de 3B para arrancar rápido, o Qwen 2.5 de 7B si querés más
  calidad en español. Ambos gratis, de pesos abiertos."_

- **"¿Mínimo de hardware?"**
  → _"8 GB de RAM y un CPU con AVX2 (cualquier cosa de los últimos 10 años).
  Con eso ya corrés un modelo de 3B decente."_

- **"¿Y el fine-tuning?"**
  → _"Eso ya necesita GPU. Es el siguiente capítulo: una Tesla P40 usada de
  datacenter, que sale barata. Pero para inferencia y RAG, lo que vieron hoy
  alcanza."_

- **Pregunta fuera de tu terreno (matemática profunda del modelo):**
  → _"Esa ya es territorio de investigación, más de los que entrenan modelos.
  Lo que yo te puedo decir desde la operación es cómo impacta eso en la RAM y
  en los tokens por segundo, que es lo que medimos hoy."_

---

## CHECKLIST DEL DÍA (una hora antes)
- [ ] VM encendida, `nproc` = 4, `free -h` muestra 15 Gi
- [ ] Modelos calientes: consulta de calentamiento al 8B y al 3B
- [ ] Open WebUI abierto y probado (pregunta de prueba)
- [ ] Base "Protocolo Judicial" cargada y probada (pregunta del legajo)
- [ ] Variable GATEWAY del corte de internet configurada y probada
- [ ] Segunda terminal PuTTY lista para el corte
- [ ] Terminal con fuente grande (18pt+), alto contraste
- [ ] Screencast del ensayo grabado (Plan B por si algo falla)
- [ ] Slides 1 y 17 con tu nombre y contacto reales
