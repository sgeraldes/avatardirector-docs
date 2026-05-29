---
title: Comportamientos idle
description: Microexpresiones de "signos de vida" con distribución de Poisson — tragos, gestos de ceja, aleteos de nariz, presiones de boca, ladeos de cabeza — que mantienen al avatar vivo mientras está idle entre utterances.
---

Los comportamientos idle son secuencias cortas de microexpresiones que se disparan a intervalos aleatorios mientras el avatar está en el estado **Idle** — tragos, gestos de ceja, aleteos de nariz, presiones de boca, pequeños ladeos de cabeza. Mantienen al avatar leyéndose como un personaje presente y que respira entre utterances, en vez de un maniquí congelado.

Los eventos se espacian con una distribución de Poisson (exponencial) alrededor de un intervalo medio, clampeado a un mínimo/máximo, así el ritmo se siente orgánico y no metronómico. Encima de eso, una onda senoidal lenta de **energía** modula la intensidad a lo largo de un ciclo largo — el nivel de actividad del avatar sube y baja, juntando unos gestos rápidos y después asentándose en un tramo más tranquilo.

**Los comportamientos idle vienen activados por default.** No hay nada que configurar.

## Categorías

Los comportamientos se agrupan en seis categorías para que puedas darle forma a la personalidad — mantené un personaje expresivo pero sobrio dejando prendidas las categorías de ceja y ladeo de cabeza, y apagando las más "inquietas".

| Categoría | Qué cubre |
|---|---|
| `throat` | Tragos. |
| `nose` | Olfateos, aleteos de nariz. |
| `mouth` | Presiones de labios, gestos de la comisura. |
| `brow` | Levantadas internas, fruncidos, sacudidas externas. |
| `headtilt` | Miradas y ladeos chicos de cabeza. |
| `compound` | Secuencias multi-zona que encadenan varias regiones. |

Cada categoría se puede prender o apagar de forma independiente sin tocar el switch maestro:

```json
{"type":"config","key":"idle_category_enabled","category":"mouth","value":0}
```

Strings de categoría válidos (no distingue mayúsculas): `throat`, `nose`, `mouth`, `brow`, `headtilt`, `compound`.

## Switch maestro

Apagá o prendé todo el sistema en runtime:

```json
{"type":"config","key":"idle_behaviors_enabled","value":0}
```

`1` lo vuelve a activar. El default es activado.

## Claves de config

Todas se mandan por TCP como `{"type":"config","key":"<nombre>","value":<v>}`.

| Clave | Rango | Default | Qué hace |
|---|---|---|---|
| `idle_behaviors_enabled` | bool (`0`/`1`) | `1` (activado) | Switch maestro de todo el scheduler de comportamientos idle. |
| `idle_behavior_mean_interval` | float, `2 – 60` (segundos) | `5.0` | Segundos promedio entre eventos (centro de la distribución de Poisson). |
| `idle_behavior_min_interval` | float, `1 – 30` (segundos) | `3.0` | Cota inferior clampeada del gap entre eventos. |
| `idle_behavior_max_interval` | float, `5 – 120` (segundos) | `20.0` | Cota superior clampeada del gap entre eventos. |
| `idle_behavior_intensity_scale` | float, `0.0 – 2.0` | `1.0` | Multiplicador global de intensidad. Más bajo para un personaje más tranquilo, más alto para uno más vivaz. |
| `idle_behavior_energy_variance` | float, `0.0 – 1.0` | `0.25` | Amplitud de la onda senoidal lenta de energía que varía la intensidad en el tiempo. `0` = tasa constante. |
| `idle_behavior_energy_period` | float, `20 – 300` (segundos) | `90.0` | Período del ciclo de energía. 60–120 s se lee como cambios de humor naturales. |
| `idle_category_enabled` | bool (`0`/`1`), requiere `category` | — | Toggle por categoría. Necesita un campo `category` (ver arriba). |

## Interacción con otros sistemas

- **Se suprime durante el habla activa.** Los comportamientos idle se disparan en el estado Idle, no mientras el avatar habla — así no pelean con el lip-sync. Cuando el avatar vuelve a idle, el scheduling se reanuda.
- **Idle blink y head sway** son sistemas de liveness separados y siempre activos que corren en paralelo a los comportamientos idle. Idle blink maneja el parpadeo procedural; head sway agrega una deriva ambiente a la cabeza. Los tres se combinan. Las claves de blink y sway están en el grupo de variación idle del catálogo de [Config en runtime](/avatardirector-docs/es/protocol/runtime-config/).

## Recetas de ajuste

- **El avatar se ve nervioso** — bajá `idle_behavior_intensity_scale` a ~`0.5`, subí `idle_behavior_mean_interval` a `8`–`10`, y subí `idle_behavior_min_interval`.
- **El avatar se ve muerto** — confirmá que `idle_behaviors_enabled` esté en `1` y que al menos una categoría esté activada.
- **La actividad se siente plana / nunca sube y baja** — subí `idle_behavior_energy_variance` a `0.25`–`0.5` con un período de `60`–`120` s.

## Ver también

- [Idle de cuerpo](/avatardirector-docs/es/features/body-idle/) — liveness del cuerpo en loop durante Idle.
- [Config en runtime](/avatardirector-docs/es/protocol/runtime-config/) — catálogo completo de claves de config, incluyendo idle blink y head sway.
