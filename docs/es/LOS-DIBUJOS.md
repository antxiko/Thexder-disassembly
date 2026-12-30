# Los dibujos

## La portada

![la portada](../imagenes/portada.png)

![el logotipo sube](../imagenes/portada_sube.gif)

El logotipo sube por la pantalla en quince pasos.

## Thexder

![las figuras](../imagenes/figuras.png)

Son 28 figuras: ocho de avión, seis de andar hacia cada lado, dos agachado al caer, dos girando y cuatro a medio transformar. Queda una más, los restos, que solo sale en GAME OVER.

En la ROM está casi solo la mitad: las que miran a la izquierda se hacen al empezar, dando la vuelta a las otras. **Thexder no es un sprite.** Está hecho de letras, como el suelo, y por eso se mueve de ocho en ocho puntos.

## Las paredes

![las paredes](../imagenes/suelos.png)

Tres letras por nivel: arriba, los pinchos que hacen daño; debajo, las dos de pared.

## Los sprites

El láser, los estallidos y el escudo sí son sprites. El láser son ocho en fila, y hay dibujos para varias inclinaciones. El láser y los estallidos cambian de color sin parar.

El MSX no puede enseñar más de cuatro sprites en la misma línea. Para que no falten siempre los mismos, el juego los pinta **un cuadro en un orden y el siguiente al revés**.

## Cómo están hechos los GIF

Todo sale de ejecutar la ROM en un emulador nuestro. Para no jugar horas hasta cada situación, en muchos **se ha tocado la memoria**:

| | Qué se ha tocado |
|---|---|
| portada, una partida | nada |
| andar, saltar, transformarse, láser, escudo, pared que se rompe, maneras de moverse | el sitio de Thexder, en una sala vacía del nivel 1, y los enemigos que salen en cada uno |
| media vuelta | el sitio de Thexder y un tapón en el pasillo |
| disfrazado | el nivel, el sitio de Thexder y los enemigos que sobran |
| perseguidores | el nivel, el tiempo que faltaba y la energía |
| la nave | el nivel, el sitio de Thexder y la energía |
| fin de nivel y enhorabuena | el nivel y el sitio de Thexder, a unos pasos de la salida; sin enemigos |
| GAME OVER y el truco | la energía y el sitio de Thexder |

Los mapas y los enemigos de las tablas están dibujados directamente desde la ROM.
