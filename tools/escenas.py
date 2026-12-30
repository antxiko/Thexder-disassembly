#!/usr/bin/env python3
"""Los GIF y las pantallas de la web: el cartucho ejecutado, con el estado puesto en la memoria para llegar antes a cada escena.
Uso: escenas.py CARPETA [nombre...]"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import imagenes as I  # noqa: E402
import pruebas as Q  # noqa: E402
from maquina import ENERGIA, FALTA, LISTA, TOPE, VUELTA, imagen  # noqa: E402
from PIL import Image  # noqa: E402

M = Q.M
MS = 1000 / 59.92                                                      # el cuadro del MSX japones


def pantalla(c, n):
    imagen(M.indices()).resize((512, 384), 0).save(os.path.join(c, n + ".png"))


class Graba:
    def __init__(self, nombre, recorte=None, esc=2, cada=4):
        self.n, self.r, self.e, self.c, self.t = nombre, recorte, esc, cada, []

    def foto(self):
        im = imagen(M.indices())
        if self.r:
            im = im.crop(self.r)
        im = im.resize((im.width * self.e, im.height * self.e), 0)
        if self.t and self.t[-1][1].tobytes() == im.tobytes():
            return
        self.t.append((M.cuadro, im))

    def cuadros(self, n, *finales):
        fin = M.cuadro + n
        while M.cuadro < fin:
            self.foto()
            q = M.hasta(*finales, tope=self.c) if finales else M.cuadros(self.c)
            if q is not None:
                return q
        return None

    def pulsa(self, n, *t):
        """n vueltas del juego con esas teclas."""
        M.pulsa(*t)
        q = self.cuadros(4 * n)
        M.pulsa()
        return q

    def guarda(self, carpeta, pausa=60):
        fin = M.cuadro + pausa
        cs = [round(t * MS / 10) for t, _ in self.t] + [round(fin * MS / 10)]
        d = [max(2, b - a) * 10 for a, b in zip(cs, cs[1:])]
        ims = [i for _, i in self.t]
        ims[0].save(os.path.join(carpeta, self.n + ".gif"), save_all=True, append_images=ims[1:], duration=d, loop=0, optimize=False, disposal=1)
        print("%-22s %4d fotos %6.1f s" % (self.n, len(ims), sum(d) / 1000), flush=True)


def sala(x=300, avion=None, y=None, n=0, lado=0):
    """La sala grande del nivel 1, sin enemigos."""
    m = Q.nuevo(n)
    Q.sin_enemigos()
    m.vueltas(1)
    Q.pon(x, y or 39, avion, lado)
    m.vueltas(3)
    return m


def pon_enemigo(i, x, y, tipo, golpes=1, anda=0, despierto=False):
    """La linea i de la lista: el juego lo despierta en la vuelta siguiente. Sus dibujos han de ser de los que carga el nivel."""
    a = LISTA + 4 * i
    M.mem[a], M.mem[a + 1], M.mem[a + 2], M.mem[a + 3] = y | (0x80 if despierto else 0), x & 255, x >> 8 | tipo << 1, anda << 4 | golpes


def titulo(c):
    M.recupera(Q.E0)
    M.cuadros(3)
    im = imagen(M.indices())
    im.resize((512, 384), 0).save(os.path.join(c, "portada.png"))
    im.crop((40, 40, 224, 88)).resize((552, 144), 0).save(os.path.join(c, "logotipo.png"))
    M.pulsa("espacio")
    M.hasta(0x668A)
    M.pulsa()
    M.hasta(VUELTA)
    M.pulsa("esc", "Q")
    M.hasta(0x6086)
    M.pulsa()
    M.cuadros(5)
    M.pulsa("espacio")
    M.hasta(0x6606)
    M.pulsa()
    g = Graba("portada_sube", cada=2)
    g.cuadros(90)
    g.guarda(c, 90)


def partida(c):
    Q.nuevo(0)
    g = Graba("partida")
    g.cuadros(30)
    for _ in range(3):
        g.pulsa(60, "derecha", "espacio")
        g.pulsa(14, "derecha", "arriba", "espacio")
    g.guarda(c, 20)


def anda(c):
    sala(300)
    g = Graba("anda", (40, 96, 216, 168), 2)
    g.cuadros(20)
    g.pulsa(18, "derecha")
    g.cuadros(20)
    g.pulsa(24, "izquierda")
    g.cuadros(30)
    g.guarda(c, 10)


def salta(c):
    sala(300)
    g = Graba("salta", (40, 0, 216, 168), 2)
    g.cuadros(20)
    g.pulsa(18, "arriba")
    g.cuadros(80)
    g.pulsa(12, "arriba", "derecha")
    g.cuadros(80)
    g.guarda(c, 10)


def transforma(c):
    sala(300)
    g = Graba("transforma")
    g.cuadros(20)
    g.pulsa(4, "abajo")
    g.cuadros(32)
    for t in (("arriba", "derecha"), ("arriba",), ("arriba", "izquierda"), ("izquierda",), ("abajo", "izquierda"), ("abajo",), ("abajo", "derecha"), ("derecha",)):
        g.pulsa(7, *t)
    g.pulsa(16, "izquierda")
    g.cuadros(50)
    g.guarda(c, 10)


def rebota(c):
    """En un pasillo de tres filas no cabe el robot: el avion que topa da media vuelta. El tapon es un trozo de pared puesto en la memoria."""
    m = Q.nuevo(2)
    Q.sin_enemigos()
    Q.pon(27, 11, 0)
    for f in (11, 12, 13):
        m.mem[0xCE58 + 120 * f + 9] = 0xFF
    m.vueltas(1)
    g = Graba("rebota", (0, 16, 256, 128), 2)
    g.cuadros(4 * 60)
    g.guarda(c, 10)


def laser(c):
    sala(300)
    for i, (x, y, t) in enumerate(((310, 26, 0x14), (311, 34, 0x13), (312, 39, 0x14), (292, 28, 0x13), (289, 39, 0x14), (306, 24, 0x13))):
        pon_enemigo(i, x, y, t, 6)
    g = Graba("laser")
    g.cuadros(12)
    g.pulsa(34, "espacio")
    g.pulsa(3, "izquierda")
    g.cuadros(20)
    g.pulsa(24, "espacio")
    g.cuadros(20)
    g.guarda(c, 20)


def laser_avion(c):
    sala(283, 0, 30)
    for i, x in enumerate((299, 303, 311)):
        pon_enemigo(i, x, 30, 0x14, 3)
    g = Graba("laser_avion")
    g.pulsa(28, "espacio")
    g.cuadros(10)
    g.guarda(c, 20)


def escudo(c):
    sala(292)
    for i, x in enumerate((304, 307, 310)):
        pon_enemigo(i, x, 34 - 4 * i, 0x22, 5, 4)
    g = Graba("escudo")
    g.cuadros(20)
    g.pulsa(3, "shift")
    g.cuadros(20)
    g.pulsa(14, "derecha")
    g.cuadros(160)
    g.guarda(c, 20)


def muros(c):
    """La pared que se rompe: seis trozos seguidos, puestos en la sala grande del nivel 1."""
    sala(296)
    for i in range(6):
        pon_enemigo(i, 304 + 2 * (i // 2 % 3), 39 + 2 * (i % 2), F.PARED, 0)
    M.vueltas(1)
    g = Graba("pared_que_se_rompe")
    g.cuadros(30)
    g.pulsa(30, "espacio")
    g.pulsa(12, "derecha")
    g.guarda(c, 20)


def disfraz(c):
    """Nivel 5: el tulipan que parece pared hasta que le da el laser."""
    n = 4
    k = Q.indice(n, 0x1B, 1)
    e = F.enemigos(n)[0][k]
    m = Q.nuevo(n)
    Q.sin_enemigos(k)
    p = F.plano(n)
    y = next(y for y in range(e["y"] - 4, e["y"] + 1) if all(p[y + 4][x] for x in (e["x"] - 7, e["x"] - 6)))
    Q.pon(e["x"] - 7, y)
    m.vueltas(2)
    g = Graba("disfrazado")
    g.cuadros(30)
    g.pulsa(30, "espacio")
    g.cuadros(20)
    g.guarda(c, 20)


def perseguidores(c):
    m = Q.nuevo(1)
    Q.sin_enemigos()
    Q.pon(100, 28)
    m.vueltas(3)
    m.pw(FALTA, 2)
    m.pw(TOPE, 500)
    m.pw(ENERGIA, 500)
    g = Graba("perseguidores")
    g.cuadros(4 * 50)
    for _ in range(3):
        g.pulsa(16, "espacio")
        g.pulsa(3, "izquierda")
        g.pulsa(16, "espacio")
        g.pulsa(3, "derecha")
    g.guarda(c, 20)


def mueve(nombre, tipo, anda, y, c, n=0, x=312, vueltas=60, yo=300):
    sala(yo, n=n)
    for i in range(2):
        pon_enemigo(i, x + 3 * i, y - 6 * i, tipo, 14, anda)
    g = Graba(nombre)
    g.cuadros(4 * vueltas)
    g.guarda(c, 20)


def maneras(c):
    mueve("anda_en_diagonal", 0x22, 1, 28, c)
    mueve("anda_volando", 0x22, 4, 28, c)
    mueve("anda_y_cae", 0x16, 5, 28, c)
    mueve("anda_cayendo", 0x1E, 2, 28, c, vueltas=30)
    mueve("anda_al_azar", 0x16, 7, 36, c, vueltas=90)
    mueve("anda_al_centro", 0x20, 3, 34, c)


def nave(c):
    """La del ultimo nivel, de cien golpes en cada una de las tres piezas verdes."""
    m = Q.nuevo(9)
    Q.pon(40, 26)
    m.pw(TOPE, 500)
    m.pw(ENERGIA, 500)
    m.vueltas(2)
    pantalla(c, "nave")
    g = Graba("nave")
    g.cuadros(40)
    g.pulsa(150, "espacio")
    g.guarda(c, 20)


def fin(n, nombre, c, escudo=0):
    m = Q.nuevo(n)
    Q.sin_enemigos()
    m.mem[0xF2EA] = escudo
    Q.pon((74 if n == 9 else 462) - 12, 33, 0)
    m.vueltas(1)
    g = Graba(nombre)
    g.cuadros(900, 0x46EC)
    m.hasta(VUELTA, 0x5F75, tope=600)
    g.cuadros(100 if n < 9 else 200)
    if n == 9:
        g.pulsa(3, "espacio")
        g.cuadros(60)
    g.guarda(c, 20)


def final(c):
    fin(0, "fin_de_nivel", c)
    fin(9, "enhorabuena", c)


def muerte(c):
    m = sala(300)
    m.pw(ENERGIA, 3)
    pon_enemigo(0, 303, 41, 0x14, 8)
    g = Graba("game_over")
    g.pulsa(8, "derecha")
    g.cuadros(1200, 0x6086)
    g.cuadros(150)
    g.guarda(c, 60)


def truco(c):
    m = sala(300)
    m.pw(ENERGIA, 25)
    m.pw(TOPE, 300)
    m.pulsa("shift")                                                   # para que la barra se pinte con lo que hay
    m.vueltas(2)
    m.pulsa()
    m.vueltas(4)
    g = Graba("truco")
    g.cuadros(30)
    M.pulsa("stop")
    g.cuadros(8)
    M.pulsa()
    g.cuadros(30)
    M.pulsa("W", "A", "O", "select")
    g.cuadros(12)
    M.pulsa()
    g.cuadros(40)
    M.pulsa("stop")
    g.cuadros(8)
    M.pulsa()
    g.pulsa(10, "derecha")
    g.guarda(c, 60)


def niveles(c):
    """Como empieza cada nivel, tal como se entra de verdad: volando."""
    o = Image.new("RGB", (5 * 260 + 4, 2 * 196 + 4), I.FONDO)
    for n in range(10):
        if n:
            m = Q.nuevo(n - 1)
            Q.sin_enemigos()
            Q.pon(458, 33, 0)
            assert m.hasta(0x46EC, tope=2000)
            assert m.hasta(VUELTA) is not None
        else:
            m = Q.nuevo(0)
        m.vueltas(2)
        o.paste(imagen(m.indices()).convert("RGB"), (4 + n % 5 * 260, 4 + n // 5 * 196))
    o.convert("P", palette=Image.ADAPTIVE, colors=32).save(os.path.join(c, "entradas.png"))


def enemigos(c):
    """Un GIF por tipo, dibujado desde la ROM al ritmo que manda su tabla de figuras."""
    for t in range(F.TIPOS):
        n = next((n for n in range(F.NIVELES) if any(e["tipo"] == t for e in F.enemigos(n)[0])), 0)
        ritmo, pasos = F.anima(t)
        b = F.bloques(n, t)
        if t == 0:                                                     # un dibujo por rumbo, no por paso
            ritmo, pasos = 4, [v - 0x10 for v in F.B(0x5C55, 8)]
        ims = []
        for q in pasos:
            im = Image.new("RGB", (18, 18))
            I.bloque(im.load(), 1, 1, b[q // 4])
            ims.append(im.resize((72, 72), 0).convert("P", palette=Image.ADAPTIVE, colors=16))
        ims[0].save(os.path.join(c, "enemigo_%02x.gif" % t), save_all=True, append_images=ims[1:], duration=round(ritmo * 4 * MS / 10) * 10, loop=0, disposal=1)


def figuras(c):
    """Las 28 figuras de Thexder, copiadas de la VRAM despues de que el juego suba cada una."""
    o = Image.new("RGB", (10 * 28 + 4, 3 * 40 + 4), I.FONDO)
    for k in range(28):
        m = sala(300)
        m.mem[0xF2D0] = 2
        assert m.hasta(0x44A4) is not None                             # la interrupcion va a copiar la figura
        m.mem[0xF2B4] = k
        m.mem[0xF2C6] = 0x48 if k < 8 or k in (0x18, 0x1A) else 0x60
        m.cuadros(1)
        im = Image.new("RGB", (24, 32))
        for q in range(9 if m.mem[0xF2C6] == 0x48 else 12):
            v = 0x820 + 8 * q
            I.letra(im.load(), 8 * (q % 3), 8 * (q // 3), m.vram[v:v + 8], m.vram[0x2000 + v:0x2008 + v])
        o.paste(im, (4 + k % 10 * 28, 4 + k // 10 * 40))
    o = o.resize((o.width * 3, o.height * 3), 0)
    o.convert("P", palette=Image.ADAPTIVE, colors=32).save(os.path.join(c, "figuras.png"))


ESCENAS = (titulo, partida, anda, salta, transforma, rebota, laser, laser_avion, escudo, muros, disfraz, perseguidores, maneras, nave, final, muerte, truco, niveles, enemigos, figuras)

if __name__ == "__main__":
    for e in ESCENAS:
        if len(sys.argv) < 3 or e.__name__ in sys.argv[2:]:
            e(sys.argv[1])
