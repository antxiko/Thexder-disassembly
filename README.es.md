# Thexder - desensamblado comentado

*(Also [in English](README.md).)*

El desensamblado comentado de **Thexder** (Game Arts, 1986) para MSX, un cartucho de 32 KB.

- **100 %** del binario explicado: 10.651 bytes de código y 22.117 de datos con nombre; ni un byte sin asignar.
- **43,5 %** de las instrucciones comentadas, 671 rutinas y etiquetas.
- El listado reensambla en el volcado **byte a byte** (`make verify`).
- Los diez niveles enteros en mapa, con sus 913 enemigos: [LOS NIVELES](docs/es/LOS-NIVELES.md).
- Todos los enemigos animados, con los golpes que aguantan y lo que dan: [LOS ENEMIGOS](docs/es/LOS-ENEMIGOS.md).
- El truco de las teclas W, A, O y SELECT, y el cero que estropea las copias: [SECRETOS Y FALLOS](docs/es/SECRETOS-Y-FALLOS.md).
- Cada imagen y cada sonido sale de leer la ROM o de ejecutarla en un MSX emulado por nosotros.

La web: <https://antxiko.github.io/Thexder-disassembly/es/>
(en inglés: <https://antxiko.github.io/Thexder-disassembly/>).

## Rehacerlo

La imagen del original no se distribuye. Pon la tuya en la raíz como `thexder.rom` (sha1 `a2109da0...`) y ejecuta `make`. Los detalles están en [POR DENTRO](docs/es/POR-DENTRO.md).

## Legal

El juego es de sus titulares. La licencia de `LICENSE` cubre solo las herramientas, los comentarios, el análisis y la documentación. Lee [AVISO-LEGAL.md](AVISO-LEGAL.md).
