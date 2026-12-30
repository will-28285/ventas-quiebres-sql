-- Modelo de datos: ejecución y ventas en canal moderno (SQLite)
PRAGMA foreign_keys = ON;

CREATE TABLE mercaderistas (
    mercaderista_id INTEGER PRIMARY KEY,
    codigo          TEXT NOT NULL UNIQUE
);

CREATE TABLE tiendas (
    tienda_id       INTEGER PRIMARY KEY,
    nombre          TEXT NOT NULL UNIQUE,
    cadena          TEXT NOT NULL,
    zona            TEXT NOT NULL,
    mercaderista_id INTEGER NOT NULL REFERENCES mercaderistas (mercaderista_id)
);

CREATE TABLE productos (
    producto_id INTEGER PRIMARY KEY,
    nombre      TEXT NOT NULL UNIQUE,
    categoria   TEXT NOT NULL,
    precio      REAL NOT NULL CHECK (precio > 0)
);

-- Una fila por tienda, producto y semana (la fecha es el lunes)
CREATE TABLE ventas (
    semana      TEXT    NOT NULL,
    tienda_id   INTEGER NOT NULL REFERENCES tiendas (tienda_id),
    producto_id INTEGER NOT NULL REFERENCES productos (producto_id),
    unidades    INTEGER NOT NULL CHECK (unidades >= 0),
    importe     REAL    NOT NULL CHECK (importe >= 0),
    PRIMARY KEY (semana, tienda_id, producto_id)
);

-- Lo que se encontró en góndola frente a lo que decía el sistema
CREATE TABLE relevos (
    semana        TEXT    NOT NULL,
    tienda_id     INTEGER NOT NULL REFERENCES tiendas (tienda_id),
    producto_id   INTEGER NOT NULL REFERENCES productos (producto_id),
    en_gondola    INTEGER NOT NULL CHECK (en_gondola IN (0, 1)),
    stock_sistema INTEGER NOT NULL CHECK (stock_sistema >= 0),
    PRIMARY KEY (semana, tienda_id, producto_id)
);

CREATE TABLE visitas (
    semana      TEXT    NOT NULL,
    tienda_id   INTEGER NOT NULL REFERENCES tiendas (tienda_id),
    programadas INTEGER NOT NULL CHECK (programadas > 0),
    realizadas  INTEGER NOT NULL CHECK (realizadas BETWEEN 0 AND programadas),
    PRIMARY KEY (semana, tienda_id)
);
