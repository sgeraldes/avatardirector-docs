---
title: Requisitos
description: Versión del motor, plugins requeridos e integraciones opcionales.
---

## Motor

- **Unreal Engine 5.7** — el plugin se distribuye como binarios compilados para Unreal Engine 5.7. Usá el paquete que matchea tu build de 5.7.
- **Windows 64-bit** — el plugin se entrega para Win64. Otras plataformas hoy no están soportadas.

## Plugins requeridos

| Plugin | Por qué |
|---|---|
| `MetaHuman` | El avatar en sí. |
| `NNE` (incluido en UE) | Neural Network Engine. Lo usan los modelos ONNX de lip-sync. |

El runtime de lip-sync ML on-device viene **dentro de este plugin** — no requiere ningún plugin de lip-sync de terceros.

## Plugins opcionales

Cuando el plugin arranca, los detecta automáticamente. Si no están instalados, simplemente se omiten — nunca son obligatorios ni provocan un error.

| Plugin | Efecto cuando está presente |
|---|---|
| `ZenBlink` | Activa liveness de parpadeo automáticamente. |
| `ZenDyn` | Activa ruido dinámico de pose automáticamente. |

## Del lado del backend

Cualquier cosa que pueda abrir un socket TCP y enviar bytes puede controlar al avatar. No hay dependencias de Unreal hacia Python, Node ni ningún runtime concreto — el plugin es agnóstico al transporte por encima del socket.
