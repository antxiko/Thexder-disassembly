# Otras ediciones

Hemos comparado con la ROM de este desensamblado todos los volcados de *Thexder* que tenemos. Las direcciones son las del cartucho, y las fechas, las que llevan los volcados en el nombre.

**Todas las copias cambian el byte 0x48AF.** Es [el cero que estropea las copias](SECRETOS-Y-FALLOS.html): en el cartucho original hay un 36.

## Las otras ROM

| | En qué se diferencia |
|---|---|
| Tres volcados más del cartucho, y uno en disquete | 0x48AF vale 00, o 18 en uno de ellos: están preparados para cargarse en RAM |
| Uno de esos tres | tiene además **un truco puesto por alguien**: cambia el byte 0x410B, y con eso cualquier pausa llena la energía, sin pulsar W, A, O y SELECT. Lo hemos probado. También tiene a cero ocho bytes de los dibujos de los enemigos |

## Las cintas europeas

| | |
|---|---|
| Philips, *Chexder*, 1987 | tres volcados: una cinta suelta y dos recopilaciones |
| System 4, *Thexder*, 1986 | |

Por dentro son el mismo juego. Cambian el byte de la trampa y quitan la orden que pone el cartucho en la mitad alta de la memoria (0x4335), porque en una cinta no hay cartucho. El saludo de Wao sigue ahí.

El logotipo es el mismo, con THEXDER escrito en letras muy dibujadas. *Suposición nuestra:* el nombre *Chexder* puede venir de leer esa T como una C.

## Las revistas italianas

Varias revistas con cinta lo vendieron con otro nombre: **Xyder**, **Derex**, **Laserman**, **Reactor**, **Fortress**, **Lazer** y **Xerider**. Todas quitan la trampa, y casi todas borran el saludo de Wao y cambian los textos. Xyder lo deja.

## Las traducciones y las mejoras

Hay una traducción al español y otra al italiano, y dos versiones de aficionados que añaden sonido con otro chip. No las hemos desmontado; solo hemos visto qué bytes cambian.
