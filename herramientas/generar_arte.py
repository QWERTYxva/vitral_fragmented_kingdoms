"""Genera el arte de la catedral y del encapuchado.

Uso, desde la raíz del proyecto:  python3 herramientas/generar_arte.py
Necesita Pillow y numpy. Sobrescribe assets/Catedral, assets/Encapuchado y
los tiles propios de assets/Tilemap/vitral_tilemap.png.

Colores con significado: los píxeles muy saturados azules, rojos o amarillos de
los pinchos y de la capa se ven grises hasta recuperar ese color (tinte.gdshader).
"""
import math
import numpy as np
from PIL import Image

W, H = 320, 180
yy, xx = np.mgrid[0:H, 0:W]


def azar(a, b=0):
    v = np.sin(np.asarray(a) * 127.1 + np.asarray(b) * 311.7) * 43758.5453
    return v - np.floor(v)


# ------------------------------------------------------------------ fondo
VENTANAS = [(54, 25, 22, 132), (160, 38, 12, 138), (266, 25, 22, 132)]
VIDRIOS = np.array([(.20, .42, 1.), (.92, .14, .30), (1., .74, .20), (.12, .66, .70), (.62, .22, .74)])
# A qué fragmento pertenece cada vidrio: 1 azul, 2 rojo, 3 amarillo.
FAMILIA = np.array([1, 2, 3, 1, 2])


def fondo():
    fila = yy // 12
    col_l = (xx + (fila % 2) * 12) // 24
    c = np.zeros((H, W, 3))
    c[:] = np.array([.115, .10, .175]) * (.8 + .35 * azar(col_l, fila))[..., None]
    c[(yy % 12 == 0) | ((xx + (fila % 2) * 12) % 24 == 0)] = (.07, .06, .11)
    mapa = np.zeros((H, W, 3), np.uint8)
    for n, (cx, w, top, bot) in enumerate(VENTANAS):
        u = np.abs(xx + .5 - cx)

        def arco(w, top):
            ys = top + w * 1.25
            return ((yy >= ys) & (u < w) & (yy < bot)) | ((yy < ys) & (np.hypot(u + w * .55, yy - ys) < w * 1.55))
        m = arco(w, top)
        marco = ((arco(w + 4, top - 5) & (yy < bot)) | ((u < w + 6) & (yy >= bot) & (yy < bot + 5))) & ~m
        ro, rr = top + w * 1.15, w * .66
        d = np.hypot(xx + .5 - cx, yy + .5 - ro)
        ang = np.floor((np.arctan2(yy + .5 - ro, xx + .5 - cx) / (2 * math.pi) + .5) * 12).astype(int)
        dentro = arco(w - 5, top + 6) & (yy < bot - 5)
        ids = 1000 + ((xx - cx + yy) // 11) * 60 + ((xx - cx - yy) // 11 + 40)
        ids = np.where(~dentro, 9000 + yy // 14 + (xx > cx) * 40, ids)
        ids = np.where(d < rr, 40 + ang, ids)
        ids = np.where(d < rr * .72, 10 + ang, ids)
        ids = np.where(d < rr * .28, 1, ids)
        v = np.floor(azar(ids % 97, ids // 97 + n) * 5).astype(int)
        v = np.where(ids >= 9000, np.where((yy // 14) % 2 == 0, 0, 4), v)
        v = np.where(ids < 60, 0, v)
        v = np.where(ids < 40, np.where(ang % 2 == 0, 1, 2), v)
        color = VIDRIOS[v].copy()
        color[ids == 1] = (1, .95, .7)
        v = np.where(ids == 1, 2, v)
        luz = (.62 + .38 * azar(ids, 7)) * (1.05 - .42 * np.clip((yy - top) / (bot - top), 0, 1))
        c[m] = (color * luz[..., None])[m]
        for i in np.unique(ids[m]):
            z = m & (ids == i)
            mapa[z] = (FAMILIA[np.bincount(v[z]).argmax()] * 80, int(xx[z].mean() / W * 255), int(yy[z].mean() / H * 255))
        pl = np.zeros((H, W), bool)
        pl[:, 1:] |= ids[:, 1:] != ids[:, :-1]
        pl[1:] |= ids[1:] != ids[:-1]
        pl &= m
        c[pl] = (.035, .03, .055)
        mapa[pl] = 0
        c[marco] = (.28, .25, .39)
        todo = marco | m
        c[marco & ~np.roll(todo, 1, 0)] = (.45, .40, .57)
        c[marco & ~np.roll(todo, 1, 1)] = (.38, .34, .50)
        c[marco & ~np.roll(todo, -1, 1)] = (.18, .16, .27)
        c[marco & np.roll(m, -1, 0)] = (.15, .13, .22)
    Image.fromarray((np.clip(c, 0, 1) * 255).astype('uint8')).save('assets/Catedral/catedral.png')
    Image.fromarray(mapa).save('assets/Catedral/catedral_mapa.png')


# ------------------------------------------------------------------ tiles
def tiles():
    ruta = 'assets/Tilemap/vitral_tilemap.png'
    im = Image.open(ruta).convert('RGBA')

    def rgb(c, k=1.):
        return tuple(int(min(255, v * k * 255)) for v in c) + (255,)
    PIEDRA, JUNTA = (.30, .265, .40), (.14, .12, .21)

    def piedra(x, y, k):
        fila = y // 8
        if y % 8 == 7 or (x + (fila % 2) * 8) % 16 == 15:
            return rgb(JUNTA, k)
        t = 1.06 if fila == 0 else .92
        if y % 8 == 0:
            t *= 1.12
        return rgb(PIEDRA, k * t)

    def tile(tx, ty, lados='', k=1.):
        for y in range(16):
            for x in range(16):
                p = piedra(x, y, k)
                if 'b' in lados and y == 15: p = rgb((.10, .08, .16))
                if 'i' in lados and x == 0 or 'd' in lados and x == 15: p = rgb((.46, .41, .58))
                if 'a' in lados and y == 1: p = rgb((.52, .47, .64))
                if 'a' in lados and y == 0: p = rgb((.84, .78, .94))
                im.putpixel((tx * 16 + x, ty * 16 + y), p)
    tile(10, 16, 'abi'); tile(11, 16, 'ab'); tile(12, 16, 'abd')
    for tx, l in [(14, 'i'), (15, ''), (16, 'd')]:
        tile(tx, 17, 'a' + l); tile(tx, 18, l); tile(tx, 19, l)
    tile(13, 17, 'aid'); tile(13, 18, 'id'); tile(13, 19, 'id')
    # Repisa: se atraviesa desde abajo.
    for y in range(16):
        for x in range(16):
            c = (0, 0, 0, 0)
            if y == 0: c = rgb((.84, .78, .94))
            elif y < 4: c = rgb((.46, .41, .58) if y < 3 else (.22, .19, .32))
            elif y < 7 and x in (3, 4, 11, 12): c = rgb((.30, .265, .40))
            im.putpixel((13 * 16 + x, 16 * 16 + y), c)
    # Marco de la sala, más oscuro para que no compita con el suelo.
    for tx, ty in [(17, 17), (19, 17), (17, 19), (19, 19), (18, 17), (18, 19), (17, 18), (19, 18)]:
        tile(tx, ty, k=.55)
    for i in range(16):
        im.putpixel((18 * 16 + i, 17 * 16 + 15), rgb((.10, .08, .16)))
        im.putpixel((17 * 16 + 15, 18 * 16 + i), rgb((.38, .34, .50)))
        im.putpixel((19 * 16, 18 * 16 + i), rgb((.38, .34, .50)))
    # Cristales rotos.
    O = (10, 8, 18, 255)
    g = {}
    PINCHOS = [(3, 5, 3.2, (255, 200, 70), (222, 146, 40)), (13, 4, 3., (70, 140, 255), (40, 84, 200)), (8, 0, 3.6, (232, 60, 84), (168, 30, 64))]
    for cx, top, an, claro, osc in PINCHOS:
        for y in range(top, 16):
            a = (y - top + 1) / (16 - top) * an
            x0, x1 = round(cx - a * .8), round(cx + a * .8)
            for x in range(x0, x1 + 1):
                if 0 <= x < 16: g[x, y] = (255, 250, 245, 255) if x == x0 and y < 13 else (claro if x <= cx else osc) + (255,)
            for x in (x0 - 1, x1 + 1):
                if 0 <= x < 16: g[x, y] = O
        if top: g[cx, top - 1] = O
    for y in range(16):
        for x in range(16):
            im.putpixel((x, 192 + y), g.get((x, y), (0, 0, 0, 0)))
    im.save(ruta)


# ------------------------------------------------------------------ personaje
K = (14, 10, 24)
P = dict(H=(98, 84, 158), h=(150, 134, 214), F=(255, 246, 224), E=(24, 16, 40), G=(255, 214, 110), L=(70, 58, 112))
PANOS = [((232, 60, 84), (168, 30, 64)), ((70, 140, 255), (40, 84, 200)), ((255, 200, 70), (222, 146, 40))]
CABEZA = ['.hhHHH..', 'hhHHHHH.', 'hHHFFFFH', 'HHFFEFEF', 'HHFFEFEF', 'HHHFFFFH', '.HHHHHH.']
GUINO = ['.hhHHH..', 'hhHHHHH.', 'hHHFFFFH', 'HHFFFFFF', 'HHFFEFEF', 'HHHFFFFH', '.HHHHHH.']


class Cuadro:
    def __init__(self):
        self.p = {}

    def punto(self, x, y, c):
        x, y = int(round(x)), int(round(y))
        if 1 <= x < 31 and 1 <= y < 31: self.p[x, y] = c

    def capa(self, a, b, c, d):
        """Cuadrilátero: a, b hombros (atrás, delante); c, d bajo (atrás, delante)."""
        N = 48
        for j in range(N + 1):
            for i in range(N + 1):
                u, v = i / N, j / N
                x = (a[0] * (1 - u) + b[0] * u) * (1 - v) + (c[0] * (1 - u) + d[0] * u) * v
                y = (a[1] * (1 - u) + b[1] * u) * (1 - v) + (c[1] * (1 - u) + d[1] * u) * v
                n = min(2, int(u * 3))
                self.punto(x, y, PANOS[n][1 if v > .52 + .12 * (n - 1) else 0])
        for n in (1, 2):   # plomo entre paños
            for j in range(N + 1):
                u, v = n / 3, j / N
                if v < .12: continue
                x = (a[0] * (1 - u) + b[0] * u) * (1 - v) + (c[0] * (1 - u) + d[0] * u) * v
                y = (a[1] * (1 - u) + b[1] * u) * (1 - v) + (c[1] * (1 - u) + d[1] * u) * v
                self.punto(x, y, K)

    def cabeza(self, x, y, punta=(0, 0), guino=False):
        for j, l in enumerate(GUINO if guino else CABEZA):
            for i, ch in enumerate(l):
                if ch != '.': self.punto(x + i, y + j, P[ch])
        for t in (0, .25, .5, .75, 1.):   # punta de la capucha
            self.punto(x + 1 + punta[0] * t, y + punta[1] * t, P['h'])
            if t < .7: self.punto(x + 2 + punta[0] * t, y + punta[1] * t, P['h'])

    def pierna(self, x, y0, y1, dx=0):
        for y in range(int(y0), int(y1) + 1):
            t = (y - y0) / max(1, y1 - y0)
            for i in (0, 1): self.punto(x + dx * t + i, y, P['L'])

    def imagen(self, contorno=True):
        im = Image.new('RGBA', (32, 32))
        if contorno:
            for (x, y) in self.p:
                for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)): im.putpixel((x + a, y + b), K + (255,))
        for (x, y), c in self.p.items(): im.putpixel((x, y), c + (255,))
        return im


PIE = 26   # última fila de la bota; el contorno cae en 27, justo sobre el suelo


def quieto(i):
    q = Cuadro(); s = math.sin(i / 8 * 2 * math.pi); dy = 1 if 3 <= i <= 5 else 0
    q.pierna(13, 23, PIE); q.pierna(17, 23, PIE)
    q.capa((13, 18 + dy), (18, 18 + dy), (10 - .8 * s, 24), (20 + .4 * s, 24))
    q.cabeza(12, 11 + dy, (-3, 1 + dy), guino=(i == 5)); q.punto(16, 18 + dy, P['G'])
    return q


def correr(i):
    q = Cuadro(); f = i / 10 * 4 * math.pi; s = math.sin(f); dy = round(abs(math.cos(f)) * 1.3) - 1
    for o in (0, math.pi):
        a = math.sin(f + o); q.pierna(15, 22 + dy, PIE - max(0, round(2.4 * math.cos(f + o))), dx=4 * a)
    q.capa((13, 18 + dy), (19, 18 + dy), (5 + s, 22 + 1.5 * math.cos(f) + dy), (17, 24 + dy))
    q.cabeza(14, 11 + dy, (-4, 1 + s)); q.punto(18, 18 + dy, P['G'])
    return q


def saltar(i):
    q = Cuadro(); s = math.sin(i / 4 * 2 * math.pi)
    q.pierna(14, 23, 27, dx=-1); q.pierna(17, 22, 25)
    q.capa((13, 17), (18, 17), (11 - .6 * s, 26), (18 + .6 * s, 25))
    q.cabeza(12, 10, (-2, 4 + .6 * s)); q.punto(16, 17, P['G'])
    return q


def caer(i):
    q = Cuadro(); s = math.sin(i / 4 * 2 * math.pi)
    q.pierna(14, 21, 26); q.pierna(17, 21, 25, dx=1)
    q.capa((13, 17), (18, 17), (7 - .5 * s, 20 + s), (24 + .5 * s, 20 - s))
    for n, x in enumerate((13, 14, 15, 16, 17, 18)):
        for y in range(20, 23): q.punto(x, y, P['L'])
    q.cabeza(12, 10, (-1, -2 - .6 * s)); q.punto(16, 17, P['G'])
    return q


def pared(i):   # la pared queda a la izquierda, en x = 13
    q = Cuadro(); s = math.sin(i / 4 * 2 * math.pi)
    q.pierna(15, 22, 26, dx=-1); q.pierna(18, 22, 25)
    q.capa((15, 18), (20, 18), (14, 22 + .5 * s), (23 + .6 * s, 23 - s))
    for x in (14, 15): q.punto(x, 16, P['F'])
    q.cabeza(15, 11, (0, -2 - .5 * s)); q.punto(19, 18, P['G'])
    return q


def dash(i):
    q = Cuadro(); s = math.sin(i / 4 * 2 * math.pi)
    q.pierna(11, 23, 25, dx=-4)
    q.capa((15, 17), (18, 22), (2 + s, 19 + s), (6 - s, 24))
    q.cabeza(16, 14, (-6, 1 + .6 * s)); q.punto(18, 21, P['G'])
    return q


def morir(i):
    if i == 0: return quieto(0).imagen()
    base = quieto(0).p
    if i == 1:
        q = Cuadro(); q.p = {k: (255, 250, 240) for k in base}; return q.imagen()
    im = Image.new('RGBA', (32, 32))   # se rompe en cristales que salen volando
    t = (i - 1) / 7
    for (x, y), c in base.items():
        gx, gy = x // 3, y // 3
        if azar(gx * 3 + 1, gy) < t * t * 1.1: continue
        dx, dy = (gx * 3 + 1 - 15.5), (gy * 3 + 1 - 19)
        k = 1 + 1.5 * t * (.6 + .8 * azar(gx, gy))
        nx = 15.5 + dx * k + (x - gx * 3 - 1); ny = 19 + dy * k + (y - gy * 3 - 1) + 5 * t * t - 2 * t
        if (x - gx * 3) + (y - gy * 3) > 4 - 3 * t: continue
        if 0 <= nx < 31.5 and 0 <= ny < 31.5: im.putpixel((int(nx), int(ny)), c + (255,))
    return im


ANIM = dict(idle=(quieto, 8), run=(correr, 10), jump=(saltar, 4), fall=(caer, 4), wallslide=(pared, 4), dash=(dash, 4), death=(morir, 9))


def personaje():
    for n, (f, k) in ANIM.items():
        hoja = Image.new('RGBA', (32 * k, 32))
        for i in range(k):
            q = f(i); hoja.paste(q if isinstance(q, Image.Image) else q.imagen(), (32 * i, 0))
        hoja.save(f'assets/Encapuchado/{n}.png')


if __name__ == '__main__':
    fondo(); tiles(); personaje()
