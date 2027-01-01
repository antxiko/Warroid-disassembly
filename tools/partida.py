#!/usr/bin/env python3
"""Un combate en la escena que se diga: se entra por la portada y, antes de montarla (40BAh), se escribe su numero en C10Fh."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from maquina import ROM, Maquina  # noqa: E402,F401


class Partida:
    def __init__(self, escena=0, jugadores=1, letrero=None, monta=True):
        """escena, de 0 a 63; con el bit 7, una de las de premio."""
        m = self.m = Maquina()
        self.ve = None
        assert m.hasta(0x6FAF, tope=3000) == 0x6FAF
        m.mem[0xC100] = jugadores
        m.pulsa("espacio")
        assert m.hasta(0x408B, tope=900) == 0x408B
        m.pulsa()
        assert m.hasta(0x40BA, tope=900) == 0x40BA
        m.mem[0xC10F], m.mem[0xC110] = escena, letrero or (escena & 63) + 1
        if monta:
            assert m.hasta(0x41AA, tope=4000) == 0x41AA
            m.cuadros(3)

    def b(self, a):
        return self.m.mem[a]

    def w(self, a):
        return self.m.mem[a] | self.m.mem[a + 1] << 8

    def pw(self, a, v):
        self.m.mem[a], self.m.mem[a + 1] = v & 255, v >> 8

    def cuadros(self, n=1):
        for _ in range(n):
            self.m.cuadros(1)
            if self.ve:
                self.ve()
