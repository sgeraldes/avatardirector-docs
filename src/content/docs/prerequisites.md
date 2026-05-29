---
title: Prerequisites
description: Engine version, required plugins, and optional integrations.
---

## Engine

- **Unreal Engine 5.7** — the plugin is distributed as binaries compiled for Unreal Engine 5.7. Use the package that matches your 5.7 build.
- **Windows 64-bit** — the plugin is shipped for Win64. Other platforms are not currently supported.

## Required plugins

| Plugin | Why |
|---|---|
| `MetaHuman` | The avatar itself. |
| `NNE` (built-in) | Neural Network Engine. Used for the ONNX lip-sync models. |

The on-device ML lip-sync runtime ships **inside this plugin** — no third-party lip-sync dependency required.

## Optional plugins

When the plugin starts up, it automatically detects these. If they aren't installed, they are silently skipped — they are never required and never cause an error.

| Plugin | Effect when present |
|---|---|
| `ZenBlink` | Eye-blink liveness engages automatically. |
| `ZenDyn` | Dynamic-pose noise engages automatically. |

## Backend side

Anything that can open a TCP socket and send bytes can drive the avatar. There are no Unreal-side dependencies on Python, Node, or any specific runtime — the plugin is transport-agnostic above the socket boundary.
