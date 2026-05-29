---
title: Config en runtime
description: Catálogo de claves del comando config TCP agrupadas por área — qué hace cada clave, su tipo, rango y default.
---

El comando `config` manda valores ajustables al avatar en runtime. Mandás un comando JSON y la propiedad correspondiente se actualiza al toque — sin reiniciar, sin pasar por el editor. Esta página es el catálogo de todas las claves, agrupadas por área.

## Esquema

Se manda como JSON type-1:

```json
{"type":"config","key":"<nombre>","value":<v>}
```

Algunas claves necesitan un campo extra además de `key` y `value`:

- `emotion` — para overrides de boca por emoción.
- `category` — para toggles de idle behavior por categoría.
- `name` — para el passthrough de `cvar`.

Todas las claves toman efecto en vivo en el próximo frame salvo que se indiquen como **session-init** (aplica en la próxima utterance) o **next-utterance**. Las claves desconocidas se loguean y se ignoran; los valores fuera de rango se clampean a los límites documentados y se loguean.

> Estas claves también se pueden setear como defaults en el componente AvatarDirector desde el panel Details del editor — tenés el `.uproject` y podés configurar el componente directo. El comando `config` por TCP es el camino de runtime para cambiarlas sin reiniciar. Los defaults del componente se reaplican en cada sesión de play; los cambios por `config` en runtime no persisten.

## Lip-sync

Tabla breve — el tratamiento completo (selección de modelo, budget de CPU, perfil recomendado de arranque, modos de falla) está en [Config de lip-sync](/avatardirector-docs/es/protocol/lipsync-settings/).

| Clave | Tipo / Rango | Default | Qué hace |
|---|---|---|---|
| `lipsync_model_mode` | `"standard"` / `"original"` / `"mood"` | `standard` | Familia de modelo. Standard = más rápido; Original = mejor calidad, más CPU; Mood = condicionado por mood. **Next-utterance** (reconstruye la sesión ONNX). |
| `lipsync_optimization` | `"highly_optimized"` / `"semi_optimized"` / `"original"` | — | Tier calidad-vs-CPU, solo modo Standard. **Next-utterance**. |
| `lipsync_chunk_size` | int, `[80, 1600]` samples | `640` (cloud) / `160` (plugin) | Tamaño del chunk de audio que recibe el generador. Más grande = menos CPU, boca marginalmente menos responsiva. Live. |
| `lipsync_intra_threads` | int, `0` = auto | `2` (cloud) / `0` | Pool intra-op de ONNX. **Session-init**. |
| `lipsync_inter_threads` | int, `0` = auto | `1` (cloud) / `0` | Pool inter-op de ONNX. **Session-init**. |
| `lipsync_mood` | string de mood | `neutral` | Etiqueta de mood (solo modelo Mood): `neutral / happy / sad / disgust / anger / surprise / fear / confident / excited / bored / playful / confused`. |
| `lipsync_mood_intensity` | float, `0.0 – 1.0` | `1.0` | Cuánto sesga el mood la boca/cara. 0 = prácticamente neutral. |
| `lipsync_lookahead_ms` | int, `20 – 200` (múltiplo de 20) | `80` | Lookahead del lip-sync. Más alto = mejor sync, más latencia. |
| `lipsync_output_type` | `"full_face"` / `"mouth_only"` | `full_face` | Mouth-only es más barato si no necesitás salida de cejas/ojos/mejillas del lip-sync. |
| `lipsync_jaw_open_scale` | float, `0.0 – 2.0` | `1.0` | Multiplica la curva de apertura de mandíbula después de que el generador la escribe. Usá < 1 para amortiguar la boca abierta en TTS fuerte. Live. |
| `lipsync_tongue_out_scale` | float, `0.0 – 2.0` | `1.0` | Multiplica la curva de lengua afuera. Usá < 1 si la protrusión de lengua se ve exagerada de cerca. Live. |
| `lipsync_max_buffer` | int, `[1600, 48000]` samples | default del plugin | Tamaño máximo del buffer de lip-sync. **Session-init**. |

## Emoción e influencia en la boca

Cuánto de la forma de boca de una emoción se filtra, por estado, y qué tan rápido blendean esas curvas. Las claves de override necesitan un campo `emotion`.

| Clave | Tipo / Rango | Default | Qué hace |
|---|---|---|---|
| `emotion_mouth_speaking` | float, `0.0 – 1.0` | — | Influencia global de emoción en boca mientras habla (más bajo deja la boca para el lip-sync). |
| `emotion_mouth_idle` | float, `0.0 – 1.0` | — | Influencia global de emoción en boca mientras está idle. |
| `emotion_mouth_override_speaking` | float, `0.0 – 1.0` + `emotion` | — | Influencia de boca por emoción mientras habla. Requiere el campo `emotion`. |
| `emotion_mouth_override_idle` | float, `0.0 – 1.0` + `emotion` | — | Influencia de boca por emoción mientras está idle. Requiere el campo `emotion`. |
| `mouth_influence_blend_speed` | float | — | Qué tan rápido entra/sale la influencia de emoción en boca. |
| `idle_mouth_suppression_blend_speed` | float | — | Qué tan rápido blendea el filtro de supresión de boca en idle. |
| `emotion_curve_blend_speed` | float | — | Qué tan rápido blendean las curvas de cara entre emociones. |

Ejemplo:

```json
{"type":"config","key":"emotion_mouth_override_speaking","emotion":"surprised","value":0.40}
```

## Microexpresión y gestos de cabeza

| Clave | Tipo / Rango | Default | Qué hace |
|---|---|---|---|
| `microexpression_intensity_scale` | float | — | Multiplicador global sobre todas las intensidades de microexpresión. |
| `head_gesture_intensity_scale` | float | — | Multiplicador global sobre las amplitudes de gestos de cabeza (nod/shake/tilt). |
| `head_rotation_interp_speed` | float | — | Velocidad de interpolación de la rotación de cabeza hacia su target. |
| `anim_gesture_head_return_speed` | float | — | Qué tan rápido vuelve la cabeza a neutral después de un montage de gesto. |
| `gesture_montage_blend_out_time` | float (segundos) | — | Tiempo de blend-out cuando termina un montage de gesto de cuerpo/cabeza. |

## Idle variation

Movimiento ambiental chico mientras está idle (head sway, blink). Para el scheduler autónomo de "signos de vida" (`idle_behavior_*`, `idle_category_enabled`), ver la página de feature [Idle behaviors](/avatardirector-docs/es/features/idle-behaviors/).

| Clave | Tipo / Rango | Default | Qué hace |
|---|---|---|---|
| `idle_variation_enabled` | bool (`0`/`1`) | — | Toggle maestro de idle variation. |
| `idle_head_sway_amplitude` | float (grados) | — | Amplitud del head sway ambiental. |
| `idle_head_sway_period` | float (segundos) | — | Período del ciclo de head sway. |
| `idle_blink_enabled` | bool (`0`/`1`) | — | Toggle del blink procedural. |
| `idle_blink_interval_min` | float (segundos) | — | Gap mínimo entre blinks. |
| `idle_blink_interval_max` | float (segundos) | — | Gap máximo entre blinks. |
| `idle_blink_duration_ms` | int (ms) | — | Duración de un blink. |

## Gaze

Velocidades de look-at, gaze autónomo, y head assist del modo escucha.

| Clave | Tipo / Rango | Default | Qué hace |
|---|---|---|---|
| `look_at_head_speed` | float | — | Qué tan rápido gira la cabeza hacia un target de look-at. |
| `look_at_eye_speed` | float | — | Qué tan rápido giran los ojos hacia un target de look-at. |
| `look_at_smoothness` | float | — | Suavizado aplicado al tracking de gaze. |
| `look_at_camera_while_speaking` | bool (`0`/`1`) | — | Mantener los ojos en cámara durante el habla. |
| `eye_movement_disabled` | bool (`0`/`1`) | — | Congelar todo movimiento de ojos. |
| `always_lock_eyes_to_camera` | bool (`0`/`1`) | — | Lock duro de ojos a cámara sin importar el estado. |
| `autonomous_gaze_enabled` | bool (`0`/`1`) | — | Toggle del FSM de gaze autónomo (drift/saccades en idle). |
| `auto_gaze_override_duration` | float (segundos) | `5.0` | Cuánto pisa un comando `look_at` al gaze autónomo. |
| `listening_mode` | bool (`0`/`1`) | — | Entrar/salir del modo escucha. `0` sale manualmente (también auto-sale con audio nuevo). |
| `listen_head_assist_enabled` | bool (`0`/`1`) | — | Agregar movimiento sutil de cabeza al gaze mientras escucha. |
| `listen_head_assist_max_yaw` | float (grados) | — | Yaw máximo que aplica el head assist de escucha. |
| `listen_head_assist_dead_zone` | float (grados) | — | Ángulo por debajo del cual el head assist no hace nada. |
| `listen_head_assist_full_angle` | float (grados) | — | Ángulo en el que el head assist llega a fuerza completa. |

## Render / calidad / sistema

| Clave | Tipo / Rango | Default | Qué hace |
|---|---|---|---|
| `debug_overlay` | bool (`0`/`1`) | `0` | Mostrar/ocultar el overlay de diagnóstico (paneles de TCP/audio/comandos/warnings). Apagado en todos los builds. |
| `max_fps` | int (FPS) | `30` (cloud) | Cap de frame-rate de render. |
| `ray_tracing` | bool (`0`/`1`) | — | Toggle de ray tracing. |
| `resolution` | porcentaje (int) **o** `{"width":W,"height":H}` | — | Screen percentage o resolución de render explícita. |
| `quality_preset` | `"server_t4"` / `"server_a10g"` / `"local_dev"` | — | Aplica un batch de CVars tuneado para la clase de GPU. |
| `cvar` | value + `name` | — | Setea una CVar de engine arbitraria. Solo nombres de CVar en allowlist; cualquier otro se rechaza y se loguea. Requiere el campo `name`. |
| `transition_duration` | float (segundos) | — | Duración de los crossfades de transición de estado. |

Ejemplos:

```json
{"type":"config","key":"quality_preset","value":"server_t4"}
{"type":"config","key":"resolution","value":{"width":720,"height":1280}}
{"type":"config","key":"cvar","name":"r.ScreenPercentage","value":75}
```

## Subsistemas más grandes — ver sus páginas de feature

Estas claves existen y son streamables, pero las tablas completas viven en las páginas de feature dedicadas:

- **Humane Motion** (`humane_*`) — respiración, micro-saccades, fuerza de cara en idle, interp de ojos/cabeza. [Humane Motion](/avatardirector-docs/es/features/humane-motion/).
- **Idle behaviors** (`idle_behavior_*`, `idle_category_enabled`) — el scheduler autónomo de "signos de vida". [Idle behaviors](/avatardirector-docs/es/features/idle-behaviors/).
- **Body idle** (`body_idle_*`, `zenblink_*`) — sway de cuerpo, cambios de peso, e integración de blink/movimiento de cabeza. [Body idle](/avatardirector-docs/es/features/body-idle/).

## Compatibilidad hacia adelante

`lipsync_feed_mode` se acepta como flag forward-compatible para una futura optimización de reproducción sincronizada. Los backends pueden ignorarla sin problema hoy — no tiene efecto en el build actual.

## Relacionado

- [Config de lip-sync](/avatardirector-docs/es/protocol/lipsync-settings/) — referencia completa de claves de lip-sync y perfil recomendado.
- [Protocolo TCP](/avatardirector-docs/es/protocol/tcp/) — formato de cable y lista de comandos.
- [Ciclo de vida de sesión](/avatardirector-docs/es/protocol/session-lifecycle/) — máquina de estados y límites de utterance.
