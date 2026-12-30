#!/usr/bin/env python3
"""Los dibujos de la web que salen directamente de la ROM: los diez planos con sus enemigos, los enemigos, Thexder, las paredes y las letras.
Uso: imagenes.py CARPETA"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import vdp  # noqa: E402
from PIL import Image  # noqa: E402

P = [tuple(c) for c in vdp.PALETA]
P[0] = (0, 0, 0)
FONDO = (40, 40, 52)


def letra(px, x, y, p, c):
    """Ocho lineas de puntos y ocho de color en (x, y)."""
    for j in range(8):
        for i in range(8):
            px[x + i, y + j] = P[c[j] >> 4 if p[j] >> (7 - i) & 1 else c[j] & 15]


def bloque(px, x, y, d):
    """2 x 2 letras, por filas."""
    p, c = d
    for k in range(4):
        letra(px, x + 8 * (k & 1), y + 8 * (k >> 1), p[8 * k:8 * k + 8], c[8 * k:8 * k + 8])


def marco(px, x, y, color, n=16):
    for i in range(n):
        px[x + i, y] = px[x + i, y + n - 1] = px[x, y + i] = px[x + n - 1, y + i] = color


def rotulo(t):
    o = Image.new("RGB", (8 * len(t), 8))
    for i, c in enumerate(t):
        k = 8 * ord(c)
        if c != " ":
            letra(o.load(), 8 * i, 0, F.FUENTE[k:k + 8], F.FUENTE_COLOR[k:k + 8])
    return o


def dibujo_de(n, tipo, paso=0):
    """El dibujo que lleva el tipo en ese paso de su animacion."""
    b = F.bloques(n, tipo)
    return b[F.anima(tipo)[1][paso] // 4 % len(b)]


def nivel(n, enemigos=True):
    """El plano entero, 3840 x 352. Marco amarillo: disfrazado de pared hasta el primer golpe. Marco blanco: trozo de pared que se rompe."""
    im = Image.new("RGB", (8 * F.ANCHO, 8 * F.ALTO))
    px = im.load()
    for f, fila in enumerate(F.plano(n)):
        for c, v in enumerate(fila):
            if v:
                letra(px, 8 * c, 8 * f, *F.suelo(n, v))
    if enemigos:
        for e in F.enemigos(n)[0]:
            if e["y"] < 43:
                bloque(px, 8 * e["x"], 8 * e["y"], dibujo_de(n, e["tipo"]))
                if e["pared"] or e["tipo"] == F.PARED:
                    marco(px, 8 * e["x"], 8 * e["y"], P[15] if e["tipo"] == F.PARED else P[10])
    x, y = (74 if n == 9 else 462), 33                                 # 0x5E2F: donde se acaba el nivel
    marco(px, 8 * x, 8 * y, P[2], 24)
    return im


def tiras(n):
    """El nivel en cuatro tiras de 120 columnas, para que quepa."""
    im = nivel(n)
    o = Image.new("RGB", (960, 4 * 352 + 3 * 16), FONDO)
    for k in range(4):
        o.paste(im.crop((960 * k, 0, 960 * k + 960, 352)), (0, k * 368))
    return o


def suelos(esc=4):
    """Las tres letras de cada nivel: 1, la que quema; 2 y 3."""
    o = Image.new("RGB", (10 * 34 + 2, 40), FONDO)
    px = o.load()
    for n in range(10):
        x = 4 + 34 * n
        o.paste(rotulo("%02d" % (n + 1)), (x + 4, 2))
        for v in (1, 2, 3):
            for k in range(3):
                letra(px, x + 8 * k, 4 + 8 * v + v, *F.suelo(n, v))
    return o.resize((o.width * esc, o.height * esc), Image.NEAREST)


def main(d):
    os.makedirs(d, exist_ok=True)

    def g(n, im):
        im.convert("P", palette=Image.ADAPTIVE, colors=32).save(os.path.join(d, n + ".png"), optimize=True)
    for n in range(10):
        t = tiras(n)
        g("nivel_%02d" % (n + 1), t)
        g("nivel_%02d_peq" % (n + 1), t.resize((480, t.height // 2), Image.BOX))
    g("suelos", suelos())


if __name__ == "__main__":
    main(sys.argv[1])
