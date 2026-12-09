#!/bin/sh
# Arranca el chatbot vulnerable AsistenteDKS (caso LLM).
#   LLM_BACKEND=demo    -> modelo simulado, reproducible, sin GPU ni red (por defecto)
#   LLM_BACKEND=ollama  -> modelo real via Ollama (necesita 'ollama serve' y un modelo,
#                          p. ej.  ollama pull qwen2.5:0.5b ; export OLLAMA_MODEL=qwen2.5:0.5b)
echo "[*] AsistenteDKS -> http://0.0.0.0:5000  (backend=${LLM_BACKEND:-demo})"
exec python3 /lab/llm/app/chatbot_dks.py
