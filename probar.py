#!/usr/bin/env python3
"""Le hace preguntas en español a la IA local y mide cuánto tarda.

Uso:  ./probar.py                    (preguntas de ejemplo)
      ./probar.py "Tu pregunta"
"""
import json
import os
import sys
import urllib.error
import urllib.request

URL = f"http://127.0.0.1:{os.environ.get('PUERTO', '8081')}/v1/chat/completions"
PREGUNTAS = [
    "Explica en tres frases qué es una inteligencia artificial local.",
    "Si compro 3 cuadernos de 4.500 pesos y pago con 20.000, ¿cuánto me devuelven?",
    "Escribe un mensaje corto y amable para recordarle a un cliente su cita de mañana a las 3 p. m.",
    "¿Cuál es la capital del departamento de Caldas, en Colombia?",
    "Escribe una función de Python que diga si una palabra es palíndroma.",
]


def preguntar(texto):
    cuerpo = json.dumps({
        "messages": [
            {"role": "system", "content": "Responde siempre en español, de forma clara y breve."},
            {"role": "user", "content": texto},
        ],
        "max_tokens": 500,
    }).encode()
    pedido = urllib.request.Request(URL, cuerpo, {"Content-Type": "application/json"})
    with urllib.request.urlopen(pedido, timeout=300) as respuesta:
        return json.load(respuesta)


def main():
    for pregunta in sys.argv[1:] or PREGUNTAS:
        try:
            datos = preguntar(pregunta)
        except urllib.error.HTTPError as error:
            if error.code == 503:
                sys.exit("La IA todavía está cargando. Espera unos segundos y repite.")
            sys.exit(f"La IA respondió con un error: {error}")
        except urllib.error.URLError as error:
            sys.exit(f"No pude hablar con la IA ({error}). ¿Está encendida? Ejecuta ./iniciar.sh")
        tiempos = datos["timings"]
        segundos = (tiempos["prompt_ms"] + tiempos["predicted_ms"]) / 1000
        print(f"\n> {pregunta}\n{datos['choices'][0]['message']['content'].strip()}")
        print(f"  [{segundos:.1f} s, {tiempos['predicted_per_second']:.0f} tokens por segundo]")


if __name__ == "__main__":
    main()
