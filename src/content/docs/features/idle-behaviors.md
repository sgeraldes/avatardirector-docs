---
title: Idle behaviors
description: Poisson-distributed life-sign microexpressions — swallows, brow quirks, nostril flares, mouth presses, head tilts — that keep the avatar alive while it sits idle between utterances.
---

Idle behaviors are short "life-sign" microexpression sequences that fire at random intervals while the avatar is in the **Idle** state — swallows, brow quirks, nostril flares, mouth presses, small head tilts. They keep the avatar reading as a present, breathing character between utterances instead of a frozen mannequin.

Events are spaced on a Poisson (exponential) distribution around a mean interval, clamped to a min/max bound, so the rhythm feels organic rather than metronomic. On top of that, a slow **energy** sine wave modulates their intensity over a long cycle — the avatar's activity level waxes and wanes, clustering a few quick quirks together and then settling into a quieter stretch.

**Idle behaviors are enabled by default.** No setup is required.

## Categories

Behaviors are grouped into six categories so you can shape the personality — keep a character expressive but stoic by leaving the brow and head-tilt categories on while turning off the more "fidgety" ones.

| Category | What it covers |
|---|---|
| `throat` | Swallows. |
| `nose` | Sniffs, nostril flares. |
| `mouth` | Lip presses, mouth-corner quirks. |
| `brow` | Inner raises, furrows, outer flicks. |
| `headtilt` | Small glances and head tilts. |
| `compound` | Multi-zone sequences that chain several regions together. |

Each category can be toggled independently while the master switch stays on:

```json
{"type":"config","key":"idle_category_enabled","category":"mouth","value":0}
```

Valid category strings (case-insensitive): `throat`, `nose`, `mouth`, `brow`, `headtilt`, `compound`.

## Master toggle

Turn the whole system off or on at runtime:

```json
{"type":"config","key":"idle_behaviors_enabled","value":0}
```

`1` re-enables it. Default is enabled.

## Config keys

All of these stream over TCP as `{"type":"config","key":"<name>","value":<v>}`.

| Key | Range | Default | What it does |
|---|---|---|---|
| `idle_behaviors_enabled` | bool (`0`/`1`) | `1` (enabled) | Master switch for the whole idle-behavior scheduler. |
| `idle_behavior_mean_interval` | float, `2 – 60` (seconds) | `5.0` | Mean seconds between events (center of the Poisson distribution). |
| `idle_behavior_min_interval` | float, `1 – 30` (seconds) | `3.0` | Clamped lower bound on the gap between events. |
| `idle_behavior_max_interval` | float, `5 – 120` (seconds) | `20.0` | Clamped upper bound on the gap between events. |
| `idle_behavior_intensity_scale` | float, `0.0 – 2.0` | `1.0` | Global intensity multiplier. Lower for a calmer character, higher for a livelier one. |
| `idle_behavior_energy_variance` | float, `0.0 – 1.0` | `0.25` | Amplitude of the slow energy sine that varies intensity over time. `0` = constant rate. |
| `idle_behavior_energy_period` | float, `20 – 300` (seconds) | `90.0` | Period of the energy cycle. 60–120 s reads as natural mood swings. |
| `idle_category_enabled` | bool (`0`/`1`), requires `category` | — | Per-category toggle. Needs a `category` field (see above). |

## Interaction with other systems

- **Suppressed during active speech.** Idle behaviors fire in the Idle state, not while the avatar is speaking — they won't fight the lip-sync. When the avatar returns to idle, scheduling resumes.
- **Idle blink and head sway** are separate, always-on liveness systems that run alongside idle behaviors. Idle blink handles procedural blinking; head sway adds an ambient drift to the head. All three combine. The blink and sway keys live in the Idle-variation group of the [Runtime config](/avatardirector-docs/protocol/runtime-config/) catalog.

## Tuning recipes

- **Avatar looks twitchy** — drop `idle_behavior_intensity_scale` to ~`0.5`, raise `idle_behavior_mean_interval` to `8`–`10`, and raise `idle_behavior_min_interval`.
- **Avatar looks dead** — confirm `idle_behaviors_enabled` is `1` and that at least one category is enabled.
- **Activity feels flat / never waxes and wanes** — raise `idle_behavior_energy_variance` to `0.25`–`0.5` with a period of `60`–`120` s.

## See also

- [Body idle](/avatardirector-docs/features/body-idle/) — looping body liveness during Idle.
- [Runtime config](/avatardirector-docs/protocol/runtime-config/) — full catalog of config keys, including idle blink and head sway.
