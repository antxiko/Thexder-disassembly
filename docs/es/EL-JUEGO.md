# El juego

En *Thexder* llevas un robot que se convierte en avión. Hay que cruzar diez niveles llenos de enemigos, cada uno de quince pantallas de ancho, y encontrar la salida. No hay vidas: solo una barra de energía.

![una partida](../imagenes/partida.gif)

*Los primeros quince segundos del nivel 1, jugados con las teclas y sin tocar nada.*

## Los mandos

| | Teclado | Mando de juego |
|---|---|---|
| andar y saltar | los cursores | la palanca |
| transformarse | abajo | abajo |
| disparar | la barra | el primer botón |
| escudo | SHIFT | el segundo botón |
| pausa | STOP | |
| dejar la partida | ESC y Q a la vez | |

Vale un mando en cualquiera de los dos puertos.

## El robot

![andar](../imagenes/anda.gif)

Anda, sube escalones de un bloque y da la vuelta en cuatro pasos. Mientras da la vuelta no puede disparar.

![saltar](../imagenes/salta.gif)

Salta dieciséis filas, tres cuartas partes de la zona de juego. Si dejas el botón apretado, vuelve a saltar al caer.

## El avión

![transformarse](../imagenes/transforma.gif)

Con **abajo** el robot se hace avión. El avión vuela en ocho direcciones y **no se para nunca**: si sueltas los mandos, sigue recto. Vuelve a ser robot al chocar, o si le pides una dirección muy distinta de la que lleva.

Ocupa una fila menos que el robot, y por eso cabe donde el otro no. Si choca en un pasillo tan bajo que el robot no cabría, **da media vuelta en el aire**:

![media vuelta](../imagenes/rebota.gif)

*El tapón del pasillo está puesto en la memoria.*

## El láser

![el láser del robot](../imagenes/laser.gif)

**El robot apunta solo.** Busca un enemigo hacia el lado al que mira, le da, y en la vuelta siguiente pasa a otro. Así los va atacando a todos a la vez.

![el láser del avión](../imagenes/laser_avion.gif)

El avión, en cambio, solo dispara hacia delante.

Disparar gasta: **un punto de energía cada 17 disparos**.

## La energía

Se empieza con 100, y el máximo que se puede tener, que en la pantalla pone **ENMAX**, también es 100. Ese tope sube al destruir algunos enemigos y al acabar cada nivel, hasta 500.

Se pierde un punto en cada vuelta del juego, quince por segundo, mientras un enemigo esté encima de ti o el robot lo pise. Tenerlo **al lado no quita nada**. También hacen daño los suelos con pinchos.

Se gana destruyendo enemigos: [aquí está lo que da cada uno](LOS-ENEMIGOS.html). La barra solo llega hasta 100; lo que pase de ahí se ve en el número.

## El escudo

![el escudo](../imagenes/escudo.gif)

Cuesta 10 de energía, y hacen falta al menos 20 para ponerlo. Dura 38 segundos, menos si te golpean. Pita cada vez más deprisa cuando se acaba.

Con el escudo, los enemigos que te tocan se van rompiendo. Dan sus puntos, pero **no dan energía**: eso solo lo hace el láser.

## La salida

![fin de nivel](../imagenes/fin_de_nivel.gif)

Está casi al final de cada nivel, en un pasillo bajo. Se pasa volando. Al salir:

| | Energía | ENMAX | Puntos |
|---|---|---|---|
| **sin haber usado el escudo** en ese nivel | +100 | +30 | 100.000 |
| habiéndolo usado | - | +10 | - |

## Si tardas

![los perseguidores](../imagenes/perseguidores.gif)

*Con el tiempo adelantado, y 500 de energía, puestos en la memoria.*

A los tres minutos y medio empiezan a salir **perseguidores** de los lados de la pantalla, uno por segundo. Aguantan 14 golpes y no se acaban. En el nivel 9 llegan antes, a los dos minutos y medio; en el 1 y el 10 tardarían más de una hora.

Cerca de la salida, abajo a la derecha del plano, ya no aparecen.

## Después del nivel 10

![la enhorabuena](../imagenes/enhorabuena.gif)

El juego da la enhorabuena y **sigue por el nivel 2**. Desde ahí casi todos los enemigos aguantan 16 golpes, y los perseguidores salen un poco antes en cada vuelta.

## Y si te quedas sin energía

![GAME OVER](../imagenes/game_over.gif)

*Con tres puntos de energía puestos en la memoria.*
