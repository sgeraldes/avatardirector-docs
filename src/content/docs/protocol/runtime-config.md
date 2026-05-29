---
title: Runtime config
description: Catalog of TCP config keys grouped by feature area — what each key does, its type, range, and default.
---

The `config` command streams tunable values to the avatar at runtime. Send a JSON command and the matching property updates immediately — no restart, no editor round-trip. This page is the catalog of every key, grouped by feature area.

## Schema

Send via type-1 JSON:

```json
{"type":"config","key":"<name>","value":<v>}
```

Some keys need an extra field alongside `key` and `value`:

- `emotion` — for per-emotion mouth overrides.
- `category` — for per-category idle-behavior toggles.
- `name` — for the `cvar` passthrough.

All keys take effect live on the next frame unless noted as **session-init** (applies on the next utterance) or **next-utterance**. Unknown keys are logged and skipped; out-of-range values are clamped to the documented bounds and logged.

> These keys can also be set as defaults on the AvatarDirector component in the editor's Details panel — you have the `.uproject` and can configure the component directly. The TCP `config` command is the runtime path for changing them without a restart. Component defaults reapply on the next play session; runtime `config` changes do not persist.

## Lip-sync

Brief table — the full treatment (model selection, performance/CPU budget, recommended starting profile, failure modes) lives on [Lip-sync settings](/avatardirector-docs/protocol/lipsync-settings/).

| Key | Type / Range | Default | What it does |
|---|---|---|---|
| `lipsync_model_mode` | `"standard"` / `"original"` / `"mood"` | `standard` | Model family. Standard = fastest; Original = highest quality, more CPU; Mood = mood-conditioned. **Next-utterance** (rebuilds the ONNX session). |
| `lipsync_optimization` | `"highly_optimized"` / `"semi_optimized"` / `"original"` | — | Quality-vs-CPU tier, Standard mode only. **Next-utterance**. |
| `lipsync_chunk_size` | int, `[80, 1600]` samples | `640` (cloud) / `160` (plugin) | Audio chunk size fed to the generator. Larger = less CPU, marginally less responsive mouth. Live-writable. |
| `lipsync_intra_threads` | int, `0` = auto | `2` (cloud) / `0` | ONNX intra-op thread pool. **Session-init**. |
| `lipsync_inter_threads` | int, `0` = auto | `1` (cloud) / `0` | ONNX inter-op thread pool. **Session-init**. |
| `lipsync_mood` | mood string | `neutral` | Mood label (Mood model only): `neutral / happy / sad / disgust / anger / surprise / fear / confident / excited / bored / playful / confused`. |
| `lipsync_mood_intensity` | float, `0.0 – 1.0` | `1.0` | How strongly the mood biases the mouth/face. 0 = effectively neutral. |
| `lipsync_lookahead_ms` | int, `20 – 200` (multiple of 20) | `80` | Lip-sync lookahead. Higher = better sync, more latency. |
| `lipsync_output_type` | `"full_face"` / `"mouth_only"` | `full_face` | Mouth-only is cheaper if you don't need brow/eye/cheek output from the lip-sync. |
| `lipsync_jaw_open_scale` | float, `0.0 – 2.0` | `1.0` | Multiplies the jaw-open curve after the generator writes it. Use < 1 to dampen wide-mouth on loud TTS. Live. |
| `lipsync_tongue_out_scale` | float, `0.0 – 2.0` | `1.0` | Multiplies the tongue-out curve. Use < 1 if tongue protrusion looks exaggerated up close. Live. |
| `lipsync_max_buffer` | int, `[1600, 48000]` samples | plugin default | Maximum lip-sync buffer size. **Session-init**. |

## Emotion & mouth influence

How much of an emotion's mouth-shape bleeds through, per state, and how fast those curves blend. Override keys need an `emotion` field.

| Key | Type / Range | Default | What it does |
|---|---|---|---|
| `emotion_mouth_speaking` | float, `0.0 – 1.0` | — | Global emotion-mouth influence while speaking (lower keeps the mouth owned by lip-sync). |
| `emotion_mouth_idle` | float, `0.0 – 1.0` | — | Global emotion-mouth influence while idle. |
| `emotion_mouth_override_speaking` | float, `0.0 – 1.0` + `emotion` | — | Per-emotion mouth influence while speaking. Requires the `emotion` field. |
| `emotion_mouth_override_idle` | float, `0.0 – 1.0` + `emotion` | — | Per-emotion mouth influence while idle. Requires the `emotion` field. |
| `mouth_influence_blend_speed` | float | — | How fast the emotion-mouth influence ramps in/out. |
| `idle_mouth_suppression_blend_speed` | float | — | How fast the idle mouth-suppression filter blends. |
| `emotion_curve_blend_speed` | float | — | How fast emotion face curves blend between emotions. |

Example:

```json
{"type":"config","key":"emotion_mouth_override_speaking","emotion":"surprised","value":0.40}
```

## Microexpression & head gesture

| Key | Type / Range | Default | What it does |
|---|---|---|---|
| `microexpression_intensity_scale` | float | — | Global multiplier on all microexpression intensities. |
| `head_gesture_intensity_scale` | float | — | Global multiplier on head-gesture (nod/shake/tilt) amplitudes. |
| `head_rotation_interp_speed` | float | — | Interpolation speed for head rotation toward its target. |
| `anim_gesture_head_return_speed` | float | — | How fast the head returns to neutral after a gesture montage. |
| `gesture_montage_blend_out_time` | float (seconds) | — | Blend-out time when a body/head gesture montage ends. |

## Idle variation

Small ambient motion while idle (head sway, blinking). For the autonomous "signs of life" scheduler (`idle_behavior_*`, `idle_category_enabled`), see the [Idle behaviors](/avatardirector-docs/features/idle-behaviors/) feature page.

| Key | Type / Range | Default | What it does |
|---|---|---|---|
| `idle_variation_enabled` | bool (`0`/`1`) | — | Master toggle for idle variation. |
| `idle_head_sway_amplitude` | float (degrees) | — | Amplitude of the ambient head sway. |
| `idle_head_sway_period` | float (seconds) | — | Period of the head sway cycle. |
| `idle_blink_enabled` | bool (`0`/`1`) | — | Toggle for procedural blinking. |
| `idle_blink_interval_min` | float (seconds) | — | Minimum gap between blinks. |
| `idle_blink_interval_max` | float (seconds) | — | Maximum gap between blinks. |
| `idle_blink_duration_ms` | int (ms) | — | Duration of a single blink. |

## Gaze

Look-at speeds, autonomous gaze, and listening-mode head assist.

| Key | Type / Range | Default | What it does |
|---|---|---|---|
| `look_at_head_speed` | float | — | How fast the head turns toward a look-at target. |
| `look_at_eye_speed` | float | — | How fast the eyes turn toward a look-at target. |
| `look_at_smoothness` | float | — | Smoothing applied to gaze tracking. |
| `look_at_camera_while_speaking` | bool (`0`/`1`) | — | Keep eyes on camera during speech. |
| `eye_movement_disabled` | bool (`0`/`1`) | — | Freeze all eye movement. |
| `always_lock_eyes_to_camera` | bool (`0`/`1`) | — | Hard-lock eyes to camera regardless of state. |
| `autonomous_gaze_enabled` | bool (`0`/`1`) | — | Toggle the autonomous gaze FSM (idle eye drift / saccades). |
| `auto_gaze_override_duration` | float (seconds) | `5.0` | How long a `look_at` command overrides autonomous gaze. |
| `listening_mode` | bool (`0`/`1`) | — | Enter/exit listening mode. `0` exits manually (also auto-exits on new audio). |
| `listen_head_assist_enabled` | bool (`0`/`1`) | — | Add subtle head motion to gaze while listening. |
| `listen_head_assist_max_yaw` | float (degrees) | — | Maximum yaw the listen head-assist applies. |
| `listen_head_assist_dead_zone` | float (degrees) | — | Angle below which head-assist does nothing. |
| `listen_head_assist_full_angle` | float (degrees) | — | Angle at which head-assist reaches full strength. |

## Render / quality / system

| Key | Type / Range | Default | What it does |
|---|---|---|---|
| `debug_overlay` | bool (`0`/`1`) | `0` | Show/hide the diagnostic overlay (TCP/audio/command/warning panels). Off in every build. |
| `max_fps` | int (FPS) | `30` (cloud) | Render frame-rate cap. |
| `ray_tracing` | bool (`0`/`1`) | — | Toggle ray tracing. |
| `resolution` | percentage (int) **or** `{"width":W,"height":H}` | — | Screen percentage or explicit render resolution. |
| `quality_preset` | `"server_t4"` / `"server_a10g"` / `"local_dev"` | — | Applies a batch of CVars tuned for the GPU class. |
| `cvar` | value + `name` | — | Set an arbitrary engine CVar. Allowlisted CVar names only; anything else is rejected and logged. Requires the `name` field. |
| `transition_duration` | float (seconds) | — | Duration of state-transition crossfades. |

Examples:

```json
{"type":"config","key":"quality_preset","value":"server_t4"}
{"type":"config","key":"resolution","value":{"width":720,"height":1280}}
{"type":"config","key":"cvar","name":"r.ScreenPercentage","value":75}
```

## Larger subsystems — see their feature pages

These keys exist and are streamable, but the full key tables live on the dedicated feature pages:

- **Humane Motion** (`humane_*`) — breathing, micro-saccades, idle face strength, eye/head interp. [Humane Motion](/avatardirector-docs/features/humane-motion/).
- **Idle behaviors** (`idle_behavior_*`, `idle_category_enabled`) — the autonomous "signs of life" scheduler. [Idle behaviors](/avatardirector-docs/features/idle-behaviors/).
- **Body idle** (`body_idle_*`, `zenblink_*`) — body sway, weight shifts, and blink/head-movement integration. [Body idle](/avatardirector-docs/features/body-idle/).

## Forward-compatibility

`lipsync_feed_mode` is accepted as a forward-compatible flag for a future synchronized-playback optimization. Backends can safely ignore it today — it has no effect on the current build.

## Related

- [Lip-sync settings](/avatardirector-docs/protocol/lipsync-settings/) — full lip-sync key reference and recommended profile.
- [TCP protocol](/avatardirector-docs/protocol/tcp/) — wire format and command list.
- [Session lifecycle](/avatardirector-docs/protocol/session-lifecycle/) — state machine and utterance boundaries.
