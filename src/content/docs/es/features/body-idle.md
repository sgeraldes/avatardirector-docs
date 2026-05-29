---
title: Idle de cuerpo
description: Una animación idle de cuerpo en loop — cambios de peso y balanceos — que saca al MetaHuman del A-pose, con amplitud por estado para que el cuerpo esté más tranquilo al hablar que al estar idle o escuchando.
---

El idle de cuerpo corre una animación idle en loop sobre el cuerpo del MetaHuman para que no quede congelado en A-pose — cambios de peso y balanceos sutiles que hacen que el avatar se lea como vivo. La amplitud se controla **por estado**, así el cuerpo puede quedarse tranquilo y fuera del camino mientras el avatar habla (manteniendo el foco en la cara y el lip-sync) y ponerse un poco más activo cuando está idle, escuchando o emocionando.

Una perilla de play rate te deja frenar un idle de origen sobreactuado, y un selector de **cut bone** mantiene quieta la cadena superior (pecho, brazos, cuello, cabeza) mientras se anima el cuerpo bajo — así el idle de cuerpo nunca pelea con el movimiento de cabeza del avatar.

## Configuración en el editor

Tenés el `.uproject`, así que configurás el idle de cuerpo directo en el componente **AvatarDirector** (o el actor AvatarDirector que lo hostea) desde el panel **Details** del editor. No hay nada que compilar.

1. Seleccioná el actor AvatarDirector en el nivel. En el panel **Details**, expandí la categoría **Director › Body › Idle**.
2. Activá **Manage Body Idle** (el toggle `body_idle_enabled`). Viene apagado por default.
3. Seteá **Body Idle Sequence** a una animación idle en loop compatible con el esqueleto del cuerpo MetaHuman. El idle default de MetaHuman que viene en el proyecto funciona directo.
4. (Opcional) Ajustá **Body Idle Cut Bone**, **Body Idle Play Rate** y las cuatro amplitudes por estado según tu encuadre. Los defaults son a propósito sutiles — calibrados para un crop de retrato en primer plano.

El avatar agarra el idle automáticamente apenas se bindea al MetaHuman. Si tu MetaHuman se spawnea en runtime en vez de estar puesto en el nivel, también está cubierto — el idle de cuerpo se instala cuando el avatar se bindea.

> Si el cuerpo del MetaHuman ya tiene su propio setup de animación (por ejemplo una animación de locomoción o de máquina de estados), el idle de cuerpo no la va a pisar; vas a ver un aviso en el Output Log del editor. Limpiá el setup de animación existente del cuerpo para que el idle de cuerpo tome el control, o dejá **Manage Body Idle** apagado para quedarte con el tuyo.

## El cut bone

El idle de cuerpo mezcla la animación en loop contra la pose de bind, usando el **cut bone** como límite: los huesos por debajo del corte se animan desde el idle, mientras que el cut bone y todo lo que está por encima (subiendo la cadena hacia la cabeza) se quedan quietos para que el pipeline de cabeza del avatar los maneje sin conflicto.

| Corte en | El idle mueve | Queda quieto | Cuándo usarlo |
|---|---|---|---|
| `neck_01` | Cuerpo completo, incluyendo brazos y balanceo de pecho | Solo cuello + cabeza | Querés un cuerpo vivaz y solo necesitás la cabeza fija. |
| `spine_05` | Piernas, caderas, columna completa, raíz de brazos | Clavículas, brazos, cuello, cabeza | Talking-head con brazos visibles; el idle de origen tenía un swing feo de brazos. |
| `spine_04` (default) | Piernas, caderas, columna baja-media | Pecho superior, brazos, cuello, cabeza | Avatar talking-head conservador que no debería moverse mucho. |
| `spine_03` | Solo piernas y caderas | Casi todo el torso, brazos, cuello, cabeza | Crop de retrato donde el movimiento del torso distrae. |

## Amplitud por estado

La amplitud es un valor único hacia el que el avatar mezcla suavemente según un target por estado — `1.0` es el idle autorado completo, `0.0` es sin movimiento (en los huesos por debajo del corte). Los defaults quedan bien por debajo de `1.0` porque el idle stock de MetaHuman es grande para un primer plano.

**Escuchar tiene prioridad sobre todo lo demás** — cuando el avatar está en modo escucha, se usa la amplitud de listening sin importar el estado. Si no, la máquina de estados del avatar maneja el valor.

| Perilla | Default | Cuándo aplica |
|---|---|---|
| `body_idle_amplitude_idle` | `0.28` | Idle (y no escuchando) |
| `body_idle_amplitude_speaking` | `0.12` | Hablando (y no escuchando) |
| `body_idle_amplitude_listening` | `0.10` | Escuchando (cualquier estado) |
| `body_idle_amplitude_emoting` | `0.18` | Emocionando (y no escuchando) |
| `body_idle_amplitude_blend_speed` | `4.0` | Velocidad de blend entre los targets por estado |

## Claves de config

Todo lo de arriba también se puede ajustar en vivo por TCP como `{"type":"config","key":"<nombre>","value":<v>}`. Este es el camino de runtime; el panel Details del editor es donde dejás horneados los defaults finales.

| Clave | Rango | Default | Qué hace |
|---|---|---|---|
| `body_idle_enabled` | bool (`0`/`1`) | `0` (apagado) | Switch maestro. Un flanco off→on instala el idle. Apagarlo **no** lo desinstala — poné las amplitudes en `0` para aquietar el cuerpo. |
| `body_idle_play_rate` | float, `0.1 – 2.0` | — | Multiplicador de velocidad de reproducción del idle. Más bajo si el idle de origen está sobreactuado. Live. |
| `body_idle_amplitude_scale` | float | — | Multiplicador global aplicado encima de la amplitud por estado. |
| `body_idle_cut_bone` | string | `spine_04` | Hueso límite. Valores comunes: `spine_04`, `neck_01`, `spine_05`, `spine_03`. Cambiarlo en vivo puede causar un pop visible — mejor setearlo una vez al arranque de la sesión. |
| `body_idle_amplitude_idle` | float, `0.0 – 1.0` | `0.28` | Target por estado para Idle. |
| `body_idle_amplitude_listening` | float, `0.0 – 1.0` | `0.10` | Target por estado al escuchar (pisa a Speaking). |
| `body_idle_amplitude_speaking` | float, `0.0 – 1.0` | `0.12` | Target por estado al hablar. |
| `body_idle_amplitude_emoting` | float, `0.0 – 1.0` | `0.18` | Target por estado al emocionar. |
| `body_idle_amplitude_blend_speed` | float, `0.5 – 20.0` | `4.0` | Qué tan rápido mezcla la amplitud entre targets por estado. |

El asset de la animación idle no se cambia por TCP — se setea desde el panel Details del editor.

## Ejemplos

Activar el idle de cuerpo y frenar un poco el idle de origen:

```json
{"type":"config","key":"body_idle_enabled","value":1}
{"type":"config","key":"body_idle_play_rate","value":0.7}
```

Mantener el cuerpo más tranquilo al hablar, más vivaz al estar idle:

```json
{"type":"config","key":"body_idle_amplitude_speaking","value":0.1}
{"type":"config","key":"body_idle_amplitude_idle","value":0.3}
```

Cerrar el encuadre — congelar más torso para un plano de retrato:

```json
{"type":"config","key":"body_idle_cut_bone","value":"spine_03"}
```

## Ver también

- [Comportamientos idle](/avatardirector-docs/es/features/idle-behaviors/) — microexpresiones de liveness de la cara durante Idle.
- [Config en runtime](/avatardirector-docs/es/protocol/runtime-config/) — catálogo completo de claves de config.
