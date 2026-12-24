#!/usr/bin/env bash
# Descarga el motor (llama.cpp) y el modelo (2,8 GB en total) y comprueba que llegaron intactos.
set -euo pipefail
cd "$(dirname "$0")"

MOTOR=llama-b13696-bin-ubuntu-vulkan-x64.tar.gz
MOTOR_URL=https://github.com/ggml-org/llama.cpp/releases/download/b13696/$MOTOR
MOTOR_SHA=eaa7be757cdfbd0b01cf0501e6b1316dfe90b0f69a90ecfeef57ef6cd34cf47c

MODELO=Qwen3.5-4B-Q4_K_M.gguf
MODELO_URL=https://huggingface.co/unsloth/Qwen3.5-4B-GGUF/resolve/main/$MODELO
MODELO_SHA=00fe7986ff5f6b463e62455821146049db6f9313603938a70800d1fb69ef11a4

mkdir -p motor modelos

if [ -z "$(find motor -name llama-server -print -quit)" ]; then
  echo "Descargando el motor (30 MB)..."
  curl -fL --progress-bar -o "motor/$MOTOR" "$MOTOR_URL"
  echo "$MOTOR_SHA  motor/$MOTOR" | sha256sum -c -
  tar -xzf "motor/$MOTOR" -C motor
  rm "motor/$MOTOR"
fi

if [ ! -f "modelos/$MODELO" ]; then
  echo "Descargando el modelo (2,7 GB)..."
  curl -fL --progress-bar -C - -o "modelos/$MODELO.parcial" "$MODELO_URL"
  echo "$MODELO_SHA  modelos/$MODELO.parcial" | sha256sum -c -
  mv "modelos/$MODELO.parcial" "modelos/$MODELO"
fi

echo "Listo. Ahora ejecuta: ./iniciar.sh"
