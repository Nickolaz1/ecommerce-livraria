#!/bin/sh
set -e

MODEL_NAME="${OLLAMA_MODEL:-livraria-raizes}"
GGUF_PATH="/models/livraria-raizes.gguf"

echo "[ollama-init] Iniciando servidor Ollama em segundo plano..."
/bin/ollama serve &
SERVER_PID=$!

echo "[ollama-init] Aguardando API do Ollama ficar disponível..."
TRIES=0
while ! /bin/ollama list >/dev/null 2>&1; do
  TRIES=$((TRIES + 1))
  if [ "$TRIES" -gt 60 ]; then
    echo "[ollama-init] Timeout aguardando servidor Ollama."
    exit 1
  fi
  sleep 1
done

if [ -f "$GGUF_PATH" ]; then
  echo "[ollama-init] Arquivo ajustado (fine-tuned) encontrado em $GGUF_PATH!"
  echo "[ollama-init] Criando/atualizando modelo '$MODEL_NAME' a partir de /models/Modelfile..."
  /bin/ollama create "$MODEL_NAME" -f /models/Modelfile
  echo "[ollama-init] Modelo ajustado '$MODEL_NAME' pronto para uso!"
else
  if /bin/ollama list | grep -q "^${MODEL_NAME}"; then
    echo "[ollama-init] Modelo '$MODEL_NAME' já existe no volume persistente."
  else
    echo "[ollama-init] Nenhum arquivo .gguf encontrado em $GGUF_PATH."
    echo "[ollama-init] Baixando modelo base leve qwen2.5:1.5b para bootstrap imediato..."
    /bin/ollama pull qwen2.5:1.5b
    /bin/ollama create "$MODEL_NAME" -f /models/Modelfile.base
    echo "[ollama-init] Modelo inicial '$MODEL_NAME' pronto! Assim que gerar o livraria-raizes.gguf no Colab, salve-o em ai-training/models/livraria-raizes.gguf e reinicie o container."
  fi
fi

echo "[ollama-init] Servidor Ollama pronto na porta 11434."
wait $SERVER_PID
