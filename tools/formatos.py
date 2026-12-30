#!/usr/bin/env python3
"""Lo que hay en la ROM de Thexder, leido con las mismas reglas que el juego. Sin dependencias."""
import os

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
with open(os.path.join(RAIZ, "thexder.rom"), "rb") as _f:
    ROM = _f.read()

NIVELES, ANCHO, ALTO = 10, 480, 44                                     # en letras de 8 x 8
PARED, TIPOS = 0x2A, 46                                                # el tipo 2A es un trozo de pared que se rompe
FUERTES = {0x25: 2, 0x26: 1, 0x17: 3, 0x1F: 3}                         # 0x4A72 y 0x4A76: como se mueven los de 99 golpes


def b(a):
    return ROM[a - 0x4000]


def W(a):
    return b(a) | b(a + 1) << 8


def B(a, n):
    return ROM[a - 0x4000:a - 0x4000 + n]


def suelta(a, marca=0xFF):
    """0x6D68: bytes tal cual; marca, valor y cuantos; dos marcas seguidas cierran. Devuelve los datos y donde acaba."""
    o = bytearray()
    while True:
        v = b(a)
        a += 1
        if v != marca:
            o.append(v)
            continue
        v = b(a)
        if v == marca:
            return bytes(o), a + 1
        o += bytes([v]) * b(a + 1)
        a += 2


def cabecera(n):
    """0x4825: cinco direcciones por nivel. Tiempo hasta que salen los perseguidores, tipos de enemigo, plano, lista de enemigos y trozos de columna."""
    return [W(0x4825 + 10 * n + 2 * k) for k in range(5)]


def tiempo(n):
    return cabecera(n)[0]


def tipos(n):
    """0x6BDC: los tipos de enemigo cuyos dibujos se cargan en ese nivel, y desde que letra."""
    a, o, c = cabecera(n)[1], {}, 0x60
    while b(a) != 0xFF:
        t = b(a)
        if t == 0:
            c = 0x10                                                   # el tipo 0 va siempre en la 10
        o[t] = c
        f = b(0x745E + 3 * t)
        while f & 3:
            c += 4 if f & 3 == 1 else 8
            f >>= 2
        a += 1
    return o


def trozos(n):
    """0x6A41: las columnas distintas del nivel, de 11 bytes (44 letras de 2 bits). Un byte 5x repite x en las cuatro letras, tantas veces como diga el siguiente."""
    a, o = cabecera(n)[4], bytearray()
    while True:
        v = b(a)
        a += 1
        if v >> 4 != 5:
            o.append(v)
            continue
        k = b(a)
        a += 1
        if not k:
            assert len(o) % 11 == 0, (n, len(o))
            return [bytes(o[i:i + 11]) for i in range(0, len(o), 11)], a
        o += bytes([(v & 3) * 0x55]) * k


def columnas(n):
    """0x6A83: que trozo va en cada una de las 480 columnas."""
    a, o = cabecera(n)[2], []
    while len(o) < ANCHO:
        v = b(a)
        a += 1
        if v == 0xFF:
            o += [b(a)] * b(a + 1)
            a += 2
        else:
            o.append(v)
    assert len(o) == ANCHO
    return o, a


def plano(n):
    """44 filas de 480 letras: 0 hueco, 1 suelo que hace daño, 2 y 3 pared."""
    t, c = trozos(n)[0], columnas(n)[0]
    return [[t[k][f >> 2] >> (6 - 2 * (f & 3)) & 3 for k in c] for f in range(ALTO)]


def enemigos(n):
    """0x6AB1: cuatro listas seguidas, una por byte de la ficha, con la repeticion FF valor cuantos. Devuelve fichas y donde acaba."""
    a = cabecera(n)[3]
    cuantos, a, l = b(a), a + 1, []
    for _ in range(4):
        o = []
        while len(o) < cuantos:
            v = b(a)
            a += 1
            if v == 0xFF:
                o += [b(a)] * b(a + 1)
                a += 2
            else:
                o.append(v)
        assert len(o) == cuantos
        l.append(o)
    f = []
    for y, x, t, q in zip(*l):
        w = (t << 8 | x) >> 1
        fuerte = q & 15 == 15
        tipo = w >> 9
        d = dict(y=y & 63, x=w & 511, tipo=tipo, aguante=99 if fuerte else q & 15, anda=FUERTES.get(tipo, 3) if fuerte else q >> 4, fuerte=fuerte)
        d["pared"] = bool(b(0x5A73 + 2 * tipo) & 16) and not y & 0x80
        f.append(d)
    return f, a


def premio(tipo):
    """0x5A72: energia y tope de energia que da, y puntos."""
    v, p = b(0x5A72 + 2 * tipo), b(0x5A73 + 2 * tipo) & 15
    return v >> 4, v & 15, puntos(p)


def puntos(n):
    """0x573C: cuatro bytes en decimal; el marcador lleva un cero fijo detras."""
    return int("".join("%02x" % x for x in B(0x573C + 4 * n, 4)[::-1])) * 10


LETRAS = suelta(0x79E4)[0]                                             # C000: 2688 bytes de dibujo y 2688 de color
SUELOS = suelta(0x8C70)[0]                                             # 24 bytes de dibujo por nivel; 240 mas alla, el color
FUENTE, FUENTE_COLOR = suelta(0x7692)[0], suelta(0x78B8)[0]


def suelo(n, v):
    """La letra v (1 a 3) del nivel n: ocho lineas de puntos y ocho de color."""
    k = 24 * n + 8 * (v - 1)
    return SUELOS[k:k + 8], SUELOS[240 + k:248 + k]


def bloques(n, tipo):
    """0x6C00: los dibujos de 2 x 2 letras de un tipo de enemigo (cada uno, 32 bytes y 32 de color). 1, tal cual; 2, tal cual y en espejo; 3, tal cual y cabeza abajo."""
    f, a, o = b(0x745E + 3 * tipo), W(0x745F + 3 * tipo) - 0xC000, []
    d = bytearray(LETRAS)
    for q in range(4):                                                 # 0x6BB8: el tipo 2A lleva la pared del nivel
        d[0xA60 + 8 * q:0xA68 + 8 * q], d[0x14E0 + 8 * q:0x14E8 + 8 * q] = suelo(n, 3)
    while f & 3:
        p, c = bytes(d[a:a + 32]), bytes(d[a + 0xA80:a + 0xAA0])
        o.append((p, c))
        m = f & 3
        if m == 2:
            p = bytes(int("{:08b}".format(p[(k ^ 8)])[::-1], 2) for k in range(32))
            c = bytes(c[k ^ 8] for k in range(32))
        elif m == 3:
            p, c = (bytes(x[(k ^ 16) & 0x18 | 7 - (k & 7)] for k in range(32)) for x in (p, c))
        if m > 1:
            o.append((p, c))
        a += 32
        f >>= 2
    return o


def anima(tipo):
    """0x5A16: cada cuantas vueltas cambia de dibujo, y los dibujos (en letras, de cuatro en cuatro). Cero figuras vale lo mismo que una."""
    a = W(0x5A16 + 2 * tipo)
    v = b(a)
    return v >> 4, list(B(a + 1, max(1, v & 15)))
