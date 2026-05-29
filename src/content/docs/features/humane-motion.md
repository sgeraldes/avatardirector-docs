---
title: Humane Motion
description: A subtle liveness layer — breath-timed idle face motion, eye micro-saccades, and listening-mode gaze polish, applied automatically over the optional ZenBlink and ZenDyn plugins.
---

Humane Motion is a subtle liveness layer the avatar applies on its own. It adds breathing-timed idle facial motion, eye micro-saccades, and listening-mode gaze polish so a close-up MetaHuman reads as alive instead of mechanical — without you sending anything new over the wire.

It is **enabled by default**. Existing commands keep working as-is; the new behavior layers on top automatically.

## What it does

- **Breath-timed idle motion.** Instead of a robotic random jaw-open loop, idle mouth movement belongs to respiration. Rare inhale-onset events move lips, jaw, nose, cheeks, and brow together, with a soft attack and decay so they don't read as a mechanical open-close cycle.
- **Eye micro-saccades.** Small, continuous eye movements during idle and speaking keep the gaze from looking frozen. They are automatically suppressed when explicit eye contact owns the eyes (listening / camera lock).
- **Listening gaze polish — "eyes lead, head follows."** When you send `listen`, the eyes acquire the camera quickly on a short natural curve, then keep adjusting while the head turns toward the camera. This avoids the old impression of eyes staring at the center of the face until the head finished rotating.

## How it relates to ZenBlink and ZenDyn

Humane Motion drives the optional [ZenBlink](/avatardirector-docs/features/body-idle/) (breathing, blink, eye/head interpolation, micro-saccades) and ZenDyn (upper-face control, idle/speaking mouth control, expression smoothing) plugins **when they are present**. It talks to them via reflection over the optional plugin, so:

- If those plugins are installed, the Humane Motion keys tune them live.
- If they aren't installed, every Humane Motion call is silently skipped — **zero cost, no error**. The keys are still accepted and clamped; they simply have nothing to drive.

See [Prerequisites → Optional plugins](/avatardirector-docs/prerequisites/) for how ZenBlink and ZenDyn are auto-detected, and the [Runtime config](/avatardirector-docs/protocol/runtime-config/) catalog for every streamable key.

## Disabling it

To turn the whole layer off:

```json
{"type":"config","key":"humane_motion_enabled","value":0}
```

## Config keys

All keys are streamed as type-1 JSON `config` commands and take effect live. Out-of-range values are clamped and logged. Where a default isn't fixed (it depends on the avatar's configured profile or the underlying plugin), it's shown as **—**.

### Master toggle

| Key | Range | Default | What it does |
|---|---|---|---|
| `humane_motion_enabled` | bool (`0`/`1`) | `1` | Master switch for the entire Humane Motion layer. `0` disables breathing, micro-saccades, and the listening gaze polish in one go. |

### Idle face & breathing (ZenBlink)

| Key | Range | Default | What it does |
|---|---|---|---|
| `humane_idle_face_strength` | float | — | Overall strength of the subtle idle facial motion. |
| `humane_breathing_strength` | float | — | Amplitude of the breathing-timed motion. Lower = calmer chest/face rise and fall. |
| `humane_breathing_speed` | float | — | Rate of the breathing cycle. Lower = slower, more relaxed breaths. |
| `humane_blink_interval` | float (seconds) | — | Average gap between automatic blinks. |
| `humane_blink_amplitude` | float | — | How fully the eyelids close on a blink. |

### Micro-saccades (ZenBlink)

| Key | Range | Default | What it does |
|---|---|---|---|
| `humane_micro_saccades_enabled` | bool (`0`/`1`) | `1` | Toggle the small continuous eye movements. Auto-suppressed while explicit eye contact owns the eyes. |
| `humane_micro_saccade_speed_x` | float | — | Horizontal micro-saccade rate. |
| `humane_micro_saccade_speed_y` | float | — | Vertical micro-saccade rate. |
| `humane_micro_saccade_strength_x` | float | — | Horizontal micro-saccade amplitude. |
| `humane_micro_saccade_strength_y` | float | — | Vertical micro-saccade amplitude. |

### Motion smoothing (ZenBlink)

| Key | Range | Default | What it does |
|---|---|---|---|
| `humane_eye_interp_speed` | float | — | Interpolation speed of the eyes toward their target. Higher = snappier; lower = softer. |
| `humane_head_interp_speed` | float | — | Interpolation speed of the head toward its target. |
| `humane_expression_smoothing` | float | — | Smoothing applied to expression curves routed through ZenDyn (higher = more smoothing). |

### Face & mouth control (ZenDyn)

| Key | Range | Default | What it does |
|---|---|---|---|
| `humane_upper_face_control` | float | — | Control boost for the upper-face group (brows, eye region). |
| `humane_mouth_control_idle` | float | — | Mouth/jaw control while idle. Keep low so the idle mouth stays subtle. |
| `humane_mouth_control_speaking` | float | — | Mouth/jaw control while speaking. Keep low so lip-sync stays dominant on the mouth. |

## Tuning examples

**Calmer, slower breathing** — for a relaxed, close-up presenter:

```json
{"type":"config","key":"humane_breathing_strength","value":0.18}
{"type":"config","key":"humane_breathing_speed","value":0.7}
```

**Disable micro-saccades** — if you prefer a steadier gaze:

```json
{"type":"config","key":"humane_micro_saccades_enabled","value":0}
```

**Keep the mouth quiet under lip-sync** — let speech own the mouth on a tight shot:

```json
{"type":"config","key":"humane_mouth_control_speaking","value":0.15}
{"type":"config","key":"humane_expression_smoothing","value":18.0}
```

## Related

- [Runtime config](/avatardirector-docs/protocol/runtime-config/) — full catalog of every streamable `config` key.
- [Prerequisites](/avatardirector-docs/prerequisites/) — how ZenBlink and ZenDyn are auto-detected as optional plugins.
- [TCP protocol](/avatardirector-docs/protocol/tcp/) — wire format and command list.
