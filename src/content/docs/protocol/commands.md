---
title: Command reference
description: Full reference for the Type-1 JSON commands the avatar accepts on TCP port 4500 — emotion, microexpression, gesture, gaze, listen, stop, reset, config.
---

The avatar is driven over a single TCP connection on port `4500`. Every frame carries one of two payloads: **Type `0`** is raw PCM audio for lip-sync, **Type `1`** is a UTF-8 JSON command. This page is the complete reference for the Type-1 commands.

- For the wire frame layout and the audio path, see [TCP protocol](/avatardirector-docs/protocol/tcp/).
- For the audio format and lip-sync tuning, see [Lip-sync settings](/avatardirector-docs/protocol/lipsync-settings/).
- For when sessions start/end and how `listen` / `stop` / `reset` interact, see [Session lifecycle](/avatardirector-docs/protocol/session-lifecycle/).

## Framing recap

Each frame is a 5-byte header followed by the payload — there is no newline delimiter, the protocol is length-prefixed:

```
[1 byte: type] [4 bytes: payload length, little-endian int32] [payload]
```

- `type = 0` — raw PCM bytes (48 kHz, signed 16-bit little-endian, mono).
- `type = 1` — UTF-8 JSON. The object must carry a top-level `"type"` string naming the command. Extra fields are command-specific. Malformed JSON or a missing `"type"` is logged and skipped; the connection stays open.

A minimal language-agnostic helper (Python):

```python
import socket, struct, json

def send_command(sock, cmd: dict):
    payload = json.dumps(cmd).encode("utf-8")
    header = struct.pack("<Bi", 0x01, len(payload))  # type 1 (JSON) + LE int32 length
    sock.sendall(header + payload)

def send_audio(sock, pcm: bytes):
    header = struct.pack("<Bi", 0x00, len(pcm))       # type 0 (PCM) + LE int32 length
    sock.sendall(header + pcm)

sock = socket.create_connection(("<host>", "<port>"))
```

In any other language the only thing that matters is the `<Bi>` header — one byte, then a little-endian int32 length — followed by the UTF-8 payload.

## `emotion`

A sustained state. Drives the full-face emotion blend (upper face, mouth, optional body montage) and holds until the next `emotion` or a `reset`.

| Field | Type | Req | Default | Notes |
|---|---|---|---|---|
| `type` | string | required | | `"emotion"` |
| `name` | string | required | | Emotion name or alias (see below). |
| `intensity` | float | optional | `1.0` | Blend strength, `0.0`–`1.0`. |

Nine emotions, each with aliases. **All names are case-insensitive.**

| Emotion | Accepted names |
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

A discrete, timed gesture — fires once, plays through an attack → sustain → decay envelope, and returns to baseline. Use this for punctuation (a brow raise on a question, a small nod on agreement), not for sustained mood.

| Field | Type | Req | Default | Notes |
|---|---|---|---|---|
| `type` | string | required | | `"microexpression"` |
| `name` | string | required | | Expression name. The field `expression` is accepted as an alias for `name`. |
| `intensity` | float | optional | `1.0` | Strength, `0.0`–`1.0`. |
| `duration_ms` | float | optional | `300` | Sustain duration in milliseconds. Total time is attack + sustain + decay (attack/decay are per-expression constants). |

There are **33** built-in microexpressions: **27 facial** (driving ARKit face curves) plus **6 head gestures** (driving head bone rotation).

### Facial expressions (27)

| Name | Zone | Reads as |
|---|---|---|
| `brow_raise` | Brow | Bilateral brow raise. Surprise, emphasis. |
| `brow_furrow` | Brow | Bilateral brow down. Concern, anger, concentration. |
| `brow_raise_left` | Brow | Left brow raise with slight inner lift. Skepticism, curiosity. |
| `brow_raise_right` | Brow | Right brow raise. Mirror of `brow_raise_left`. |
| `eye_squeeze_subtle` | Eyes | Fast bilateral squint. Brief tension flash. |
| `eye_squint_left` | Eyes | Left-side social squint with cheek lift. Knowing look. |
| `eye_squint_right` | Eyes | Right-side social squint. Mirror of left. |
| `eye_squint` | Eyes | Bilateral squint with cheek engagement. Warmth, amusement. |
| `eye_widen` | Eyes | Both eyes widen. Surprise, alarm. |
| `eye_blink_left` | Eyes | Left eye blink. |
| `eye_blink_right` | Eyes | Right eye blink. |
| `eye_blink` | Eyes | Bilateral blink. Natural blink trigger. |
| `smile_slight` | Mouth | Subtle bilateral smile with cheek squint. Warmth, acknowledgment. |
| `smile_broad` | Mouth | Full bilateral smile. Joy, enthusiasm. |
| `frown` | Mouth | Mouth corners down + inner brow up. Sadness, disapproval. |
| `mouth_press` | Mouth | Bilateral lip press. Restraint, deliberation. |
| `mouth_press_left` | Mouth | Left-only lip press. Asymmetric contemplation. |
| `mouth_press_right` | Mouth | Right-only lip press. Mirror. |
| `jaw_drop` | Jaw | Softened jaw/lip opening + eyes widen. Shock, astonishment. |
| `breath_gasp` | Jaw | Breath-timed lip part with jaw/nose/cheek/brow accompaniment. Rare inhale/gasp. |
| `chin_quirk` | Mouth | Jaw offset + one-sided mouth stretch + cheek puff. Subtle tell. |
| `lip_compress_asymm` | Mouth | Left-dominant lip compression. Evaluation, restraint. |
| `lip_bite` | Mouth | Lower lip rolls inward. Physical restraint. Idle only (suppressed during speech). |
| `nose_sneer` | Nose | Bilateral nostril flare. Disgust, exertion. |
| `cheek_puff` | Cheek | Bilateral cheek puff. Exasperation, thinking. |
| `empathy` | Compound | Inner brow up + slight smile + eye squint. Compassion, understanding. |
| `tension` | Compound | Brow down + mouth stretch + eye squint. Stress, discomfort. |

### Head gestures (6)

Same `microexpression` command, but these drive head bone rotation instead of face curves.

| Name | Motion | Reads as |
|---|---|---|
| `nod_small` | Nod, 8° | Acknowledgment, agreement. |
| `nod_large` | Nod, 15° | Strong agreement, emphasis. |
| `shake` | 12° yaw, 3 oscillations | Disagreement, negation. |
| `tilt` | Tilt right, 10° | Curiosity, interest. |
| `tilt_left` | Tilt left, 10° | Empathic lean, curiosity. |
| `tilt_right` | Tilt right, 10° | Mirror of `tilt_left`. |

```json
{ "type": "microexpression", "name": "brow_raise", "intensity": 0.7, "duration_ms": 500 }
{ "type": "microexpression", "name": "nod_small", "intensity": 0.5, "duration_ms": 400 }
```

## `anim_gesture`

Plays a montage-based body/head animation. **The gesture names are project-defined** — each name must be mapped to a montage in the character Blueprint in the editor. A name with no mapping is a silent no-op, not an error. Ask whoever set up the character for the configured list.

> **Setup required — not native.** Unlike emotions and microexpressions (which are native to MetaHuman and need no setup), full-body montages require project setup and the montage assets are **not bundled with the plugin**. You supply your own montages and map them on your character; the demo project includes example mappings to build from.

| Field | Type | Req | Default | Notes |
|---|---|---|---|---|
| `type` | string | required | | `"anim_gesture"` |
| `name` | string | required | | Must match a configured gesture name. |
| `intensity` | float | optional | `1.0` | Play-rate multiplier, `0.1`–`5.0`. |

The names below are **examples from the demo** — your project may map different ones:

```json
{ "type": "anim_gesture", "name": "wave", "intensity": 1.0 }
{ "type": "anim_gesture", "name": "greet" }
```

## `look_at`

Points the avatar's gaze at normalized screen coordinates. `0.0` is the left/top edge, `1.0` the right/bottom edge.

| Field | Type | Req | Default | Notes |
|---|---|---|---|---|
| `type` | string | required | | `"look_at"` |
| `x` | float | optional | `0.5` | Horizontal, `0.0`–`1.0`. |
| `y` | float | optional | `0.5` | Vertical, `0.0`–`1.0`. |
| `mode` | string | optional | *current* | `head_only` / `realistic` / `eyes_only`, case-insensitive. Omit to keep the current mode. |

The minimal `{ "type":"look_at", "x":.., "y":.. }` form (no `mode`) takes a fast path that skips full JSON parsing — it is built for **60 Hz gaze streaming**. Include `mode` only when you actually need to change it.

A `look_at` command overrides the autonomous gaze FSM for `auto_gaze_override_duration` seconds (default `5`). When the override expires, autonomous gaze resumes.

```json
{ "type": "look_at", "x": 0.5, "y": 0.5 }
{ "type": "look_at", "x": 0.3, "y": 0.6, "mode": "eyes_only" }
```

## `stop` / `reset`

Both target one subsystem or all of them. The difference: **`stop` freezes the subsystem at its current value; `reset` returns it to default.** They share the same `target` values.

| Field | Type | Req | Default | Notes |
|---|---|---|---|---|
| `type` | string | required | | `"stop"` or `"reset"` |
| `target` | string | optional | `""` (all) | Subsystem to act on. |

| `target` | Affects |
|---|---|
| `speaking` | Audio playback / lip-sync. |
| `emotion` | Emotion curve updates. |
| `expression` | Microexpression curve output. |
| `gesture` | Active anim gesture montage. |
| `gaze` | Gaze tracking. |
| `head` | Head rotation updates. |
| `moving` | Composite: `gaze` + `gesture` + `head` at once. |
| `""` (omitted) | Everything above. |

```json
{ "type": "stop" }
{ "type": "stop", "target": "speaking" }
{ "type": "reset" }
{ "type": "reset", "target": "gaze" }
```

See [Session lifecycle](/avatardirector-docs/protocol/session-lifecycle/) for how `stop` / `reset` fit into a full conversation turn.

## `listen`

Enters listening mode — the "the user is talking, the avatar is paying attention" posture. It anchors gaze to the camera, runs one attentive micro-sequence (a subtle head tilt / brow raise / eye saccade choreography), and suppresses the autonomous gaze drift while it holds.

| Field | Type | Req | Notes |
|---|---|---|---|
| `type` | string | required | `"listen"` |

Listening mode **does not** touch lip-sync, audio, emotions, or microexpressions — those keep running. It **auto-exits the moment new audio arrives**, so you usually do not send an explicit exit. To leave listening without sending audio (e.g. the user's turn timed out), send:

```json
{ "type": "listen" }
```
```json
{ "type": "config", "key": "listening_mode", "value": 0 }
```

`{ "type":"config", "key":"listening_mode", "value":1 }` is equivalent to sending `listen`.

## `config`

Changes a runtime configuration value. General shape: `{ "type":"config", "key":<key>, "value":<value> }`. Boolean keys take `1` / `0`. Some keys need extra fields (`emotion`, `category`, `name`).

```json
{ "type": "config", "key": "look_at_head_speed", "value": 8.0 }
{ "type": "config", "key": "lipsync_chunk_size", "value": 480 }
```

There are roughly fifty config keys — lip-sync, emotion-mouth influence, idle behaviors, gaze, rendering, GPU quality presets, and an allowlisted CVar passthrough. The full catalog (types, defaults, ranges, extra fields) lives on its own page: **[Runtime config](/avatardirector-docs/protocol/runtime-config/)**.

## Complete example

A full "hello world" turn: set a base emotion, punctuate with a microexpression, stream the TTS audio, then drop into listening mode.

```python
import socket, struct, json

def send_command(sock, cmd):
    payload = json.dumps(cmd).encode("utf-8")
    sock.sendall(struct.pack("<Bi", 0x01, len(payload)) + payload)

def send_audio(sock, pcm):
    sock.sendall(struct.pack("<Bi", 0x00, len(pcm)) + pcm)

sock = socket.create_connection(("<host>", "<port>"))

# 1. Base emotion (sustained)
send_command(sock, {"type": "emotion", "name": "happy"})

# 2. Punctuate the greeting with a microexpression
send_command(sock, {"type": "microexpression", "name": "brow_raise",
                    "intensity": 0.7, "duration_ms": 400})

# 3. Stream the TTS audio (already PCM 48 kHz / 16-bit / mono / LE).
#    Arrival of the first chunk auto-transitions the avatar to Speaking.
for i in range(0, len(pcm), 4096):
    send_audio(sock, pcm[i:i + 4096])

# 4. After the turn, drop into listening mode (auto-exits when audio returns)
send_command(sock, {"type": "listen"})
```

You never send a "start speaking" command — audio arrival drives the state machine. After audio stops, the avatar returns to Idle on its own.
