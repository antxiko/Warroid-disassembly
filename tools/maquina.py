#!/usr/bin/env python3
"""El cartucho ejecutado: un MSX1 (tools/maquina.c, compilado y manejado con ctypes) con la BIOS y el BASIC de un ordenador japones de
verdad, 32 KB que no se distribuyen (variable MSX_BIOS, o la de la carpeta de abajo).
"""
import ctypes as ct
import hashlib
import os
import subprocess
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)
with open(os.path.join(RAIZ, "warroid.rom"), "rb") as _f:
    ROM = _f.read()

FUENTE = os.path.join(AQUI, "maquina.c")
with open(FUENTE, "rb") as _f:                                         # una por version: puede haber otra en marcha
    DLL = os.path.join(RAIZ, "work", "maquina_%s.dll" % hashlib.md5(_f.read()).hexdigest()[:8])
GCC = r"C:\msys64\mingw64\bin\gcc.exe"
JAPONESA = "FERPECT/FERPECT MSX1/MSX MSX - Firmware/National Matsushita CF-3300 MSX BIOS + BASIC v1.0 (1984)(Matsushita Electric Industrial)(JP)[MSX1.rom].rom"
CICLOS_CUADRO = 228 * 262
TECLAS = {"0": (0, 0), "2": (0, 2), "3": (0, 3), "a": (2, 6), "shift": (6, 0), "ctrl": (6, 1), "espacio": (8, 0), "izquierda": (8, 4), "arriba": (8, 5), "abajo": (8, 6), "derecha": (8, 7)}
TECLAS.update({c: (2 + (i + 6) // 8, (i + 6) % 8) for i, c in enumerate("abcdefghijklmnopqrstuvwxyz")})

TECLAS.update({str(n): (n // 8, n % 8) for n in range(10)})
TECLAS.update({"select": (7, 6), "asterisco": (9, 0)})
TECLAS.update({"intro": (7, 7), "stop": (7, 4), ".": (2, 3)})
TECLAS["f1"], TECLAS["f2"] = (6, 5), (6, 6)
TECLAS["esc"] = (7, 2)
TECLAS["f3"], TECLAS["f4"], TECLAS["f5"], TECLAS["bs"], TECLAS["insert"], TECLAS["home"] = (6, 7), (7, 0), (7, 1), (7, 5), (8, 2), (8, 1)
TECLAS["graph"] = (6, 2)      # el segundo boton, en el teclado


def bios():
    # bajo make, "~" puede ser otra carpeta: se busca tambien tres por encima del proyecto
    for r in (os.environ.get("MSX_BIOS"), os.path.join(os.path.expanduser("~/Documents"), JAPONESA), os.path.join(RAIZ, "..", "..", "..", JAPONESA)):
        if r and os.path.exists(r):
            with open(r, "rb") as f:
                return f.read()[:0x8000]
    return None


class Z(ct.Structure):
    _fields_ = [(n, ct.c_uint16) for n in ("pc", "sp", "ix", "iy")] + [(n, ct.c_uint8) for n in "a f b c d e h l a2 f2 b2 c2 d2 e2 h2 l2 iff im halt r".split()]
    hl = property(lambda s: s.h << 8 | s.l)
    de = property(lambda s: s.d << 8 | s.e)
    bc = property(lambda s: s.b << 8 | s.c)


class Maquina:
    def __init__(self, rom=None):
        if not os.path.exists(DLL):
            subprocess.check_call([GCC, "-O3", "-march=native", "-shared", "-o", DLL, FUENTE], env=dict(os.environ, PATH=os.path.dirname(GCC) + os.pathsep + os.environ["PATH"]))
        d = self.d = ct.CDLL(DLL)                                      # una maquina por proceso
        v = self._v = lambda n, t: t.in_dll(d, n)                      # noqa: E731
        self.mem, self.vram, self.vr = v("ram", ct.c_uint8 * 65536), v("vram", ct.c_uint8 * 16384), v("vr", ct.c_uint8 * 8)
        self.teclas, self.z, self.psg = v("teclas", ct.c_uint8 * 16), v("z", Z), v("psg", ct.c_uint8 * 16)
        self.visto, self.leido = v("visto", ct.c_uint8 * 65536), v("leido_de", ct.c_uint8 * 65536)
        self._son, self._sont, self._ns = v("sonido", ct.c_uint32 * (1 << 20)), v("sonido_t", ct.c_uint32 * (1 << 20)), v("n_sonido", ct.c_int)
        self._cuadro, self._reloj = v("cuadro", ct.c_int64), v("reloj", ct.c_int64)
        self._para, self._parado = v("para", ct.c_uint8 * 65536), v("parado", ct.c_int)
        self._veces = v("veces", ct.c_int)
        self.palanca = v("palanca", ct.c_uint8)
        b = bios()
        assert b, "hace falta la ROM de una BIOS japonesa de MSX1 (variable MSX_BIOS)"
        ct.memmove(v("bios", ct.c_uint8 * 0x8000), b, 0x8000)
        self.cartucho = v("cartucho", ct.c_uint8 * 0x8000)
        ct.memmove(self.cartucho, (rom or ROM)[:0x8000], 0x8000)
        d.prepara()
        self.palanca.value = 0x3F

    cuadro = property(lambda s: s._cuadro.value)
    reloj = property(lambda s: s._reloj.value)

    def w(self, a):
        return self.mem[a] | self.mem[a + 1] << 8

    def pw(self, a, v):
        self.mem[a], self.mem[a + 1] = v & 255, v >> 8 & 255

    def cuadros(self, n):
        self.d.corre(n)

    def hasta(self, *dirs, tope=20000):
        """Corre hasta que toque ejecutar una de esas direcciones (si ya esta en ella, hasta la proxima vez) y devuelve cual, o None."""
        for n in dirs:
            self._para[n] = 1
        self.d.corre(tope)
        for n in dirs:
            self._para[n] = 0
        return self._parado.value if self._parado.value >= 0 else None

    # ------------------------------------------------------------ el teclado y el mando
    def pulsa(self, *que):
        """Esas teclas apretadas, y ninguna mas."""
        for i in range(16):
            self.teclas[i] = 0xFF
        for q in que:
            f, b = TECLAS[q]
            self.teclas[f] &= ~(1 << b) & 0xFF

    def mando(self, *que):
        """El mando del puerto 1."""
        self.palanca.value = 0x3F & ~sum(1 << ("arriba", "abajo", "izquierda", "derecha", "boton1", "boton2").index(q) for q in que)

    # ------------------------------------------------------------ arrancar
    def enciende(self, tope=1500):
        """Hasta que el BASIC empieza con el programa del cartucho."""
        for _ in range(tope):
            if 1 <= self.linea() < 65000:
                self._ns.value = 0
                return
            self.cuadros(1)
        raise AssertionError("no arranca")

    # ------------------------------------------------------------ el BASIC por dentro
    def linea(self):
        """La linea que se esta ejecutando (CURLIN)."""
        return self.w(0xF41C)

    def espera(self, *lineas, tope=20000):
        for _ in range(tope):
            if self.linea() in lineas:
                return
            self.cuadros(1)
        raise AssertionError("no llega a %s: esta en %d" % (lineas[:3], self.linea()))

    def donde(self, nombre):
        """El tipo y la direccion de una variable: 2, entera (I%); 8, de coma flotante."""
        t = 2 if nombre[-1] == "%" else 8
        n = nombre.rstrip("%").encode().ljust(2, b"\0")
        a, z = self.w(0xF6C2), self.w(0xF6C4)                             # VARTAB y ARYTAB
        while a < z:
            if self.mem[a] == t and bytes(self.mem[a + 1:a + 3]) == n:
                return t, a + 3
            a += 3 + self.mem[a]
        raise KeyError(nombre)

    def valor(self, nombre):
        t, a = self.donde(nombre)
        if t == 2:
            return self.s16(a)
        b = bytes(self.mem[a + i] for i in range(8))
        return 0 if not b[0] else round(int(b[1:].hex()) * 10.0 ** ((b[0] & 127) - 78), 9) * (-1 if b[0] & 128 else 1)

    def toca(self, que, dura=6, luego=6):
        self.pulsa(que)
        self.cuadros(dura)
        self.pulsa()
        self.cuadros(luego)

    def s16(self, a):
        v = self.w(a)
        return v - 65536 if v > 32767 else v

    def guarda(self):
        """Todo lo que cambia, para volver a este punto."""
        b = (ct.c_uint8 * self.d.estado(None, 1))()
        self.d.estado(b, 1)
        return b

    def guarda_corto(self):
        b = (ct.c_uint8 * self.d.estado_corto(None, 1))()
        self.d.estado_corto(b, 1)
        return b

    def recupera_corto(self, e):
        self.d.estado_corto(e, 0)

    def recupera(self, e):
        self.d.estado(e, 0)

    # ------------------------------------------------------------ lo que se ve y lo que se oye
    def indices(self, sprites=True):
        b = (ct.c_uint8 * (256 * 192))()
        self.d.pantalla(b, int(sprites))
        return bytes(b)

    def sonidos(self):
        """[(ciclo, registro, valor)] escritos en el PSG desde la ultima vez."""
        n = self._ns.value
        o = [(self._sont[i], self._son[i] >> 8, self._son[i] & 255) for i in range(n)]
        self._ns.value = 0
        return o


def imagen(indices, ancho=256):
    import vdp
    from PIL import Image
    im = Image.frombytes("P", (ancho, len(indices) // ancho), bytes(indices))
    im.putpalette([v for c in vdp.PALETA for v in c] + [0] * (768 - 48))
    return im
