# Por dentro

El cartucho entero, 32.768 bytes, está explicado: 10.651 bytes de código y 22.117 de datos. De sus 5.272 instrucciones, 2.291 llevan comentario (el 43,5 %).

## Rehacer la ROM

Hace falta la ROM, que aquí no se distribuye, con el nombre `thexder.rom`.

    make verify    vuelve a montar el listado y lo compara byte a byte
    make sanity    comprueba que no queda ningún byte sin explicar
    make web       esta web

El volcado es el que GoodMSX da por bueno (sha1 a2109da08b1921c4b3b47c6847598d424581b508).

## Una vuelta del juego

El bucle está en `vuelta` (0x40B1). Espera cuatro cuadros, así que hay **15 vueltas por segundo**, y en cada una:

1. mueve todos los objetos (`mueve_fichas`, 0x4889);
2. copia a la pantalla las 21 filas de la zona de juego (`pinta_zona`, 0x41EF);
3. mira si algo hace daño (`mira_golpes`, 0x5603);
4. mira si has llegado a la salida (`mira_final`, 0x5E2F);
5. suma o resta la energía (`cambia_energia`, 0x5968).

La música, los sprites y la figura de Thexder van aparte, en `interrupcion` (0x4339), sesenta veces por segundo.

## Los objetos

Son 56 fichas de 32 bytes a partir de 0xE300: Thexder, 42 enemigos, 5 estallidos y 8 trozos de láser. El primer byte dice la clase, y con él se elige la rutina.

## Cómo se guarda un nivel

El plano de un nivel son 480 x 44 = 21.120 letras. En la ROM está en tres partes:

| | Qué es |
|---|---|
| **trozos** | las columnas distintas, de 44 letras a 2 bits cada una: 11 bytes |
| **columnas** | qué trozo va en cada una de las 480 |
| **enemigos** | cuatro listas: fila, columna, tipo, y golpes con la manera de moverse |

Las tres llevan las repeticiones comprimidas. El nivel que más ocupa, el 9, son 1.701 bytes, y el 10, solo 207. `monta_plano` (0x6A41) lo deja entero en la RAM, en 0xCE58, en 5.280 bytes.

Cada letra vale 0 (hueco), 1 (pinchos), 2 o 3 (pared). **Los enemigos se marcan en el plano como si fueran pared**, y así ninguno se mete dentro de otro sin tener que compararlos.

## El láser del robot

`apunta` (0x6105) recorre los enemigos desde el último al que disparó y divide las distancias para sacar la pendiente. Con ella coloca ocho sprites en fila, y cada uno mira en dos puntos si ha tocado algo.

## La memoria

| | |
|---|---|
| 0xC000 | las figuras de Thexder, ya descomprimidas |
| 0xCE58 | el plano del nivel |
| 0xE300 | las 56 fichas |
| 0xEAD8 | la zona de juego, una letra por byte |
| 0xEEEB | las cinco voces del sonido |
| 0xEF70 | la lista de enemigos del nivel |
| 0xF280 | las variables |

## Cómo se ha comprobado

- Los diez planos, las diez listas de enemigos y los dibujos de cada tipo, sacados de la ROM con un programa nuestro, son iguales a los que deja el juego en la memoria y en la pantalla: **211.200 letras, 913 enemigos, 0 diferencias**.
- Los puntos, la energía y el tope de los 46 tipos de enemigo están medidos uno a uno, destruyéndolos en el juego ejecutado.
- La salida se ha probado en los diez niveles.

**Lo que no se ha hecho:** jugar cada nivel de principio a fin. A cada situación se llega poniendo el estado en la memoria, así que no podemos dar un camino completo por ninguno.
