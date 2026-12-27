<img src="Resources/icon.png" width="128" alt="LoopPointer icon: a snake about to bite its own tail">

# LoopPointer: haz que el cursor del ratón dé la vuelta entre dos monitores en Mac

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [简体中文](README.zh-CN.md) · **Español**

Una pequeña app gratuita y de código abierto para la barra de menús que **conecta los dos extremos de tus monitores en Mac**. Si el cursor sale por el borde derecho de la pantalla derecha, vuelve a aparecer por el borde izquierdo de la pantalla izquierda, y al revés.

```
   ┌──────────────────┐┌────────────┐
┌─▶│ external monitor ││  MacBook   │──┐
│  └──────────────────┘└────────────┘  │
└──────────────────────────────────────┘
```

macOS solo deja pasar el cursor por donde se tocan las dos pantallas. LoopPointer conecta también los bordes exteriores.

## Funciones

- **Bucle en ambas direcciones**, hacia la izquierda y hacia la derecha.
- **Sin pausa después del salto.** macOS ignora el ratón durante unos 0,25 s cuando una app mueve el cursor. LoopPointer elimina esa pausa y conserva el impulso del movimiento.
- **Sin zonas muertas entre monitores de distinta altura.** El cursor pasa a la altura más cercana.
- **Respeta las esquinas activas** que hayas asignado en Ajustes del Sistema.
- **No necesita permiso de Accesibilidad.** Solo observa el movimiento del ratón y mueve el cursor.
- Opciones para dar la vuelta al arrastrar ventanas y archivos, y para abrirse al iniciar sesión.
- Escrita en Swift. Ocupa menos de 1 MB, no se conecta a la red y no recopila datos de uso.

## Instalación

1. Descarga `LoopPointer.zip` desde [Releases](https://github.com/dainslife/LoopPointer/releases/latest) y descomprímelo.
2. Mueve `LoopPointer.app` a la carpeta Aplicaciones y ábrela.
3. La app no está certificada por Apple, así que macOS la bloquea la primera vez. Ve a **Ajustes del Sistema → Privacidad y seguridad** y haz clic en **Abrir igualmente**.

Si prefieres compilarla, necesitas Xcode:

```bash
git clone https://github.com/dainslife/LoopPointer.git
cd LoopPointer
./build.sh install
```

## Uso

Funciona en cuanto la abres. Haz clic en su icono de la barra de menús para ver las opciones (el menú está solo en inglés).

**¿No ves el icono?** Puede que un gestor de la barra de menús lo oculte. Abre LoopPointer otra vez desde Spotlight y el mismo menú aparecerá junto al cursor.

## Requisitos y límites

- Solo funciona con **dos pantallas colocadas una al lado de la otra**. Con otra disposición, la app espera sin hacer nada.
- Creada para macOS 13 o posterior. Hasta ahora solo se ha probado en macOS 27 con chip de Apple, así que se agradecen comentarios sobre otros equipos.
- Para eliminar la pausa usa una función antigua y obsoleta de macOS. Si Apple la retira, el bucle seguirá funcionando, pero volverá la breve pausa.

## Preguntas frecuentes

### ¿Puede macOS pasar el cursor de un borde al otro sin una app?

No hay ningún ajuste integrado. En Ajustes del Sistema → Pantallas → Disposición solo se cambia por dónde se tocan las pantallas.

### ¿Por qué se atasca el cursor entre dos monitores?

Porque las pantallas tienen distinta altura o posición y parte del borde no tiene otra pantalla al lado. LoopPointer deja pasar el cursor por esas zonas.

### ¿Funciona con tres monitores, monitores apilados o una sola pantalla?

Todavía no. Si lo necesitas, abre un issue.

## Licencia

[AGPL-3.0](LICENSE). Puedes usar, modificar y compartir LoopPointer libremente, pero si distribuyes una versión modificada debes publicar su código con la misma licencia. Las versiones 0.1.0 y 0.1.1 se publicaron con licencia MIT.
