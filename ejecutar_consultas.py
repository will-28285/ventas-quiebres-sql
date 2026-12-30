"""Crea la base si no existe, ejecuta cada consulta y guarda el resultado en CSV."""
import csv
import sqlite3
from pathlib import Path

from crear_base import BASE, crear_base

CARPETA = Path(__file__).parent


def main():
    if not BASE.exists():
        crear_base()
    salida = CARPETA / "resultados"
    salida.mkdir(exist_ok=True)
    con = sqlite3.connect(BASE)
    for archivo in sorted((CARPETA / "consultas").glob("*.sql")):
        cursor = con.execute(archivo.read_text(encoding="utf-8"))
        columnas = [c[0] for c in cursor.description]
        filas = cursor.fetchall()
        with open(salida / f"{archivo.stem}.csv", "w", newline="", encoding="utf-8-sig") as f:
            csv.writer(f).writerows([columnas, *filas])
        print(f"\n=== {archivo.stem} ({len(filas)} filas) ===")
        print(" | ".join(columnas))
        for fila in filas[:10]:
            print(" | ".join(str(v) for v in fila))
    con.close()


if __name__ == "__main__":
    main()
