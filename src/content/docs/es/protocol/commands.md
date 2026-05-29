---
title: "Referencia de comandos"
description: Referencia completa de los comandos JSON Type-1 que acepta el avatar por TCP 4500 — emotion, microexpression, gesture, gaze, listen, stop, reset, config.
---

El avatar se controla por una sola conexión TCP en el puerto `4500`. Cada frame lleva uno de dos payloads: **Type `0`** es audio PCM crudo para lip-sync, **Type `1`** es un comando JSON UTF-8. Esta página es la referencia completa de los comandos Type-1.

- Para el layout del frame y el path de audio, ver [Protocolo TCP](/avatardirector-docs/es/protocol/tcp/).
- Para el formato de audio y el tuning de lip-sync, ver [Configuración de lip-sync](/avatardirector-docs/es/protocol/lipsync-settings/).
- Para cuándo arrancan/terminan las sesiones y cómo se relacionan `listen` / `stop` / `reset`, ver [Ciclo de vida de la sesión](/avatardirector-docs/es/protocol/session-lifecycle/).

## Recap del framing

Cada frame es un header de 5 bytes seguido del payload — no hay delimitador de newline, el protocolo es length-prefixed:

```
[1 byte: type] [4 bytes: largo del payload, int32 little-endian] [payload]
```

- `type = 0` — bytes PCM crudos (48 kHz, 16-bit signed little-endian, mono).
- `type = 1` — JSON UTF-8. El objeto tiene que llevar un campo top-level `"type"` con el nombre del comando. Los campos extra son específicos de cada comando. JSON malformado o sin `"type"` se loguea y se descarta; la conexión queda abierta.

Helper mínimo agnóstico de lenguaje (Python):

```python
import socket, struct, json

def send_command(sock, cmd: dict):
    payload = json.dumps(cmd).encode("utf-8")
    header = struct.pack("<Bi", 0x01, len(payload))  # type 1 (JSON) + largo int32 LE
    sock.sendall(header + payload)

def send_audio(sock, pcm: bytes):
    header = struct.pack("<Bi", 0x00, len(pcm))       # type 0 (PCM) + largo int32 LE
    sock.sendall(header + pcm)

sock = socket.create_connection(("<host>", "<port>"))
```

En cualquier otro lenguaje lo único que importa es el header `<Bi>` — un byte, después un int32 little-endian con el largo — seguido del payload UTF-8.

## `emotion`

Estado sostenido. Maneja el blend de emoción de cara completa (cara superior, boca, montage de cuerpo opcional) y se mantiene hasta el próximo `emotion` o un `reset`.

| Campo | Tipo | Req | Default | Notas |
|---|---|---|---|---|
| `type` | string | requerido | | `"emotion"` |
| `name` | string | requerido | | Nombre de emoción o alias (ver abajo). |
| `intensity` | float | opcional | `1.0` | Fuerza del blend, `0.0`–`1.0`. |

Nueve emociones, cada una con aliases. **Todos los nombres son case-insensitive.**

| Emoción | Nombres aceptados |
|---|---|
| Neutral | `neutral`, `idle`, `default` |
| Happy | `happy`, `joy` |
| Sad | `sad`, `sadness` |
| Angry | `angry`, `anger` |
| Surprised | `surprised`, `surprise` |
| Disgusted | `disgusted`, `disgust` |
| Fearful | `fearful`, `fear` |
| Thinking | `thinking`, `pensive` |
| Excited | `excited`, `very_happy`, `thrilled`, `elated` |

```json
{ "type": "emotion", "name": "happy" }
{ "type": "emotion", "name": "thinking", "intensity": 0.7 }
```

## `microexpression`

Gesto discreto con duración — se dispara una vez, corre un envelope attack → sustain → decay y vuelve a baseline. Úsenlo para puntuar (un brow raise en una pregunta, un nod chico en acuerdo), no para sostener un humor.

| Campo | Tipo | Req | Default | Notas |
|---|---|---|---|---|
| `type` | string | requerido | | `"microexpression"` |
| `name` | string | requerido | | Nombre de la expresión. El campo `expression` se acepta como alias de `name`. |
| `intensity` | float | opcional | `1.0` | Fuerza, `0.0`–`1.0`. |
| `duration_ms` | float | opcional | `300` | Duración del sustain en milisegundos. El tiempo total es attack + sustain + decay (attack/decay son constantes por expresión). |

Hay **33** microexpresiones built-in: **27 faciales** (manejan curvas ARKit de cara) más **6 gestos de cabeza** (manejan rotación del hueso de cabeza).

### Expresiones faciales (27)

| Nombre | Zona | Lee como |
|---|---|---|
| `brow_raise` | Brow | Levantada bilateral de cejas. Sorpresa, énfasis. |
| `brow_furrow` | Brow | Cejas bajas bilateral. Preocupación, enojo, concentración. |
| `brow_raise_left` | Brow | Ceja izquierda arriba con leve lift interno. Escepticismo, curiosidad. |
| `brow_raise_right` | Brow | Ceja derecha arriba. Espejo de `brow_raise_left`. |
| `eye_squeeze_subtle` | Eyes | Squint bilateral rápido. Flash breve de tensión. |
| `eye_squint_left` | Eyes | Squint social del lado izquierdo con cheek lift. Mirada cómplice. |
| `eye_squint_right` | Eyes | Squint social del lado derecho. Espejo del izquierdo. |
| `eye_squint` | Eyes | Squint bilateral con mejillas. Calidez, diversión. |
| `eye_widen` | Eyes | Ambos ojos se abren. Sorpresa, alarma. |
| `eye_blink_left` | Eyes | Parpadeo ojo izquierdo. |
| `eye_blink_right` | Eyes | Parpadeo ojo derecho. |
| `eye_blink` | Eyes | Parpadeo bilateral. Trigger de blink natural. |
| `smile_slight` | Mouth | Sonrisa bilateral sutil con cheek squint. Calidez, reconocimiento. |
| `smile_broad` | Mouth | Sonrisa bilateral completa. Alegría, entusiasmo. |
| `frown` | Mouth | Comisuras hacia abajo + ceja interna arriba. Tristeza, desaprobación. |
| `mouth_press` | Mouth | Presión bilateral de labios. Contención, deliberación. |
| `mouth_press_left` | Mouth | Presión solo del lado izquierdo. Contemplación asimétrica. |
| `mouth_press_right` | Mouth | Presión solo del lado derecho. Espejo. |
| `jaw_drop` | Jaw | Apertura suavizada de mandíbula/labios + ojos abiertos. Shock, asombro. |
| `breath_gasp` | Jaw | Apertura de labios con tiempo de respiración + mandíbula/nariz/mejilla/ceja. Inhale/gasp raro. |
| `chin_quirk` | Mouth | Offset de mandíbula + estiramiento de boca de un lado + cheek puff. Tell sutil. |
| `lip_compress_asymm` | Mouth | Compresión de labios dominante a la izquierda. Evaluación, contención. |
| `lip_bite` | Mouth | Labio inferior se mete hacia adentro. Señal de contención física. Solo idle (suprimido durante el habla). |
| `nose_sneer` | Nose | Aleteo nasal bilateral. Asco, esfuerzo. |
| `cheek_puff` | Cheek | Cachetes inflados bilateral. Hartazgo, pensar. |
| `empathy` | Compound | Ceja interna arriba + sonrisa leve + eye squint. Compasión, entendimiento. |
| `tension` | Compound | Ceja baja + estiramiento de boca + eye squint. Estrés, incomodidad. |

### Gestos de cabeza (6)

Mismo comando `microexpression`, pero estos manejan rotación del hueso de cabeza en vez de curvas de cara.

| Nombre | Movimiento | Lee como |
|---|---|---|
| `nod_small` | Nod, 8° | Reconocimiento, acuerdo. |
| `nod_large` | Nod, 15° | Acuerdo fuerte, énfasis. |
| `shake` | 12° yaw, 3 oscilaciones | Desacuerdo, negación. |
| `tilt` | Tilt a la derecha, 10° | Curiosidad, interés. |
| `tilt_left` | Tilt a la izquierda, 10° | Inclinación empática, curiosidad. |
| `tilt_right` | Tilt a la derecha, 10° | Espejo de `tilt_left`. |

```json
{ "type": "microexpression", "name": "brow_raise", "intensity": 0.7, "duration_ms": 500 }
{ "type": "microexpression", "name": "nod_small", "intensity": 0.5, "duration_ms": 400 }
```

## `anim_gesture`

Reproduce un montage de animación de cuerpo/cabeza. **Los nombres de gesto son definidos por el proyecto** — cada nombre tiene que estar mapeado a un montage en el Blueprint del personaje, en el editor. Un nombre sin mapeo es un no-op silencioso, no un error. Pidan la lista de nombres configurados a quien armó el personaje.

> **Necesita setup — no es nativo.** A diferencia de las emociones y microexpresiones (que son nativas de MetaHuman y no necesitan setup), los montages de cuerpo completo requieren setup en el proyecto y los assets de montage **no vienen incluidos en el plugin**. Vos aportás tus propios montages y los mapeás en tu personaje; el proyecto demo incluye mapeos de ejemplo para arrancar.

| Campo | Tipo | Req | Default | Notas |
|---|---|---|---|---|
| `type` | string | requerido | | `"anim_gesture"` |
| `name` | string | requerido | | Tiene que coincidir con un nombre de gesto configurado. |
| `intensity` | float | opcional | `1.0` | Multiplicador de play-rate, `0.1`–`5.0`. |

Los nombres de abajo son **ejemplos del demo** — su proyecto puede mapear otros:

```json
{ "type": "anim_gesture", "name": "wave", "intensity": 1.0 }
{ "type": "anim_gesture", "name": "greet" }
```

## `look_at`

Apunta la mirada del avatar a coordenadas normalizadas de pantalla. `0.0` es el borde izquierdo/superior, `1.0` el derecho/inferior.

| Campo | Tipo | Req | Default | Notas |
|---|---|---|---|---|
| `type` | string | requerido | | `"look_at"` |
| `x` | float | opcional | `0.5` | Horizontal, `0.0`–`1.0`. |
| `y` | float | opcional | `0.5` | Vertical, `0.0`–`1.0`. |
| `mode` | string | opcional | *actual* | `head_only` / `realistic` / `eyes_only`, case-insensitive. Omitir para mantener el modo actual. |

La forma mínima `{ "type":"look_at", "x":.., "y":.. }` (sin `mode`) entra por un fast-path que se saltea el parseo JSON completo — está hecha para **streaming de gaze a 60 Hz**. Incluyan `mode` solo cuando realmente lo necesiten cambiar.

Un comando `look_at` pisa al FSM de gaze autónomo por `auto_gaze_override_duration` segundos (default `5`). Cuando el override expira, el gaze autónomo vuelve.

```json
{ "type": "look_at", "x": 0.5, "y": 0.5 }
{ "type": "look_at", "x": 0.3, "y": 0.6, "mode": "eyes_only" }
```

## `stop` / `reset`

Los dos apuntan a un subsistema o a todos. La diferencia: **`stop` congela el subsistema en su valor actual; `reset` lo vuelve al default.** Comparten los mismos valores de `target`.

| Campo | Tipo | Req | Default | Notas |
|---|---|---|---|---|
| `type` | string | requerido | | `"stop"` o `"reset"` |
| `target` | string | opcional | `""` (todo) | Subsistema sobre el que actúa. |

| `target` | Afecta |
|---|---|
| `speaking` | Reproducción de audio / lip-sync. |
| `emotion` | Updates de curva de emoción. |
| `expression` | Salida de curva de microexpresión. |
| `gesture` | Montage de anim gesture activo. |
| `gaze` | Tracking de mirada. |
| `head` | Updates de rotación de cabeza. |
| `moving` | Composite: `gaze` + `gesture` + `head` a la vez. |
| `""` (omitido) | Todo lo de arriba. |

```json
{ "type": "stop" }
{ "type": "stop", "target": "speaking" }
{ "type": "reset" }
{ "type": "reset", "target": "gaze" }
```

Ver [Ciclo de vida de la sesión](/avatardirector-docs/es/protocol/session-lifecycle/) para cómo encajan `stop` / `reset` en un turno completo de conversación.

## `listen`

Entra en modo escucha — la postura de "el usuario está hablando, el avatar presta atención". Ancla la mirada a la cámara, corre una micro-secuencia de atención (una coreografía sutil de tilt de cabeza / brow raise / saccade de ojos) y suprime el drift del gaze autónomo mientras se mantiene.

| Campo | Tipo | Req | Notas |
|---|---|---|---|
| `type` | string | requerido | `"listen"` |

El modo escucha **no** toca lip-sync, audio, emociones ni microexpresiones — todo eso sigue corriendo. **Auto-sale apenas llega audio nuevo**, así que normalmente no mandan un exit explícito. Para salir de escucha sin mandar audio (ej. el turno del usuario hizo timeout), manden:

```json
{ "type": "listen" }
```
```json
{ "type": "config", "key": "listening_mode", "value": 0 }
```

`{ "type":"config", "key":"listening_mode", "value":1 }` es equivalente a mandar `listen`.

## `config`

Cambia un valor de configuración en runtime. Forma general: `{ "type":"config", "key":<clave>, "value":<valor> }`. Las claves booleanas toman `1` / `0`. Algunas claves necesitan campos extra (`emotion`, `category`, `name`).

```json
{ "type": "config", "key": "look_at_head_speed", "value": 8.0 }
{ "type": "config", "key": "lipsync_chunk_size", "value": 480 }
```

Hay alrededor de cincuenta claves de config — lip-sync, influencia de emoción en la boca, idle behaviors, gaze, rendering, presets de calidad por GPU, y un passthrough de CVars con allowlist. El catálogo completo (tipos, defaults, rangos, campos extra) vive en su propia página: **[Config en runtime](/avatardirector-docs/es/protocol/runtime-config/)**.

## Ejemplo completo

Un turno completo "hola mundo": setear una emoción base, puntuar con una microexpresión, streamear el audio TTS, y caer en modo escucha.

```python
import socket, struct, json

def send_command(sock, cmd):
    payload = json.dumps(cmd).encode("utf-8")
    sock.sendall(struct.pack("<Bi", 0x01, len(payload)) + payload)

def send_audio(sock, pcm):
    sock.sendall(struct.pack("<Bi", 0x00, len(pcm)) + pcm)

sock = socket.create_connection(("<host>", "<port>"))

# 1. Emoción base (sostenida)
send_command(sock, {"type": "emotion", "name": "happy"})

# 2. Puntuar el saludo con una microexpresión
send_command(sock, {"type": "microexpression", "name": "brow_raise",
                    "intensity": 0.7, "duration_ms": 400})

# 3. Streamear el audio TTS (ya en PCM 48 kHz / 16-bit / mono / LE).
#    La llegada del primer chunk transiciona el avatar a Speaking solo.
for i in range(0, len(pcm), 4096):
    send_audio(sock, pcm[i:i + 4096])

# 4. Al terminar el turno, caer en modo escucha (auto-sale cuando vuelve el audio)
send_command(sock, {"type": "listen"})
```

Nunca mandan un comando "start speaking" — la llegada de audio maneja la máquina de estados. Cuando el audio para, el avatar vuelve a Idle solo.
