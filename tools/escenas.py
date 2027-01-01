#!/usr/bin/env python3
"""Todas las imagenes y los sonidos, de una pasada. Las escenas se montan escribiendo en memoria la escena, el sitio de cada uno o su energia.
Uso: escenas.py <imagenes> <sonidos> [cuales]"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import numpy as np  # noqa: E402
import partida as J  # noqa: E402
import psg_sintesis as ps  # noqa: E402
import vdp  # noqa: E402
from maquina import ROM, Maquina, imagen  # noqa: E402
from PIL import Image  # noqa: E402

CAR = sys.argv[1] if len(sys.argv) > 1 else "work/web/img"
SON = sys.argv[2] if len(sys.argv) > 2 else "work/web/audio"
CPU = 3579545.0


def gif(t, nombre, corte=None, escala=1, pausa=0):
    ims, cu = [], []
    for c, ix in t:
        im = imagen(ix)
        im = im.crop(corte) if corte else im
        im = im.resize((im.width * escala, im.height * escala), Image.NEAREST) if escala > 1 else im
        if ims and ims[-1].tobytes() == im.tobytes():
            continue
        ims.append(im)
        cu.append(c)
    cu.append(t[-1][0] + 2)
    ms = [10 * max(2, round(b * 100 / 60) - round(a * 100 / 60)) for a, b in zip(cu, cu[1:])]
    ms[-1] += pausa
    p = os.path.join(CAR, nombre + ".gif")
    ims[0].save(p, save_all=True, append_images=ims[1:], duration=ms, loop=0, optimize=False, disposal=1)
    print("%-16s %4d imagenes %5.1f s %5d KB" % (nombre, len(ims), sum(ms) / 1000, os.path.getsize(p) // 1024), flush=True)


def png(m, nombre, corte=None, escala=2):
    im = imagen(m.indices())
    im = im.crop(corte) if corte else im
    im.convert("RGB").resize((im.width * escala, im.height * escala), Image.NEAREST).save(os.path.join(CAR, nombre + ".png"))


def onda(ev, ini, fin):
    """Los registros del PSG, escritos cada uno en su momento, a sonido."""
    reg, cuadros, k = [0] * 16, [], 0
    reg[7] = 0xBF
    paso = CPU / 240
    for q in range(int((fin - ini) / paso) + 1):
        c = {}
        while k < len(ev) and ev[k][0] < ini + (q + 1) * paso:
            if ev[k][1] < 16:
                c[ev[k][1]] = ev[k][2]
            k += 1
        cuadros.append(sorted(c.items()))
    return ps.sintetiza(cuadros, 240, {7: 0xB8})


def graba(m, nombre, corre):
    m.sonidos()
    a, antes = m.reloj, [(m.reloj, r, m.psg[r]) for r in range(14) if r != 13]      # como estaban los registros
    corre()
    o = onda(antes + m.sonidos(), a, m.reloj)
    ps.a_mp3(o, os.path.join(SON, nombre + ".mp3"))
    print("%-16s %5.1f s  maximo %.2f" % (nombre, len(o) / ps.MUESTREO, float(np.abs(o).max())), flush=True)


class Cinta:
    """Lo que se va viendo, de dos en dos cuadros, para un GIF."""
    def __init__(self, m=None, cada=3):
        self.m, self.t, self.cada = m, [], cada

    def __call__(self):
        if self.m and (not self.t or self.m.cuadro - self.t[-1][0] >= self.cada):
            self.t.append((self.m.cuadro, self.m.indices()))


CAMPO = (0, 32, 256, 192)


def menu():
    m = Maquina()
    assert m.hasta(0x6FAF, tope=3000) == 0x6FAF
    m.cuadros(40)
    return m


def ajustes():
    """SET PARAMETERS: con ESC en la portada."""
    m = menu()
    m.pulsa("esc")
    assert m.hasta(0x71ED, tope=900) == 0x71ED
    m.pulsa()
    m.cuadros(40)
    return m


def portada():
    m = menu()
    png(m, "portada")
    v = Cinta(m, 6)
    for _ in range(300):
        m.cuadros(1)
        v()
    gif(v.t, "titulo")


def escenas_():
    for nombre, lista in (("escenas", range(16)), ("secretas", (0x84, 0x88, 0x8C, 0x80))):
        c = 4 if len(lista) > 4 else 2
        W = Image.new("RGB", (c * 260 - 4, (len(lista) // c) * 196 - 4), (255, 255, 255))
        for k, n in enumerate(lista):
            W.paste(imagen(J.Partida(n).m.indices()).convert("RGB"), (k % c * 260, k // c * 196))
        W.save(os.path.join(CAR, nombre + ".png"))


def combate():
    """El ordenador contra el ordenador, como en la demostracion."""
    p = J.Partida(1, 2)
    m = p.m
    m.mem[0xC100] = 0
    m.mem[0xC58C] |= 0x80
    m.mem[0xC5AC] |= 0x80
    m.mem[0xC112] = 3
    p.ve = v = Cinta(m, 4)
    p.cuadros(900)
    print("combate: energia", m.mem[0xC58B], m.mem[0xC5AB])
    gif(v.t, "combate")


def pon(p, n, x, y, mira):
    a = 0xC585 + 32 * n
    p.m.mem[a], p.m.mem[a + 1], p.m.mem[a + 2] = x, y, mira


def dos(escena=0):
    """Una escena con dos personas, y nadie a los mandos."""
    p = J.Partida(escena, 2)
    p.cuadros(20)
    return p


def golpes():
    p = dos(5)
    m = p.m
    p.ve = v = Cinta(m, 3)
    p.cuadros(20)
    for t, n in ((("espacio",), 6), ((), 30), (("arriba",), 10), ((), 50), (("derecha",), 50), (("espacio",), 6), ((), 30), (("arriba", "izquierda"), 10), ((), 60)):
        m.pulsa(*t)
        p.cuadros(n)
    gif(v.t, "mandos", CAMPO)
    p = dos(0)
    m = p.m
    pon(p, 0, 0xB4, 0x78, 0x40)
    pon(p, 1, 0xE0, 0x78, 0x40)
    for k in (0, 1):
        m.mem[0xC588 + 32 * k] = 0x80
    p.cuadros(40)
    p.ve = v = Cinta(m, 3)
    m.pulsa("derecha")
    antes = m.mem[0xC5AB]
    for _ in range(300):
        p.cuadros(1)
        if m.mem[0xC5AB] < antes:
            break
    m.pulsa()
    p.cuadros(60)
    print("patada: energia", antes, "->", m.mem[0xC5AB])
    gif(v.t, "patada", CAMPO)


def premios():
    """Lo amarillo da 50; la cruz quita 50. El azul, puesto encima de cada uno."""
    for nombre, que in (("rombo", 0xEC46), ("cruz", 0xEC47)):
        p = dos(6)
        m = p.m
        q = m.mem[que]
        mapa = [a for a in range(0xE958, 0xEBD8) if m.mem[a] == q]
        a = mapa[0] - 0xE8D8
        p.ve = v = Cinta(m, 3)
        p.cuadros(30)
        antes = m.mem[0xC58B]
        pon(p, 0, a % 32 * 8 + 4, a // 32 * 8 - 32, 0x40)
        p.cuadros(80)
        print(nombre, "energia", antes, "->", m.mem[0xC58B], [hex(z) for z in mapa])
        gif(v.t, nombre, CAMPO)


def se_rompe():
    """El azul, tirando sin parar contra la pared que tiene delante."""
    p = dos(6)
    m = p.m
    pon(p, 0, 0x50, 0x10, 0x40)
    pon(p, 1, 0x78, 0x80, 0x40)
    m.mem[0xC588] = m.mem[0xC5A8] = 0x80
    p.ve = v = Cinta(m, 4)
    for q in range(700):
        m.mem[0xC58B] = m.mem[0xC5AB] = 200
        m.pulsa(*(("espacio",) if q % 20 < 10 else ()))
        p.cuadros(1)
    print("se rompe: quedan", sum(1 for a in range(0xE958, 0xEBD8) if m.mem[a] >= m.mem[0xEC4A]))
    gif(v.t, "se-rompe", CAMPO)


def acaba(p, quien, resto):
    """Al que pierde se le quita la energia."""
    m = p.m.mem
    m[0xC58B + 32 * quien] = 1
    m[0xC58B + 32 * (1 - quien)] = resto
    a = 0xC585 + 32 * quien
    m[a + 6], m[a + 7] = 0, m[a + 7] | 4
    m[a + 14] = 20


def derrota():
    p = dos(2)
    p.ve = v = Cinta(p.m, 4)
    p.cuadros(20)
    acaba(p, 1, 121)
    p.cuadros(760)
    print("derrota: marcador", p.b(0xC111), "puntos", 10 * p.w(0xC101), "gana", p.b(0xC113))
    gif(v.t, "derrota")


def final():
    for nombre, jug in (("final-uno", 1), ("final-dos", 2)):
        p = J.Partida(2, jug)
        p.cuadros(20)
        p.m.mem[0xC111] = 1
        p.ve = v = Cinta(p.m, 5)
        acaba(p, 0, 90)
        p.cuadros(900)
        print(nombre, "marcador", p.b(0xC111))
        gif(v.t, nombre)


def secreta():
    """La cuarta escena, con las tres anteriores ganadas acabando en 1: viene una que no esta en la lista."""
    p = J.Partida(3, 2)
    p.m.mem[0xC118:0xC11B] = bytes((1, 1, 1))
    p.cuadros(20)
    acaba(p, 1, 121)
    p.ve = v = Cinta(p.m, 5)
    for _ in range(1500):
        p.cuadros(1)
        if p.b(0xC10F) & 0x80:
            break
    p.cuadros(300)
    print("secreta: escena", hex(p.b(0xC10F)))
    gif(v.t, "secreta")


def trucos():
    m = ajustes()
    png(m, "ajustes")
    v = Cinta(m, 4)

    def c(n):
        for _ in range(n):
            m.cuadros(1)
            v()
    c(20)
    for _ in range(2):
        m.pulsa("select", "b")
        c(16)
        m.pulsa()
        c(40)
    gif(v.t, "bola")
    v = Cinta(m, 4)
    m.pulsa("bs", "select")
    c(20)
    for _ in range(3):
        m.pulsa("bs", "select", "insert")
        c(40)
    m.pulsa("bs", "select")
    c(30)
    print("escena elegida", m.mem[0xC10E] + 1)
    gif(v.t, "elige-escena")
    m.pulsa()
    m.cuadros(10)
    m.pulsa("shift", "t", "a", "p", "e")
    m.cuadros(20)
    m.pulsa()
    m.cuadros(10)
    print("TAPE", m.mem[0xEC5B])
    png(m, "cinta")
    p = dos(0)
    p.m.mem[0xC59E] = p.m.mem[0xC5BE] = 0xFF
    p.ve = v = Cinta(p.m, 4)
    for t, n in (((), 20), (("arriba",), 10), (("derecha",), 60), (("espacio",), 8), ((), 40), (("arriba", "izquierda"), 60), ((), 30)):
        p.m.pulsa(*t)
        p.cuadros(n)
    gif(v.t, "bolas", CAMPO)


def sprites():
    """Los sprites de los robots, tal como quedan descomprimidos en la RAM."""
    m = Maquina()
    assert m.hasta(0x6DCA, tope=3000) == 0x6DCA
    b = bytes(m.mem[0xD858:0xDDF8 + 0x260])
    while not any(b[-32:]):
        b = b[:-32]
    n = len(b) // 32
    im = Image.new("RGB", (16 * 36 - 4, -(-n // 16) * 36 - 4), (0, 0, 0))
    for s in range(n):
        for y in range(16):
            w = b[32 * s + y] << 8 | b[32 * s + 16 + y]
            for x in range(16):
                if w >> (15 - x) & 1:
                    for dx, dy in ((0, 0), (1, 0), (0, 1), (1, 1)):
                        im.putpixel((s % 16 * 36 + 2 * x + dx, s // 16 * 36 + 2 * y + dy), (255, 255, 255))
    print("sprites", n)
    im.save(os.path.join(CAR, "sprites.png"))


MUSICAS = {0x6398: ("portada", 40), 0x6037: ("combate", 40), 0x634A: ("resultado", 10)}
EFECTOS = {0x6842: "disparo", 0x6856: "choque", 0x686A: "patada", 0x687E: "explota", 0x6892: "se_rompe", 0x68A6: "marcador", 0x68B8: "energia", 0x68CA: "entra_el_marcador", 0x68DC: "entra_la_escena"}


def sonidos():
    for hl, pc, nombre, s in [(a, 0x5DB0, n, s) for a, (n, s) in MUSICAS.items()] + [(a, 0x5D69, n, 1.2) for a, n in EFECTOS.items()]:
        m = menu()
        m.mem[0xF0F0:0xF0F3] = bytes((0xFB, 0x18, 0xFE))

        def llama(pc, hl=0):
            m.z.sp = 0xF0E0
            m.pw(0xF0E0, 0xF0F0)
            m.z.h, m.z.l, m.z.pc = hl >> 8, hl & 255, pc
            m.hasta(0xF0F0, tope=5)
        llama(0x5F62)
        m.mem[0xC5C5] = 0
        graba(m, nombre, lambda: (llama(pc, hl), m.cuadros(int(60 * s))))


TODO = (portada, escenas_, combate, golpes, premios, se_rompe, derrota, final, secreta, trucos, sprites, sonidos)


if __name__ == "__main__":
    os.makedirs(CAR, exist_ok=True)
    os.makedirs(SON, exist_ok=True)
    for f in TODO:
        if len(sys.argv) < 4 or f.__name__ in sys.argv[3:]:
            f()
