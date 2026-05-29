---
title: Movimiento humano
description: Una capa sutil de vida — movimiento facial idle al ritmo de la respiración, micro-saccades de ojos, y pulido de gaze en modo escucha, aplicada automáticamente sobre los plugins opcionales ZenBlink y ZenDyn.
---

Movimiento humano (Humane Motion) es una capa sutil de vida que el avatar aplica solo. Agrega movimiento facial idle al ritmo de la respiración, micro-saccades de ojos, y pulido de gaze en modo escucha, para que un MetaHuman en close-up se lea vivo en vez de mecánico — sin que mandes nada nuevo por el cable.

Viene **activado por default**. Los comandos existentes siguen funcionando igual; el comportamiento nuevo se monta encima automáticamente.

## Qué hace

- **Movimiento idle al ritmo de la respiración.** En vez de un loop robótico de apertura de mandíbula al azar, el movimiento idle de boca pertenece a la respiración. Eventos raros de inicio de inhalación mueven labios, mandíbula, nariz, mejillas y cejas juntos, con un attack y decay suaves para que no se lea como un ciclo mecánico de abrir y cerrar.
- **Micro-saccades de ojos.** Movimientos chicos y continuos de ojos durante idle y habla evitan que la mirada se vea congelada. Se suprimen automáticamente cuando el contacto visual explícito controla los ojos (escucha / lock de cámara).
- **Pulido de gaze en escucha — "los ojos guían, la cabeza sigue".** Cuando mandás `listen`, los ojos toman la cámara rápido sobre una curva natural corta, y después siguen ajustándose mientras la cabeza gira hacia la cámara. Esto evita la vieja impresión de ojos clavados en el centro de la cara hasta que la cabeza terminaba de rotar.

## Cómo se relaciona con ZenBlink y ZenDyn

Movimiento humano maneja los plugins opcionales [ZenBlink](/avatardirector-docs/es/features/body-idle/) (respiración, blink, interpolación de ojos/cabeza, micro-saccades) y ZenDyn (control de cara superior, control de boca en idle/habla, smoothing de expresión) **cuando están presentes**. Les habla por reflexión sobre el plugin opcional, así que:

- Si esos plugins están instalados, las claves de Movimiento humano los tunean en vivo.
- Si no están instalados, cada llamada de Movimiento humano se ignora en silencio — **costo cero, sin error**. Las claves se siguen aceptando y clampeando; simplemente no tienen nada que manejar.

Ver [Prerrequisitos → Plugins opcionales](/avatardirector-docs/es/prerequisites/) para cómo se autodetectan ZenBlink y ZenDyn, y el catálogo de [Config en runtime](/avatardirector-docs/es/protocol/runtime-config/) para todas las claves streamables.

## Cómo desactivarlo

Para apagar toda la capa:

```json
{"type":"config","key":"humane_motion_enabled","value":0}
```

## Claves de config

Todas las claves se mandan como comandos `config` JSON type-1 y toman efecto en vivo. Los valores fuera de rango se clampean y se loguean. Donde un default no es fijo (depende del perfil configurado del avatar o del plugin de base), se muestra como **—**.

### Toggle maestro

| Clave | Rango | Default | Qué hace |
|---|---|---|---|
| `humane_motion_enabled` | bool (`0`/`1`) | `1` | Switch maestro de toda la capa de Movimiento humano. `0` desactiva respiración, micro-saccades y el pulido de gaze de escucha de una. |

### Cara idle y respiración (ZenBlink)

| Clave | Rango | Default | Qué hace |
|---|---|---|---|
| `humane_idle_face_strength` | float | — | Fuerza general del movimiento facial idle sutil. |
| `humane_breathing_strength` | float | — | Amplitud del movimiento al ritmo de la respiración. Más bajo = subida y bajada de pecho/cara más calma. |
| `humane_breathing_speed` | float | — | Velocidad del ciclo de respiración. Más bajo = respiraciones más lentas y relajadas. |
| `humane_blink_interval` | float (segundos) | — | Gap promedio entre blinks automáticos. |
| `humane_blink_amplitude` | float | — | Qué tanto cierran los párpados en un blink. |

### Micro-saccades (ZenBlink)

| Clave | Rango | Default | Qué hace |
|---|---|---|---|
| `humane_micro_saccades_enabled` | bool (`0`/`1`) | `1` | Toggle de los movimientos chicos y continuos de ojos. Se autosuprime mientras el contacto visual explícito controla los ojos. |
| `humane_micro_saccade_speed_x` | float | — | Rate horizontal de micro-saccades. |
| `humane_micro_saccade_speed_y` | float | — | Rate vertical de micro-saccades. |
| `humane_micro_saccade_strength_x` | float | — | Amplitud horizontal de micro-saccades. |
| `humane_micro_saccade_strength_y` | float | — | Amplitud vertical de micro-saccades. |

### Smoothing de movimiento (ZenBlink)

| Clave | Rango | Default | Qué hace |
|---|---|---|---|
| `humane_eye_interp_speed` | float | — | Velocidad de interpolación de los ojos hacia su target. Más alto = más seco; más bajo = más suave. |
| `humane_head_interp_speed` | float | — | Velocidad de interpolación de la cabeza hacia su target. |
| `humane_expression_smoothing` | float | — | Smoothing aplicado a las curvas de expresión ruteadas por ZenDyn (más alto = más smoothing). |

### Control de cara y boca (ZenDyn)

| Clave | Rango | Default | Qué hace |
|---|---|---|---|
| `humane_upper_face_control` | float | — | Boost de control del grupo de cara superior (cejas, zona de ojos). |
| `humane_mouth_control_idle` | float | — | Control de boca/mandíbula mientras está idle. Mantenelo bajo para que la boca idle quede sutil. |
| `humane_mouth_control_speaking` | float | — | Control de boca/mandíbula mientras habla. Mantenelo bajo para que el lip-sync domine la boca. |

## Ejemplos de tuning

**Respiración más calma y lenta** — para un presentador relajado en close-up:

```json
{"type":"config","key":"humane_breathing_strength","value":0.18}
{"type":"config","key":"humane_breathing_speed","value":0.7}
```

**Desactivar micro-saccades** — si preferís una mirada más quieta:

```json
{"type":"config","key":"humane_micro_saccades_enabled","value":0}
```

**Dejar la boca quieta bajo lip-sync** — que el habla controle la boca en un plano cerrado:

```json
{"type":"config","key":"humane_mouth_control_speaking","value":0.15}
{"type":"config","key":"humane_expression_smoothing","value":18.0}
```

## Relacionado

- [Config en runtime](/avatardirector-docs/es/protocol/runtime-config/) — catálogo completo de todas las claves `config` streamables.
- [Prerrequisitos](/avatardirector-docs/es/prerequisites/) — cómo se autodetectan ZenBlink y ZenDyn como plugins opcionales.
- [Protocolo TCP](/avatardirector-docs/es/protocol/tcp/) — formato de cable y lista de comandos.
