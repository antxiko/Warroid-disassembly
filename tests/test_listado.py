"""Lo que el reensamblado no puede cazar. Sin numpy ni PIL ni BIOS: solo la ROM y el listado."""
import collections
import hashlib
import json
import os
import re
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def lee(*r):
    with open(os.path.join(RAIZ, *r), encoding="utf-8") as f:
        return f.read()


with open(os.path.join(RAIZ, "warroid.rom"), "rb") as _f:
    ROM = _f.read()
ASM, NOTAS = lee("src", "warroid.asm"), lee("src", "warroid.notes")
INS = [(int(m.group(2), 16), ";" in m.group(3)) for m in re.finditer(r"^\t(?!def[bwms])([^;\n]+?)\s*;([0-9a-f]{4})(.*)$", ASM, re.M)]
DATOS = [(int(a, 16), int(b, 16)) for a, b in re.findall(r"^D 0x([0-9A-F]{4}) 0x([0-9A-F]{4})", NOTAS, re.M)]


class Listado(unittest.TestCase):
    def test_la_rom(self):
        self.assertEqual(hashlib.sha1(ROM).hexdigest(), "de6db54cef2cc4cbcc09c57c8ed0a1ff01347b6e")

    def test_cuarenta_por_ciento_comentado(self):
        self.assertGreaterEqual(100 * sum(c for _, c in INS), 40 * len(INS))

    def test_las_llamadas_tienen_nombre(self):
        self.assertLessEqual(set(re.findall(r"call (?:n?[zc],|p[oe]?,|m,)?(L_[0-9A-F]{4})", ASM)), set())

    def test_notas_en_su_sitio(self):
        donde, hay = [int(x, 16) for x in re.findall(r"^C 0x([0-9A-F]{4})", NOTAS, re.M)], {a for a, _ in INS}
        self.assertEqual([hex(d) for d in donde if d not in hay], [])
        self.assertEqual([hex(d) for d, n in collections.Counter(donde).items() if n > 1], [])

    def test_ni_un_byte_sin_explicar(self):
        dueno = bytearray(0x8000)
        for k, a, b in json.loads(lee("work", "warroid.trace.json"))["blocks"]:
            if k == "c":
                dueno[a - 0x4000:b - 0x4000] = b"\x01" * (b - a)
        for a, b in DATOS:
            self.assertFalse(any(dueno[a - 0x4000:b - 0x4000]), hex(a))
            dueno[a - 0x4000:b - 0x4000] = b"\x02" * (b - a)
        self.assertEqual(dueno.count(0), 0)

    def test_las_tablas_de_la_web(self):
        self.assertEqual(ROM[0x1CF1:0x1D04], bytes((16, 18, 20, 22, 24, 3, 4, 5, 6, 7, 1, 10, 2, 15, 3, 20, 5, 10, 15)))
        self.assertEqual(ROM[0x860:0x870], bytes((1,) * 4 + (8,) * 4 + (6,) * 4 + (0,) * 4))

    def test_son_veinte_escenas(self):
        sitios = [ROM[0x2CB8 + 2 * k] | ROM[0x2CB9 + 2 * k] << 8 for k in range(20)]
        self.assertEqual(len(set(sitios)), 20)
        self.assertTrue(all(0x87EF <= a < 0xC000 for a in sitios))


if __name__ == "__main__":
    unittest.main()
