<img src="Resources/icon.png" width="128" alt="LoopPointer icon: a snake about to bite its own tail">

# LoopPointer: pasa el ratón al otro monitor por cualquiera de los dos lados en Mac

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [简体中文](README.zh-CN.md) · **Español**

<img src="Resources/demo.gif" width="720" alt="Primer plano del puntero: sale por el borde derecho del monitor 2, entra por el borde izquierdo del monitor 1 y luego vuelve en sentido contrario">

<sub>Animación ilustrativa. El borde iluminado es el lado que normalmente está bloqueado; la app no añade efectos visuales.</sub>

¿Usas un MacBook con un monitor externo? macOS solo deja pasar el ratón por el lado donde se tocan las dos pantallas. Si vas hacia el otro lado, el cursor se queda parado en el borde.

**LoopPointer es una pequeña app gratuita para Mac que abre también el otro lado.** Vayas a la izquierda o a la derecha, siempre llegas al otro monitor.

```
   ┌──────────────────┐┌────────────┐
┌─▶│ external monitor ││  MacBook   │──┐
│  └──────────────────┘└────────────┘  │
└──────────────────────────────────────┘
```

## ¿Te suena?

- «El ratón solo pasa al segundo monitor por un lado».
- «Tengo que arrastrar el ratón por las dos pantallas para volver».
- «El cursor se queda en el borde y no pasa al otro monitor».
- «El ratón se atasca en la esquina entre el MacBook y el monitor externo».
- «Quiero que el ratón salga por el lado opuesto de la pantalla».

Si es así, esta app es para ti.

## Funciones

- **Bucle en ambas direcciones**, hacia la izquierda y hacia la derecha.
- **Sin pausa después del salto.** macOS ignora el ratón durante unos 0,25 s cuando una app mueve el cursor. LoopPointer elimina esa pausa y conserva el impulso del movimiento.
- **Sin zonas muertas entre monitores de distinta altura.** El cursor pasa a la altura más cercana.
- **Respeta las esquinas activas** que hayas asignado en Ajustes del Sistema.
- **Mantén pulsada ⌥ Opción para detenerte en el borde**, por ejemplo, para agarrar una barra de desplazamiento.
- **Descansa al desconectar el monitor.** Con una sola pantalla, deja de vigilar el ratón.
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

### ¿Por qué el ratón solo pasa al segundo monitor por un lado en Mac?

macOS sigue la disposición de Ajustes del Sistema → Pantallas → Disposición. Si el monitor externo está a la izquierda del MacBook, el cursor solo puede pasar por el borde que comparten. Los bordes exteriores no llevan a ninguna parte. LoopPointer los conecta.

### ¿Puedo llegar al otro monitor yendo tanto a la izquierda como a la derecha?

Sí, eso es justo lo que hace LoopPointer. Si sales por el borde derecho de la pantalla derecha, entras por el borde izquierdo de la pantalla izquierda, y al revés.

### ¿Puede macOS pasar el cursor de un borde al otro sin una app?

No hay ningún ajuste integrado. En Ajustes del Sistema → Pantallas → Disposición solo se cambia por dónde se tocan las pantallas.

### ¿Por qué se atasca el cursor entre dos monitores?

Porque las pantallas tienen distinta altura o posición y parte del borde no tiene otra pantalla al lado. LoopPointer deja pasar el cursor por esas zonas.

### ¿Funciona con tres monitores, monitores apilados o una sola pantalla?

Todavía no. Si lo necesitas, abre un issue.

## Licencia

[AGPL-3.0](LICENSE). Puedes usar, modificar y compartir LoopPointer libremente, pero si distribuyes una versión modificada debes publicar su código con la misma licencia. Las versiones 0.1.0 y 0.1.1 se publicaron con licencia MIT.
