---
title: Installation
description: Getting the AvatarDirector plugin into your Unreal project.
---

The plugin ships as a pre-built `AvatarDirector` folder that goes under `Plugins/` inside an Unreal Engine 5.7 project. The binaries are already compiled for the supported engine version — you do **not** build the plugin yourself, and no C++ source or compiler is required.

## 1. Direct copy (recommended)

Copy the `AvatarDirector` folder into your project's `Plugins/` directory (create `Plugins/` if it doesn't exist). Simple, self-contained, easy to audit. This is the standard approach for the compiled distribution.

## 2. Shared folder across projects (optional)

If you maintain one copy of the plugin folder across several projects, you can point each project's `Plugins/AvatarDirector` at it with a directory junction/symlink, or track it as a git submodule. This is an optional convenience for multi-project setups — most users only need Strategy 1.

## After install

1. Add `AvatarDirector` to the `Plugins` array of your `.uproject`, or enable it from the editor's **Plugins** panel (Edit → Plugins), then restart the editor.
2. Make sure the [required plugins](/avatardirector-docs/prerequisites/#required-plugins) are also enabled.
3. Open the project. The pre-built binaries load automatically. If the editor offers to rebuild missing modules, the binaries are either absent or built for a different engine version — make sure you have the package that matches your Unreal Engine 5.7 build, rather than attempting to compile (no C++ source is shipped).
4. Place an **AvatarDirector** actor in your level (search "AvatarDirector" in the **Place Actors** panel) for a level-placed setup, or have your GameMode spawn one at runtime. See the integration patterns in your kit for both approaches.

## Verifying the install

The plugin is correctly wired up if:

- `AvatarDirector.dll` appears in `Plugins/AvatarDirector/Binaries/Win64/` (Windows 64-bit is the supported platform).
- The TCP listener logs `Listening on port 4500` at level start.
- A connecting backend can send a single audio frame and observe the mouth flapping.

For an end-to-end sanity check, a stdlib-only smoke test (`smoke_test.py`) is included with the plugin distribution — run it against a running session to exercise every command type. See [Support § triage](/avatardirector-docs/reference/support/#1-before-opening-anything--quick-triage) for how to use it.
