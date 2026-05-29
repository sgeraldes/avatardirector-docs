---
title: Body idle
description: A looping idle body animation — weight shifts and sways — that keeps the MetaHuman out of A-pose, with per-state amplitude so the body is calmer while speaking than while idle or listening.
---

Body idle drives a looping idle animation on the MetaHuman body so it doesn't stand frozen in A-pose — subtle weight shifts and sways that make the avatar read as alive. The amplitude is controlled **per state**, so the body can stay calm and out of the way while the avatar is speaking (keeping the focus on the face and lip-sync) and become a bit more active while idle, listening, or emoting.

A play-rate knob lets you slow an over-acted source idle down, and a **cut bone** selector keeps the upper chain (chest, arms, neck, head) still while the lower body animates — so the body idle never fights the avatar's head movement.

## Setup in the editor

You have the `.uproject`, so you configure body idle directly on the **AvatarDirector** component (or the AvatarDirector actor that hosts it) in the editor's **Details** panel. There's nothing to build.

1. Select the AvatarDirector actor in the level. In the **Details** panel, expand the **Director › Body › Idle** category.
2. Turn on **Manage Body Idle** (the `body_idle_enabled` toggle). This is off by default.
3. Set **Body Idle Sequence** to a looping idle animation compatible with the MetaHuman body skeleton. The MetaHuman default idle that ships in the project works out of the box.
4. (Optional) Adjust **Body Idle Cut Bone**, **Body Idle Play Rate**, and the four per-state amplitudes to suit your framing. The defaults are intentionally subtle — tuned for a close-up portrait crop.

The avatar picks up the idle automatically once it binds to the MetaHuman. If your MetaHuman is spawned at runtime rather than placed in the level, that's handled too — the body idle installs when the avatar binds.

> If the MetaHuman body already has its own animation setup (for example a locomotion or state-machine animation), body idle will not overwrite it; you'll see a note in the editor's Output Log. Clear the body's existing animation setup to let body idle take over, or leave **Manage Body Idle** off to keep yours.

## The cut bone

Body idle blends the looping animation against the bind pose, using the **cut bone** as the boundary: bones below the cut animate from the idle, while the cut bone and everything above it (up the chain toward the head) stay still so the avatar's head pipeline owns them without conflict.

| Cut at | Idle drives | Stays still | When to use |
|---|---|---|---|
| `neck_01` | Full body including arms and chest sway | Just neck + head | You want a lively body and only need the head locked. |
| `spine_05` | Legs, hips, full spine, arm root | Clavicles, arms, neck, head | Talking-head with clear arms; the source idle had ugly arm swing. |
| `spine_04` (default) | Legs, hips, lower-mid spine | Upper chest, arms, neck, head | Conservative talking-head avatar that shouldn't fidget. |
| `spine_03` | Legs and hips only | Most of the torso, arms, neck, head | Portrait crop where torso fidget is distracting. |

## Per-state amplitude

The amplitude is a single value the avatar smoothly blends toward a per-state target — `1.0` is the full authored idle, `0.0` is no motion at all (on the bones below the cut). Defaults stay well below `1.0` because the stock MetaHuman idle is large for a close-up.

**Listening takes precedence over everything else** — when the avatar is in listening mode, the listening amplitude is used regardless of state. Otherwise the avatar's state machine drives the value.

| Knob | Default | When applied |
|---|---|---|
| `body_idle_amplitude_idle` | `0.28` | Idle (and not listening) |
| `body_idle_amplitude_speaking` | `0.12` | Speaking (and not listening) |
| `body_idle_amplitude_listening` | `0.10` | Listening (any state) |
| `body_idle_amplitude_emoting` | `0.18` | Emoting (and not listening) |
| `body_idle_amplitude_blend_speed` | `4.0` | Blend speed for transitions between the per-state targets |

## Config keys

Everything above can also be tuned live over TCP as `{"type":"config","key":"<name>","value":<v>}`. This is the runtime path; the editor Details panel is where you bake in the final defaults.

| Key | Range | Default | What it does |
|---|---|---|---|
| `body_idle_enabled` | bool (`0`/`1`) | `0` (off) | Master switch. An off→on edge installs the idle. Switching off does **not** uninstall — set the amplitudes to `0` instead to quiet the body. |
| `body_idle_play_rate` | float, `0.1 – 2.0` | — | Playback-speed multiplier for the idle. Lower if the source idle is over-acted. Live. |
| `body_idle_amplitude_scale` | float | — | Global multiplier applied on top of the per-state amplitude. |
| `body_idle_cut_bone` | string | `spine_04` | Boundary bone. Common values: `spine_04`, `neck_01`, `spine_05`, `spine_03`. Changing this live can cause a visible pop — prefer setting it once at session start. |
| `body_idle_amplitude_idle` | float, `0.0 – 1.0` | `0.28` | Per-state target for Idle. |
| `body_idle_amplitude_listening` | float, `0.0 – 1.0` | `0.10` | Per-state target while listening (overrides Speaking). |
| `body_idle_amplitude_speaking` | float, `0.0 – 1.0` | `0.12` | Per-state target while speaking. |
| `body_idle_amplitude_emoting` | float, `0.0 – 1.0` | `0.18` | Per-state target while emoting. |
| `body_idle_amplitude_blend_speed` | float, `0.5 – 20.0` | `4.0` | How fast the amplitude blends between per-state targets. |

The idle animation asset itself is not changeable over TCP — set it in the editor's Details panel.

## Examples

Enable body idle and slow the source idle down a touch:

```json
{"type":"config","key":"body_idle_enabled","value":1}
{"type":"config","key":"body_idle_play_rate","value":0.7}
```

Keep the body calmer while speaking, livelier while idle:

```json
{"type":"config","key":"body_idle_amplitude_speaking","value":0.1}
{"type":"config","key":"body_idle_amplitude_idle","value":0.3}
```

Tighten the crop — freeze more of the torso for a portrait shot:

```json
{"type":"config","key":"body_idle_cut_bone","value":"spine_03"}
```

## See also

- [Idle behaviors](/avatardirector-docs/features/idle-behaviors/) — face-side liveness microexpressions during Idle.
- [Runtime config](/avatardirector-docs/protocol/runtime-config/) — full catalog of config keys.
