#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
DEMO 2 · Pipeline RAG local — Ley 25.326 de Protección de Datos Personales
Taller: IA Soberana con Hardware Reciclado · Congreso IA-LATAM 2026

Todo corre local: Ollama (embeddings + LLM) + Qdrant (base vectorial).
Ningún byte sale de tu red.

Uso:
    python3 rag_ley.py ingestar
    python3 rag_ley.py preguntar --sin-rag "¿Qué dice el artículo 9 de la ley 25.326?"
    python3 rag_ley.py preguntar --con-rag "¿Qué dice el artículo 9 de la ley 25.326?"
"""

import argparse
import os
import re
import sys
import time

import requests

# ---------------- Configuración ----------------
OLLAMA = "http://localhost:11434"
QDRANT = "http://localhost:6333"
COLECCION = "ley25326"
EMBED_MODEL = "bge-m3"          # multilingüe, dim 1024
LLM_MODEL = "qwen2.5:7b"
LEY_FILE = os.path.expanduser("~/ley25326.txt")
TOP_K = 4
DIM = 1024

SYSTEM_RAG = (
    "Sos un asistente legal técnico. Respondé usando ÚNICAMENTE la información "
    "del CONTEXTO provisto. Si la respuesta no está en el contexto, decí "
    "exactamente: 'No encuentro esa información en el material provisto.' "
    "Citá siempre el número de artículo del que sacás la respuesta."
)

# ---------------- Utilidades ----------------

def embed(textos):
    """Vectoriza una lista de textos con el modelo de embeddings local."""
    r = requests.post(f"{OLLAMA}/api/embed",
                      json={"model": EMBED_MODEL, "input": textos}, timeout=300)
    r.raise_for_status()
    return r.json()["embeddings"]


def chunk_por_articulo(texto):
    """
    Trocea la ley POR ARTÍCULO (el chunking ideal para normativa) y antepone
    metadata a cada fragmento: '[Ley 25.326 · Artículo N] ...'
    """
    # infoleg usa 'ARTICULO 1°', 'ARTICULO 2°', etc.
    partes = re.split(r"(?=ART[IÍ]CULO\s+\d+)", texto)
    chunks = []
    for p in partes:
        p = p.strip()
        if len(p) < 40:
            continue
        m = re.match(r"ART[IÍ]CULO\s+(\d+)", p)
        etiqueta = f"[Ley 25.326 · Artículo {m.group(1)}]" if m else "[Ley 25.326 · Preámbulo]"
        # si un artículo es muy largo, partirlo en sub-chunks de ~1600 caracteres
        # (~400 tokens) con overlap del 10%
        if len(p) <= 1800:
            chunks.append(f"{etiqueta} {p}")
        else:
            paso, solape = 1600, 160
            for i in range(0, len(p), paso - solape):
                sub = p[i:i + paso]
                if len(sub) > 100:
                    chunks.append(f"{etiqueta} (cont.) {sub}")
    return chunks


# ---------------- Comandos ----------------

def ingestar():
    if not os.path.exists(LEY_FILE):
        sys.exit(f"✗ Falta {LEY_FILE} — corré primero: ./demo2.sh ley")

    texto = open(LEY_FILE, encoding="utf-8").read()
    chunks = chunk_por_articulo(texto)
    print(f"→ {len(chunks)} fragmentos generados (chunking por artículo + metadata)")

    # (re)crear la colección
    requests.delete(f"{QDRANT}/collections/{COLECCION}")
    r = requests.put(f"{QDRANT}/collections/{COLECCION}",
                     json={"vectors": {"size": DIM, "distance": "Cosine"}})
    r.raise_for_status()
    print("→ colección creada en Qdrant")

    # embeddings en lotes (para no saturar la RAM del pobre Ryzen)
    t0 = time.time()
    lote = 16
    puntos = []
    for i in range(0, len(chunks), lote):
        grupo = chunks[i:i + lote]
        vecs = embed(grupo)
        for j, (c, v) in enumerate(zip(grupo, vecs)):
            puntos.append({"id": i + j, "vector": v, "payload": {"texto": c}})
        print(f"   embeddings {min(i+lote, len(chunks))}/{len(chunks)}", end="\r")
    print()

    r = requests.put(f"{QDRANT}/collections/{COLECCION}/points",
                     json={"points": puntos})
    r.raise_for_status()
    print(f"✓ Indexado completo en {time.time()-t0:.1f}s — "
          f"{len(puntos)} vectores en Qdrant. Nada salió de tu red.")


def buscar(pregunta):
    vec = embed([pregunta])[0]
    r = requests.post(f"{QDRANT}/collections/{COLECCION}/points/search",
                      json={"vector": vec, "limit": TOP_K, "with_payload": True})
    r.raise_for_status()
    return [hit["payload"]["texto"] for hit in r.json()["result"]]


def preguntar(pregunta, con_rag):
    t0 = time.time()
    if con_rag:
        print("→ buscando fragmentos relevantes en Qdrant...")
        frags = buscar(pregunta)
        print(f"→ top-{len(frags)} fragmentos recuperados "
              f"(similitud semántica, {time.time()-t0:.2f}s):")
        for f in frags:
            print(f"   · {f[:90]}...")
        contexto = "\n\n".join(frags)
        mensajes = [
            {"role": "system", "content": SYSTEM_RAG},
            {"role": "user",
             "content": f"CONTEXTO:\n{contexto}\n\nPREGUNTA: {pregunta}"},
        ]
    else:
        print("→ consultando al modelo PELADO (sin contexto, memoria de entrenamiento)...")
        mensajes = [{"role": "user", "content": pregunta}]

    print("\n" + "=" * 60)
    r = requests.post(f"{OLLAMA}/api/chat",
                      json={"model": LLM_MODEL, "messages": mensajes,
                            "stream": True}, stream=True, timeout=600)
    r.raise_for_status()
    import json as _json
    for linea in r.iter_lines():
        if linea:
            d = _json.loads(linea)
            print(d.get("message", {}).get("content", ""), end="", flush=True)
    print("\n" + "=" * 60)
    print(f"[{'CON' if con_rag else 'SIN'} RAG · {time.time()-t0:.1f}s totales]")


# ---------------- CLI ----------------
if __name__ == "__main__":
    ap = argparse.ArgumentParser(description="RAG local sobre la Ley 25.326")
    sub = ap.add_subparsers(dest="cmd", required=True)
    sub.add_parser("ingestar")
    p = sub.add_parser("preguntar")
    p.add_argument("pregunta")
    g = p.add_mutually_exclusive_group(required=True)
    g.add_argument("--con-rag", action="store_true")
    g.add_argument("--sin-rag", action="store_true")
    args = ap.parse_args()

    if args.cmd == "ingestar":
        ingestar()
    else:
        preguntar(args.pregunta, con_rag=args.con_rag)
