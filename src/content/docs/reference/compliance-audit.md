---
title: Compliance audit
description: Every TCP frame the backend sends is audited; deviations are logged under LogAvatarCompliance and shown in the debug overlay. A clean integration produces zero [Compliance] warnings.
---

**Audience:** backend / DevOps integrators wiring a realtime TTS stream into the AvatarDirector TCP port who want a fast, self-service feedback loop while integrating.

The avatar runs **every TCP frame your backend sends** through a compliance audit on arrival. Anything that deviates from the documented protocol — wrong audio format, malformed JSON, unknown config key, out-of-range value, unexpected frame type — is logged under the dedicated `LogAvatarCompliance` category and surfaced in the debug overlay's warning panel.

The audit is designed to give you a feedback loop, not to fail closed: it does not drop your connection for soft deviations. Out-of-range config values are clamped and the avatar keeps running; the warning tells you what was adjusted. Hard protocol violations (unknown frame type, oversized frame) discard the offending frame or close the connection and log the reason.

A clean integration — correct format, correct keys, correct values — produces **zero `[Compliance]` warnings** plus a periodic summary. If you see entries, treat them as pre-classified bug reports against your backend: each one names the specific deviation and the remediation.

---

## 1. How to use it

1. **Filter your session log** for the audit category:
   ```text
   LogAvatarCompliance: Warning
   ```
   If the result is empty, your backend is wire-compliant. If it has entries, work through them top to bottom — each warning is self-describing.

2. **Enable the debug overlay** for the session if you want to watch the warnings live as you stream:
   - Launch flag: add `-DebugOverlay` to the launch line.
   - Runtime over TCP: `{"type":"config","key":"debug_overlay","value":1}` (and `0` to turn it back off).

   > **Debug overlay — off by default.** The overlay (and its warning panel) is disabled in every build, so production deployments never show diagnostic UI to end users. The compliance warnings are persisted to the log file regardless of overlay state, as long as logging is enabled — so you don't have to enable the overlay just to capture them.

3. **Read the periodic summary.** A clean run emits a rolling summary roughly every 30 seconds (see §6), plus a final summary at each session boundary (silence timeout, sentence-gap recycle, `reset`), so you can attribute warnings to a specific utterance. Process-scope totals are dumped one last time on shutdown.

---

## 2. Audio layer

Checks applied to type-`0` (raw PCM) frames. The required format is **48 kHz / signed 16-bit little-endian / mono / raw PCM** — see [Lip-sync settings § Audio format](/avatardirector-docs/protocol/lipsync-settings/#1-audio-format--non-negotiable).

| What's checked | Example warning | Remediation |
|---|---|---|
| **Inferred sample rate vs expected.** The audit infers the effective rate from the sample stream and flags a mismatch over ~5%. | `[Compliance] Audio rate looks wrong: inferred 22050 Hz vs expected 48000 Hz (>5% off). Backend is sending wrong sample rate or is clock-skewed.` | Resample to 48 kHz on the backend before sending. If the inferred rate is *close* but drifting, it's a clock-skew / resample-ratio bug — verify your resampler's output rate. |
| **Channel count.** Stereo or interleaved multi-channel PCM. | `[Compliance] Audio looks multi-channel: send mono. Interleaved stereo will play at the wrong rate.` | Downmix to mono before sending. |
| **Bit depth / sample format.** Float32 or 8/24/32-bit payloads instead of int16. | `[Compliance] Audio sample format looks wrong: expected signed 16-bit PCM.` | Convert to signed 16-bit LE on the backend. |
| **Odd byte alignment.** Frame length not a multiple of 2 (a 16-bit sample is 2 bytes). | `[Compliance] Audio chunk length 4097 is odd — not a whole number of 16-bit samples. Frame boundary is misaligned.` | Send whole samples; never split a sample across two frames. |
| **All-silent leading chunks.** The first chunks of an utterance are all zero / below the silence floor. | `[Compliance] First 6 audio chunks were all silence — lip-sync has nothing to drive. Skip leading silence on the backend.` | Trim leading silence before streaming so the mouth starts on the first phoneme, not after a dead gap. |
| **Clipped audio.** Sustained samples at full-scale (±32767). | `[Compliance] Audio is clipping (peak 1.000, 0.8% of samples at full scale). Reduce TTS gain.` | Lower the TTS / mixer gain; clipping degrades lip-sync accuracy as well as audibility. |
| **Chunk-size cadence.** Chunk sizes far outside the recommended 1920–4800 byte window (very large chunks raise latency and can overflow the ring buffer). | `[Compliance] Audio chunk size 32768 bytes is large (~340 ms). Recommended 1920–4800 bytes (~10–25 ms) for low-latency streaming.` | Send smaller chunks. See [Lip-sync settings § Audio chunk cadence](/avatardirector-docs/protocol/lipsync-settings/#21-recommended-audio-chunk-cadence). |

---

## 3. Command layer

Checks applied to type-`1` (JSON) frames carrying commands.

| What's checked | Example warning | Remediation |
|---|---|---|
| **Malformed JSON.** Payload is not valid UTF-8 JSON, or not a JSON object. | `[Compliance] Command JSON failed to parse (#1 total). Payload (first 120 bytes): {"type":"emotion","name":}. Expected a UTF-8 JSON object.` | Fix the serializer. The payload preview points at the offending bytes. |
| **Unknown command type.** The `type` field is not one of the documented command types. | `[Compliance] Unknown command type 'gesture' (#2 total). See the command reference for the supported type list.` | Use a documented `type`. See the [command reference](/avatardirector-docs/protocol/commands/). |

---

## 4. Config layer

Checks applied to `{"type":"config", ...}` commands specifically.

| What's checked | Example warning | Remediation |
|---|---|---|
| **Unknown config key.** The `key` is not a recognized runtime-config key (common cause: camelCase instead of snake_case). | `[Compliance] Unknown config key 'lipsync_chunkSize' (#3 total). Payload: {...}. See the runtime config docs for the supported key list.` | Use the documented snake_case key. See [Runtime config](/avatardirector-docs/protocol/runtime-config/). |
| **Out-of-range value (clamped).** A value outside the documented range for that key. The avatar clamps it and keeps running. | `[Compliance] config 'lipsync_lookahead_ms' value 250.0000 out of documented range — clamped to 200.0000.` | Send a value inside the documented range so behavior is what you intend, not what the clamp picks. |
| **Missing required extra field.** A key that needs an extra field (e.g. `emotion`, `category`, `name`) arrived without it. | `[Compliance] config 'emotion_mouth_override_speaking' is missing required field 'emotion'. Command ignored.` | Add the required field. See the per-key requirements in [Runtime config](/avatardirector-docs/protocol/runtime-config/). |

---

## 5. TCP layer

Checks applied at the framing layer, before the payload is interpreted.

| What's checked | Example warning | Remediation |
|---|---|---|
| **Unknown frame type.** The 1-byte type prefix is not `0` (audio PCM) or `1` (JSON command). | `[Compliance] TCP: Unknown frame type 2 (length 4096). Protocol defines type 0 (audio PCM) and type 1 (JSON command) only. Payload discarded.` | Send only type `0` or `1`. A wrong type usually means a header/payload offset bug — verify your `[1 byte Type][4 bytes LE Length][Payload]` framing. See [TCP protocol](/avatardirector-docs/protocol/tcp/). |
| **Oversized frame.** Declared payload length exceeds the maximum frame size. | `[Compliance] TCP: Frame length 20971520 exceeds the 10 MB maximum. Connection closed.` | Cap individual frame payloads. A wildly large length almost always means a corrupted/misaligned length field rather than a genuinely huge payload. |
| **Second concurrent client rejected.** Only one TCP client is allowed at a time; a second connection on the port is refused. | `[Compliance] TCP: Second client rejected — one connection at a time.` | Do not multiplex. Drop and reconnect with exponential backoff; transient disconnects (restart, crash recovery) are expected. |

---

## 6. Sample output

### Clean run

A compliant backend produces no `[Compliance]` warnings and a rolling summary every ~30 seconds:

```text
[Compliance] === SUMMARY (periodic) ===
[Compliance]   Audio (process):   chunks=4218 bytes=10797568 minChunk=1280 maxChunk=4096 avgChunk=2560 oddAlign=0 silent=12 clipped=0
[Compliance]   Audio (session):   chunks=87 samples=222720 peak=0.872 dcAvg=-0.0021 rateInferred=47984Hz vs expected 48000Hz
[Compliance]   Commands:          malformedJson=0 unknownTypes=0 unknownConfigKeys=0 outOfRangeClamps=0
```

(`rateInferred=47984Hz vs expected 48000Hz` is well within the 5% tolerance — that's a clean line, not a warning.)

### Dirty run

A non-compliant backend surfaces the specific deviation:

```text
[Compliance] Audio rate looks wrong: inferred 22050 Hz vs expected 48000 Hz (>5% off). Backend is sending wrong sample rate or is clock-skewed.
[Compliance] Unknown config key 'lipsync_chunkSize' (#3 total). Payload: {...}. See the runtime config docs for the supported key list.
[Compliance] config 'lipsync_lookahead_ms' value 250.0000 out of documented range — clamped to 200.0000.
[Compliance] TCP: Unknown frame type 2 (length 4096). Protocol defines type 0 (audio PCM) and type 1 (JSON command) only. Payload discarded.
```

Each warning is self-contained: the deviation, a count where relevant, and the fix.

---

## 7. Related pages

- [Lip-sync settings](/avatardirector-docs/protocol/lipsync-settings/) — audio format, TCP framing, config keys, and the audit's `§6` summary blocks.
- [Support](/avatardirector-docs/reference/support/) — the audit is step 3 of pre-report triage; a clean compliance log rules out the most common class of backend-side bug.

If something here is unclear, or you'd like additional coverage in the audit, file an issue — that's exactly what it's there for.
