# Cómo contribuir

Este proyecto nació para la comunidad de IA de Latinoamérica. Toda mejora es
bienvenida.

## Ideas para contribuir

- 📊 **Benchmarks de tu hardware:** corré `scripts/benchmark.sh` y compartí tu
  `eval rate` con el modelo y CPU/RAM que usaste. Estamos armando una tabla
  comunitaria de "qué rinde cada fierro".
- 🌎 **Adaptaciones locales:** el demo de RAG usa un documento de ejemplo.
  Sumá casos de uso de tu país (normativa local, documentos públicos).
- 🐛 **Correcciones:** encontraste un comando que no funciona en tu distro, un
  error en la teoría, una mejora de redacción.
- 🗣️ **Traducciones:** a portugués, inglés, lenguas originarias.

## Cómo

1. Hacé un fork
2. Creá una rama (`git checkout -b mejora/mi-aporte`)
3. Commiteá tus cambios
4. Abrí un Pull Request explicando qué aportás

## Compartir benchmarks

Formato sugerido para el PR o issue:

```
Hardware: [CPU, RAM, dual/single channel]
Modelo:   [ej: llama3.1:8b]
eval rate: [X tok/s]
Notas:    [cualquier detalle relevante]
```

¡Gracias por sumar! 🧉
