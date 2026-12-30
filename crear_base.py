"""Crea canal_moderno.db con datos ficticios. Siempre genera los mismos datos."""
import math
import random
import sqlite3
from datetime import date, timedelta
from pathlib import Path

CARPETA = Path(__file__).parent
BASE = CARPETA / "canal_moderno.db"

CADENAS = {"Cadena Norte": 1.25, "Cadena Central": 1.0, "Cadena Express": 0.65}
ZONAS = ["Lima Norte", "Lima Sur", "Lima Este", "Lima Centro"]
PRODUCTOS = [
    ("Papas clásicas 150 g", "Papas", 6.9, 30), ("Papas clásicas 40 g", "Papas", 2.5, 38),
    ("Papas onduladas 150 g", "Papas", 7.2, 20), ("Papas picantes 150 g", "Papas", 7.2, 12),
    ("Tortillas de queso 200 g", "Tortillas", 7.9, 24), ("Tortillas de queso 45 g", "Tortillas", 2.4, 27),
    ("Tortillas picantes 200 g", "Tortillas", 7.9, 11), ("Extruidos de queso 100 g", "Extruidos", 4.5, 18),
    ("Extruidos de maíz 100 g", "Extruidos", 4.2, 9), ("Mix de snacks 180 g", "Mixes", 8.5, 15),
    ("Mix familiar 300 g", "Mixes", 12.9, 8), ("Maní salado 120 g", "Frutos secos", 5.5, 7),
]


def crear_base(ruta=BASE):
    azar = random.Random(2025)
    ruta = Path(ruta)
    ruta.unlink(missing_ok=True)
    con = sqlite3.connect(ruta)
    con.executescript((CARPETA / "esquema.sql").read_text(encoding="utf-8"))

    # Cada mercaderista tiene un nivel de cumplimiento distinto
    cumplimiento = {i: azar.uniform(0.72, 0.99) for i in range(1, 11)}
    con.executemany("INSERT INTO mercaderistas VALUES (?, ?)",
                    [(i, f"MER-{i:02d}") for i in cumplimiento])

    tiendas = []
    for i in range(1, 41):
        cadena = list(CADENAS)[(i - 1) % 3]
        tiendas.append((i, f"Tienda {i:02d}", cadena, ZONAS[(i - 1) % 4], (i - 1) % 10 + 1))
    con.executemany("INSERT INTO tiendas VALUES (?, ?, ?, ?, ?)", tiendas)
    con.executemany("INSERT INTO productos VALUES (?, ?, ?, ?)",
                    [(i, n, c, p) for i, (n, c, p, _) in enumerate(PRODUCTOS, 1)])

    tamano = {t[0]: azar.uniform(0.7, 1.4) for t in tiendas}
    agotado = {}
    ventas, relevos, visitas = [], [], []
    for s in range(105):
        lunes = date(2024, 1, 1) + timedelta(weeks=s)
        semana = lunes.isoformat()
        temporada = 1 + 0.12 * math.cos(2 * math.pi * (lunes.month - 1) / 12)
        if lunes.month in (7, 12):
            temporada += 0.15
        crecimiento = 1.06 if lunes.year == 2025 else 1.0
        for tid, _, cadena, _, mid in tiendas:
            programadas = 2 if cadena == "Cadena Express" else 3
            realizadas = sum(azar.random() < cumplimiento[mid] for _ in range(programadas))
            visitas.append((semana, tid, programadas, realizadas))
            falta = 1 - realizadas / programadas
            for pid, (_, _, precio, base) in enumerate(PRODUCTOS, 1):
                # Un quiebre es más probable si faltaron visitas o si ya venía de antes
                riesgo = 0.04 + 0.14 * falta + (0.38 if agotado.get((tid, pid)) else 0)
                quiebre = azar.random() < riesgo
                agotado[tid, pid] = quiebre
                media = base * CADENAS[cadena] * tamano[tid] * temporada * crecimiento
                unidades = max(0, round(azar.gauss(media, media * 0.18)))
                if quiebre:
                    unidades = round(unidades * azar.uniform(0.1, 0.45))
                    stock = azar.randint(6, 40) if azar.random() < 0.45 else 0
                else:
                    stock = azar.randint(10, 120)
                ventas.append((semana, tid, pid, unidades, round(unidades * precio, 2)))
                relevos.append((semana, tid, pid, int(not quiebre), stock))
    con.executemany("INSERT INTO ventas VALUES (?, ?, ?, ?, ?)", ventas)
    con.executemany("INSERT INTO relevos VALUES (?, ?, ?, ?, ?)", relevos)
    con.executemany("INSERT INTO visitas VALUES (?, ?, ?, ?)", visitas)
    con.commit()
    con.close()
    return ruta


if __name__ == "__main__":
    print("Base creada:", crear_base().name)
