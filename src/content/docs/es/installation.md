---
title: Instalación
description: Cómo meter el plugin AvatarDirector en tu proyecto de Unreal.
---

El plugin se entrega como una carpeta `AvatarDirector` ya compilada que va dentro de `Plugins/` en un proyecto de Unreal Engine 5.7. Los binarios ya vienen compilados para la versión del motor soportada — no compilás el plugin vos, y no hace falta código C++ ni un compilador.

## 1. Copia directa (recomendado)

Copiá la carpeta `AvatarDirector` al directorio `Plugins/` de tu proyecto (creá `Plugins/` si no existe). Simple, autocontenido, fácil de auditar. Es el método estándar para la distribución compilada.

## 2. Carpeta compartida entre proyectos (opcional)

Si mantenés una sola copia de la carpeta del plugin para varios proyectos, podés apuntar cada `Plugins/AvatarDirector` a ella con un junction/symlink de directorio, o trackearla como submódulo de git. Es una comodidad opcional para setups multi-proyecto — la mayoría solo necesita la Estrategia 1.

## Después de instalar

1. Añadí `AvatarDirector` al array `Plugins` de tu `.uproject`, o activalo desde el panel **Plugins** del editor (Edit → Plugins) y reiniciá el editor.
2. Verificá que los [plugins requeridos](/avatardirector-docs/es/prerequisites/#plugins-requeridos) también estén activados.
3. Abrí el proyecto. Los binarios precompilados cargan automáticamente. Si el editor ofrece recompilar módulos faltantes, los binarios no están o están compilados para otra versión del motor — asegurate de tener el paquete que matchea tu build de Unreal Engine 5.7, en vez de intentar compilar (no se entrega código C++).
4. Colocá un actor **AvatarDirector** en tu nivel (buscá "AvatarDirector" en el panel **Place Actors**) para un setup colocado en el nivel, o hacé que tu GameMode lo spawee en runtime. Ver los patrones de integración en tu kit para ambos enfoques.

## Verificar la instalación

El plugin está bien cableado si:

- `AvatarDirector.dll` aparece en `Plugins/AvatarDirector/Binaries/Win64/` (Windows 64-bit es la plataforma soportada).
- El listener TCP loguea `Listening on port 4500` al cargar el nivel.
- Un backend que se conecta puede enviar un frame de audio y la boca del avatar se mueve.

Para un sanity check end-to-end, se incluye un smoke test stdlib-only (`smoke_test.py`) con la distribución del plugin — corrélo contra una sesión activa para ejercitar cada tipo de comando. Ver [Soporte § triage](/avatardirector-docs/es/reference/support/#1-before-opening-anything--quick-triage) para cómo usarlo.
