# Secretos y fallos

Todo lo de esta página está leído en el listado y comprobado en el emulador, salvo donde se dice.

## El truco: W, A, O y SELECT

![el truco](../imagenes/truco.gif)

*Con la energía casi gastada y 300 de tope, puestos en la memoria.*

1. Pulsa **STOP** para parar el juego.
2. Mantén apretadas **W, A, O y SELECT** a la vez.
3. Vuelve a pulsar STOP.

La energía se llena **hasta tu máximo**. Funciona **una vez por partida**, y tiene un precio: esa partida ya no cuenta para el récord, y al acabar los diez niveles no hay enhorabuena. Lo mira `clave_wao` (0x6702).

WAO es quien firma el saludo escondido en la ROM.

## La trampa para copias

El juego tiene una lista de 56 objetos y, en cada vuelta, salta a la rutina de cada uno. **Justo antes de saltar escribe un cero sobre la primera instrucción de esa misma rutina** (0x48AF).

En un cartucho no pasa nada: la ROM no se puede escribir. Pero quien copiara el juego a una cinta o a un disquete tenía que cargarlo en RAM, y ahí el cero sí se escribe. Lo hemos probado: ejecutado desde RAM, el programa se cuelga al empezar la partida.

No sabemos si está puesto a propósito, pero no tiene otra utilidad.

La trampa se desactiva cambiando **un solo byte**. Es justo lo que hacen todas las copias que hemos mirado: [aquí están](OTRAS-EDICIONES.html).

## Lo que se esconde en las paredes

Hay enemigos [disfrazados de pared](LOS-ENEMIGOS.html) que dan 15 de energía y suben el tope, y trozos de pared que se rompen. En [los mapas](LOS-NIVELES.html) van con un marco. No hace falta saber dónde están: el láser del robot les apunta solo, así que **si dispara hacia una pared, ahí hay algo**.

## No usar el escudo tiene premio

Al acabar un nivel sin haberlo puesto: 100.000 puntos, 100 de energía y 30 de tope. Usándolo, solo 10 de tope. El juego no lo explica en ninguna pantalla.

## El punto ciego

Mientras salta o cae, el robot no puede disparar a un enemigo que tenga **justo debajo**. Si la línea es más vertical que dos a uno, `apunta_demasiado` (0x61D0) deja la vuelta sin disparo. Con el enemigo ocho filas más abajo, solo le da si está al menos cuatro columnas hacia el lado al que mira. Hacia arriba no hay ese límite.

## Del nivel 100 en adelante

El juego no se acaba, y el número de nivel solo tiene dos cifras. En el nivel 101 se vería **:1**, porque los dos puntos van detrás del 9 en el juego de letras. Lo hemos visto poniendo el número en la memoria.

## Restos

- Los de cien golpes son de **112** desde la segunda vuelta: a cada enemigo se le ponen 15 más el golpe final, pero en vez de sustituir los 99 que ya tenían, el juego junta los bits de los dos números, y sale 111.
- `manda_otra_cosa` (0x4BBC) y `lee_vram` (0x4662) son trozos de programa a los que no llega nadie. Lo sabemos por el listado, donde ningún salto va a ellos.
- En 0x43EF y en 0x4C35 hay un salto que no cambia nada: el primero va a la instrucción siguiente y el segundo no se cumple nunca.
- En 0x6855 hay una segunda copia de los registros de vídeo que no usa nadie.
