# 05 · Exprimir el fierro (antes de comprar, auditá lo que tenés)

El mensaje central para LatAm: **antes de gastar en hardware nuevo, exprimí el
que ya tenés.** Acá van las optimizaciones reales, ordenadas por impacto.

---

## 🏆 La optimización que salta 13× — CPU host + núcleos (Proxmox)

**Historia real de este lab:** la VM arrancó corriendo a **0.45 tok/s** — un
desastre inexplicable para un Ryzen 3400G. El diagnóstico reveló dos crímenes:

```bash
# Síntoma: hasta procesar el prompt iba lentísimo (compute ahogado)
prompt eval rate:  0.50 tokens/s
eval rate:         0.45 tokens/s

# Causa 1: la VM solo veía 2 núcleos
nproc   # -> 2  (el Ryzen tiene 4/8)

# Causa 2: CPU en modo kvm64 = SIN AVX2
# Ollama corría en modo de compatibilidad lentísimo
```

**La solución** (con la VM apagada, desde el host Proxmox):

```bash
qm set <VMID> --cpu host       # expone AVX2 y todas las instrucciones reales
qm set <VMID> --cores 4        # los núcleos físicos completos
qm set <VMID> --memory 16384   # RAM holgada
```

**Resultado: 0.45 → 6.05 tok/s. Trece veces más rápido, sin gastar un peso.**

> La virtualización mal configurada te roba el 90% del rendimiento. Siempre
> `cpu: host` para cargas de inferencia. Verificá con:
> `grep -o avx2 /proc/cpuinfo | head -1`

---

## Auditar la RAM — dual channel y velocidad

En inferencia, el ancho de banda de RAM es EL cuello de botella (es
memory-bound). Dos cosas a revisar:

```bash
dmidecode -t memory | grep -E "Size|Speed|Locator"
```

- **¿Dual channel?** Buscá dos módulos en canales distintos (Channel A y B). Un
  solo módulo = mitad de ancho de banda = mitad de tokens/s.
- **¿Corriendo a su velocidad real?** Compará `Speed` (lo que soportan) vs
  `Configured Memory Speed` (lo que usan). Si difieren, activá el perfil
  **XMP/DOCP** en la BIOS para ganar el ancho de banda que ya pagaste.

Después del cambio en BIOS:
```bash
dmidecode -t memory | grep "Configured Memory Speed"
```

> En placas genéricas sin opción XMP visible: buscá en BIOS
> `Advanced → AMD Overclocking → DDR Frequency`, o
> `AMD CBS → UMC Common Options → DRAM Frequency` y seleccioná manualmente
> (1333 MHz = DDR4-2667).

---

## Ajustar hilos de Ollama

En CPUs Zen/Zen+, a veces rinde mejor con los núcleos físicos que con todos los
hilos lógicos. Probá ambos:

```bash
# dentro de una sesión ollama run:
/set parameter num_thread 4
```

Compará el `eval rate` con 4 vs 8. Diferencia típica: 10-20%.

---

## Gestión de RAM — no llenar la memoria

Si la RAM se llena y el sistema va a **swap**, la inferencia se desploma (porque
es memory-bound: si el modelo está en disco en vez de RAM, adiós velocidad).

Con `OLLAMA_KEEP_ALIVE`, cada modelo que usás queda caliente 30 min. Si probás
varios modelos seguidos, se **acumulan** en RAM. Controlalo:

```ini
# en systemctl edit ollama
Environment="OLLAMA_MAX_LOADED_MODELS=1"   # 1 si tenés poca RAM; 2 si tenés 16+ GB
```

Verificá que no estés en swap durante la inferencia:
```bash
free -h        # la línea Swap debe estar en ~0 usado
```

> **Nota sobre buf/caché:** Linux usa RAM libre como caché y la muestra como
> "usada", pero la libera cuando algo la necesita. No te asustes si el monitor
> muestra la RAM "llena": mirá la columna **disponible**, no la usada.

---

## Precalentar antes de una demo

La primera consulta a un modelo frío tarda (carga los GB del disco a RAM: el
`load duration`). Antes de presentar, hacé una consulta de calentamiento:

```bash
ollama run llama3.1:8b "listo" >/dev/null
ollama ps    # confirma que el modelo figura cargado
```

Con `KEEP_ALIVE=30m` queda caliente y responde instantáneo durante la demo.

---

Siguiente: [06 · Glosario](06-glosario.md)
