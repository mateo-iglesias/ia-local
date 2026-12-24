#!/usr/bin/env bash
# Enciende la IA. Solo se puede usar desde este computador (127.0.0.1).
set -euo pipefail
cd "$(dirname "$0")"

PUERTO="${PUERTO:-8081}"
SERVIDOR="$(find motor -name llama-server -print -quit 2>/dev/null || true)"
MODELO=modelos/Qwen3.5-4B-Q4_K_M.gguf

if [ -z "$SERVIDOR" ] || [ ! -f "$MODELO" ]; then
  echo "Falta el motor o el modelo. Ejecuta primero: ./descargar.sh" >&2
  exit 1
fi

if curl -s -o /dev/null --max-time 2 "http://127.0.0.1:$PUERTO/health"; then
  echo "Ya hay un programa encendido en http://localhost:$PUERTO (seguramente la IA). Ábrelo en el navegador."
  exit 0
fi

# Usa el procesador, que en el equipo de prueba fue el doble de rápido que la tarjeta.
# Para probar con la tarjeta NVIDIA: TARJETA=1 ./iniciar.sh
DISPOSITIVO=none
if [ "${TARJETA:-0}" = 1 ]; then
  DISPOSITIVO="$("$SERVIDOR" --list-devices 2>/dev/null | awk -F: '/NVIDIA/ {gsub(/ /, "", $1); print $1; exit}' || true)"
  if [ -z "$DISPOSITIVO" ]; then
    echo "No encontré una tarjeta NVIDIA. Ejecuta ./iniciar.sh sin TARJETA=1" >&2
    exit 1
  fi
fi

echo "Abre http://localhost:$PUERTO en el navegador. Para apagar: Ctrl+C"
exec "$SERVIDOR" --model "$MODELO" --host 127.0.0.1 --port "$PUERTO" \
  --cors-origins "http://localhost:$PUERTO" \
  --device "$DISPOSITIVO" --ctx-size 8192 --parallel 1 --reasoning-budget 0 "$@"
