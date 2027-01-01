"""El cartucho ejecutado. Hace falta la BIOS de un MSX japones (variable MSX_BIOS)."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import partida as J  # noqa: E402
from maquina import Maquina  # noqa: E402


class Juego(unittest.TestCase):
    def test_las_escenas_secretas(self):
        """Cuatro escenas seguidas ganadas con la misma cifra final: 1, 8, 6 y 0."""
        for grupo, cifra, sale in ((0, 1, 0x84), (4, 8, 0x88), (8, 6, 0x8C), (12, 0, 0x90)):
            for c, espera in ((cifra, sale), ((cifra + 1) % 10, grupo + 4)):
                p = J.Partida(grupo + 3, 2)
                m = p.m.mem
                m[0xC118 + grupo:0xC11B + grupo] = bytes((c, c, c))
                p.cuadros(20)
                m[0xC5AB], m[0xC5AC], m[0xC5B3], m[0xC58B] = 0, m[0xC5AC] | 4, 10, 120 + c
                for _ in range(900):
                    p.cuadros(1)
                    if m[0xC10F] != grupo + 3:
                        break
                p.cuadros(2)
                self.assertEqual(m[0xC10F], espera)

    def toca(self, que):
        p = J.Partida(6, 2)
        m = p.m.mem
        p.cuadros(20)
        a = next(a for a in range(0xE958, 0xEBD8) if m[a] == m[que]) - 0xE8D8
        m[0xC585], m[0xC586], m[0xC587] = a % 32 * 8 + 4, a // 32 * 8 - 32, 0x40
        p.cuadros(60)
        return m[0xC58B]

    def test_el_rombo_y_la_cruz(self):
        self.assertEqual((self.toca(0xEC46), self.toca(0xEC47)), (250, 150))

    def test_en_la_pausa_se_cambia_quien_juega(self):
        p = J.Partida(0, 1)
        m = p.m.mem
        p.cuadros(20)
        ve = []
        for t in "012":
            for teclas in (("stop",), (), ("select", t), (), ("stop",), ()):
                p.m.pulsa(*teclas)
                p.cuadros(10)
            ve.append((m[0xC58C] >> 7, m[0xC5AC] >> 7))
        self.assertEqual(ve, [(1, 1), (0, 1), (0, 0)])

    def test_los_trucos_de_los_ajustes(self):
        m = Maquina()
        m.hasta(0x6FAF, tope=3000)
        m.pulsa("esc")
        m.hasta(0x71ED, tope=900)
        m.pulsa()
        m.cuadros(20)
        bolas = []
        for _ in range(4):
            m.pulsa("select", "b")
            m.cuadros(16)
            m.pulsa()
            m.cuadros(16)
            bolas.append((m.mem[0xC59E] != 0, m.mem[0xC5BE] != 0))
        self.assertEqual(bolas, [(True, False), (False, True), (True, True), (False, False)])
        m.pulsa("shift", "t", "a", "p", "e")
        m.cuadros(20)
        self.assertEqual(m.mem[0xEC5B], 0xFF)
        m.pulsa("f1")
        m.cuadros(20)
        self.assertEqual(m.mem[0xEC5B], 0)
        m.pulsa("bs", "select", "insert")
        m.cuadros(60)
        self.assertGreater(m.mem[0xC10E], 0)


if __name__ == "__main__":
    unittest.main()
