# IA local

## De qué se trata

Este proyecto es un ensayo para responder una pregunta sencilla: **¿qué tal funciona una inteligencia
artificial corriendo en mi propio computador?**

Los asistentes de IA más conocidos funcionan en servidores de una empresa: cada mensaje viaja por internet
y, si se integran en un programa, se paga por uso. Aquí es al revés: el modelo se descarga una vez y
trabaja en el equipo.

- **Sin costo por mensaje** y sin cuentas ni claves.
- **Privado:** las conversaciones no salen del computador.
- **Sin internet**, después de la descarga.

A cambio, es un modelo mucho más pequeño que los comerciales: escribe más despacio y se equivoca más.
Sirve para aprender, experimentar y tareas sencillas.

## Qué incluye

| Archivo | Para qué sirve |
|---|---|
| `descargar.sh` | Baja el motor y el modelo, y comprueba que llegaron intactos |
| `iniciar.sh` | Enciende la IA, con un chat para el navegador |
| `probar.py` | Le hace preguntas de ejemplo y mide la velocidad |

- **Modelo:** [Qwen3.5 4B](https://huggingface.co/unsloth/Qwen3.5-4B-GGUF), versión comprimida Q4_K_M.
- **Motor:** [llama.cpp](https://github.com/ggml-org/llama.cpp).

El modelo y el motor no están en el repositorio porque pesan 2,8 GB; los baja `descargar.sh`.

## Cómo usarlo

Hecho para Linux de 64 bits (Intel o AMD), con `curl` y Python 3. Necesita 3 GB libres en disco y unos 8 GB de RAM.

```bash
./descargar.sh   # una sola vez: 2,8 GB
./iniciar.sh     # deja esta terminal abierta; se apaga con Ctrl+C
```

Abre <http://localhost:8081> y conversa.

**Para que conteste más rápido:** en el cuadro del mensaje, cambia "Medium" por "Off". Así responde
directo, sin "pensar" antes. El navegador recuerda la elección.

Para hacerle preguntas de ejemplo y medir la velocidad, en otra terminal:

```bash
./probar.py
./probar.py "Tu pregunta"
```

## Resultados

Portátil con Intel Core i5-13450HX, 14 GB de RAM y NVIDIA RTX 3050 de 6 GB (24 de diciembre de 2026):

| Dónde corre | Velocidad al escribir (tokens por segundo) |
|---|---|
| Procesador, 6 hilos | 11 |
| Tarjeta NVIDIA | 5 |
| Gráfica integrada Intel | 3 |

En el procesador, cada pregunta corta de ejemplo tardó entre 2 y 9 segundos.

La NVIDIA rinde por debajo de lo esperado: durante la prueba su memoria se quedó en 810 MHz,
de un máximo de 7001 MHz. La causa está sin resolver. Para usarla de todos modos: `TARJETA=1 ./iniciar.sh`.

En calidad, acertó una cuenta sencilla y la capital de Caldas, y escribió una función correcta de Python.
Pero **inventa datos con seguridad**: al describir Manizales dio una fecha de fundación
equivocada (dijo 1865; fue en 1849). Hay que verificar lo que afirma.

## Seguridad

La IA escucha solo en `127.0.0.1`: no se puede entrar desde otros equipos, y otras páginas web
abiertas en el navegador no pueden usarla.
