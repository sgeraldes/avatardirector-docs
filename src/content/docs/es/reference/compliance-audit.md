---
title: Auditoría de compliance
description: Cada frame TCP que manda el backend pasa por una auditoría; las desviaciones se loguean bajo LogAvatarCompliance y aparecen en el debug overlay. Una integración limpia da cero warnings [Compliance].
---

**Audiencia:** integradores de backend / DevOps que conectan un stream de TTS realtime al puerto TCP de AvatarDirector y quieren un loop de feedback self-service mientras integran.

El avatar corre **cada frame TCP que manda tu backend** por una auditoría de compliance al llegar. Cualquier cosa que se desvíe del protocolo documentado — formato de audio mal, JSON malformado, clave de config desconocida, valor fuera de rango, tipo de frame inesperado — se loguea bajo la categoría dedicada `LogAvatarCompliance` y aparece en el panel de warnings del debug overlay.

La auditoría está pensada para darte feedback, no para cortar: no te baja la conexión por desviaciones blandas. Los valores de config fuera de rango se clampean y el avatar sigue corriendo; el warning te dice qué se ajustó. Las violaciones duras de protocolo (tipo de frame desconocido, frame demasiado grande) descartan el frame o cierran la conexión y loguean el motivo.

Una integración limpia — formato correcto, claves correctas, valores correctos — da **cero warnings `[Compliance]`** más un resumen periódico. Si ves entradas, tratalas como bug reports pre-clasificados contra tu backend: cada una nombra la desviación específica y la remediación.

---

## 1. Cómo usarla

1. **Filtrá tu log de sesión** por la categoría de la auditoría:
   ```text
   LogAvatarCompliance: Warning
   ```
   Si el resultado está vacío, tu backend cumple el protocolo. Si tiene entradas, recorrelas de arriba hacia abajo — cada warning se describe a sí mismo.

2. **Prendé el debug overlay** para la sesión si querés ver los warnings en vivo mientras streameás:
   - Flag de lanzamiento: agregá `-DebugOverlay` a la línea de lanzamiento.
   - En runtime por TCP: `{"type":"config","key":"debug_overlay","value":1}` (y `0` para volver a apagarlo).

   > **Debug overlay — apagado por default.** El overlay (y su panel de warnings) está deshabilitado en cada build, así los deployments de producción nunca muestran UI de diagnóstico al usuario final. Los warnings de compliance se persisten al archivo de log sin importar el estado del overlay, siempre que el logging esté habilitado — así que no hace falta prender el overlay solo para capturarlos.

3. **Leé el resumen periódico.** Una corrida limpia emite un resumen rolling cada ~30 segundos (ver §6), más un resumen final en cada borde de sesión (timeout de silencio, reciclo por gap de frase, `reset`), para que puedas atribuir warnings a una utterance específica. Los totales a nivel proceso se vuelcan una última vez al apagar.

---

## 2. Capa de audio

Chequeos aplicados a frames type-`0` (PCM crudo). El formato requerido es **48 kHz / signed 16-bit little-endian / mono / PCM crudo** — ver [Ajustes de lip-sync § Formato de audio](/avatardirector-docs/es/protocol/lipsync-settings/#1-formato-de-audio--no-negociable).

| Qué se chequea | Ejemplo de warning | Remediación |
|---|---|---|
| **Sample rate inferido vs esperado.** La auditoría infiere el rate efectivo del stream y marca un mismatch mayor a ~5%. | `[Compliance] Audio rate looks wrong: inferred 22050 Hz vs expected 48000 Hz (>5% off). Backend is sending wrong sample rate or is clock-skewed.` | Resampleá a 48 kHz en el backend antes de mandar. Si el rate inferido está *cerca* pero drifteando, es un bug de clock-skew / ratio de resample — verificá el rate de salida de tu resampler. |
| **Cantidad de canales.** PCM estéreo o multi-canal interleaved. | `[Compliance] Audio looks multi-channel: send mono. Interleaved stereo will play at the wrong rate.` | Downmixeá a mono antes de mandar. |
| **Bit depth / formato de sample.** Payloads float32 u 8/24/32-bit en vez de int16. | `[Compliance] Audio sample format looks wrong: expected signed 16-bit PCM.` | Convertí a signed 16-bit LE en el backend. |
| **Alineación de bytes impar.** Largo de frame que no es múltiplo de 2 (un sample de 16 bits son 2 bytes). | `[Compliance] Audio chunk length 4097 is odd — not a whole number of 16-bit samples. Frame boundary is misaligned.` | Mandá samples enteros; nunca cortes un sample entre dos frames. |
| **Chunks iniciales todo silencio.** Los primeros chunks de una utterance son todo cero / por debajo del piso de silencio. | `[Compliance] First 6 audio chunks were all silence — lip-sync has nothing to drive. Skip leading silence on the backend.` | Recortá el silencio inicial antes de streamear, así la boca arranca en el primer fonema y no después de un gap muerto. |
| **Audio clippeado.** Samples sostenidos a full-scale (±32767). | `[Compliance] Audio is clipping (peak 1.000, 0.8% of samples at full scale). Reduce TTS gain.` | Bajá el gain del TTS / mixer; el clipping degrada la precisión del lip-sync además de la audibilidad. |
| **Cadencia de chunk size.** Tamaños de chunk muy fuera de la ventana recomendada de 1920–4800 bytes (chunks muy grandes suben la latencia y pueden desbordar el ring buffer). | `[Compliance] Audio chunk size 32768 bytes is large (~340 ms). Recommended 1920–4800 bytes (~10–25 ms) for low-latency streaming.` | Mandá chunks más chicos. Ver [Ajustes de lip-sync § Cadencia de chunk de audio](/avatardirector-docs/es/protocol/lipsync-settings/#21-recommended-audio-chunk-cadence). |

---

## 3. Capa de comandos

Chequeos aplicados a frames type-`1` (JSON) que llevan comandos.

| Qué se chequea | Ejemplo de warning | Remediación |
|---|---|---|
| **JSON malformado.** El payload no es JSON UTF-8 válido, o no es un objeto JSON. | `[Compliance] Command JSON failed to parse (#1 total). Payload (first 120 bytes): {"type":"emotion","name":}. Expected a UTF-8 JSON object.` | Arreglá el serializer. El preview del payload apunta a los bytes ofensores. |
| **Tipo de comando desconocido.** El campo `type` no es uno de los tipos documentados. | `[Compliance] Unknown command type 'gesture' (#2 total). See the command reference for the supported type list.` | Usá un `type` documentado. Ver la [referencia de comandos](/avatardirector-docs/es/protocol/commands/). |

---

## 4. Capa de config

Chequeos aplicados específicamente a comandos `{"type":"config", ...}`.

| Qué se chequea | Ejemplo de warning | Remediación |
|---|---|---|
| **Clave de config desconocida.** La `key` no es una clave de config en runtime reconocida (causa común: camelCase en vez de snake_case). | `[Compliance] Unknown config key 'lipsync_chunkSize' (#3 total). Payload: {...}. See the runtime config docs for the supported key list.` | Usá la clave snake_case documentada. Ver [Config en runtime](/avatardirector-docs/es/protocol/runtime-config/). |
| **Valor fuera de rango (clampeado).** Un valor fuera del rango documentado para esa clave. El avatar lo clampea y sigue corriendo. | `[Compliance] config 'lipsync_lookahead_ms' value 250.0000 out of documented range — clamped to 200.0000.` | Mandá un valor dentro del rango documentado, así el comportamiento es el que vos querés y no el que elige el clamp. |
| **Falta un campo extra requerido.** Una clave que necesita un campo extra (ej. `emotion`, `category`, `name`) llegó sin él. | `[Compliance] config 'emotion_mouth_override_speaking' is missing required field 'emotion'. Command ignored.` | Agregá el campo requerido. Ver los requisitos por clave en [Config en runtime](/avatardirector-docs/es/protocol/runtime-config/). |

---

## 5. Capa TCP

Chequeos aplicados en la capa de framing, antes de interpretar el payload.

| Qué se chequea | Ejemplo de warning | Remediación |
|---|---|---|
| **Tipo de frame desconocido.** El byte de tipo (prefijo de 1 byte) no es `0` (audio PCM) ni `1` (comando JSON). | `[Compliance] TCP: Unknown frame type 2 (length 4096). Protocol defines type 0 (audio PCM) and type 1 (JSON command) only. Payload discarded.` | Mandá solo type `0` o `1`. Un tipo mal suele ser un bug de offset de header/payload — verificá tu framing `[1 byte Type][4 bytes LE Length][Payload]`. Ver [Protocolo TCP](/avatardirector-docs/es/protocol/tcp/). |
| **Frame demasiado grande.** El largo de payload declarado supera el máximo de frame. | `[Compliance] TCP: Frame length 20971520 exceeds the 10 MB maximum. Connection closed.` | Limitá el payload por frame. Un largo absurdamente grande casi siempre significa un campo de length corrupto / desalineado y no un payload genuinamente enorme. |
| **Segundo cliente concurrente rechazado.** Solo se permite un cliente TCP a la vez; una segunda conexión al puerto se rechaza. | `[Compliance] TCP: Second client rejected — one connection at a time.` | No multiplexes. Hacé drop y reconnect con backoff exponencial; los disconnects transitorios (restart, crash recovery) son esperables. |

---

## 6. Salida de ejemplo

### Corrida limpia

Un backend que cumple no produce warnings `[Compliance]` y emite un resumen rolling cada ~30 segundos:

```text
[Compliance] === SUMMARY (periodic) ===
[Compliance]   Audio (process):   chunks=4218 bytes=10797568 minChunk=1280 maxChunk=4096 avgChunk=2560 oddAlign=0 silent=12 clipped=0
[Compliance]   Audio (session):   chunks=87 samples=222720 peak=0.872 dcAvg=-0.0021 rateInferred=47984Hz vs expected 48000Hz
[Compliance]   Commands:          malformedJson=0 unknownTypes=0 unknownConfigKeys=0 outOfRangeClamps=0
```

(`rateInferred=47984Hz vs expected 48000Hz` está bien dentro de la tolerancia del 5% — esa es una línea limpia, no un warning.)

### Corrida sucia

Un backend que no cumple expone la desviación específica:

```text
[Compliance] Audio rate looks wrong: inferred 22050 Hz vs expected 48000 Hz (>5% off). Backend is sending wrong sample rate or is clock-skewed.
[Compliance] Unknown config key 'lipsync_chunkSize' (#3 total). Payload: {...}. See the runtime config docs for the supported key list.
[Compliance] config 'lipsync_lookahead_ms' value 250.0000 out of documented range — clamped to 200.0000.
[Compliance] TCP: Unknown frame type 2 (length 4096). Protocol defines type 0 (audio PCM) and type 1 (JSON command) only. Payload discarded.
```

Cada warning es autocontenido: la desviación, un conteo cuando aplica, y el fix.

---

## 7. Páginas relacionadas

- [Ajustes de lip-sync](/avatardirector-docs/es/protocol/lipsync-settings/) — formato de audio, framing TCP, claves de config, y los bloques de resumen del `§6` de la auditoría.
- [Soporte](/avatardirector-docs/es/reference/support/) — la auditoría es el paso 3 del triage previo a abrir un reporte; un log de compliance limpio descarta la clase de bug más común del lado del backend.

Si algo acá no está claro, o querés cobertura adicional en la auditoría, abrí un issue — para eso está.
