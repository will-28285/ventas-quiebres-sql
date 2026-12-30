# Ventas y quiebres de stock en canal moderno (SQL)

Análisis en SQL de las ventas, la disponibilidad en góndola y las visitas de mercaderistas en 40 tiendas. Responde ocho preguntas que se hace un equipo comercial de consumo masivo.

> **Datos ficticios.** La base se genera con `crear_base.py`. Las tiendas, cadenas, ventas y mercaderistas no son reales, así que los resultados muestran el método y no el comportamiento de una empresa.

## Resultados principales (2025)

- La venta fue de **S/ 2.84 millones**, 6.2 % más que en 2024 al comparar 52 semanas con 52 semanas.
- La disponibilidad en góndola (OSA) fue de **89.7 %**, con 2,567 quiebres.
- En el **45.9 % de los quiebres** el sistema indicaba que sí había stock.
- La venta perdida estimada fue de **S/ 225 mil**, equivalente al 7.9 % de la venta.
- Hubo **286 quiebres de tres o más semanas seguidas**. El más largo duró 15 semanas.

## Preguntas y técnicas

| Consulta | Pregunta | Técnica |
|---|---|---|
| [01](consultas/01_crecimiento_por_cadena.sql) | ¿Qué cadena creció más? | Agregación condicional |
| [02](consultas/02_productos_pareto.sql) | ¿Qué productos concentran el 80 % de la venta? | Suma acumulada con ventana |
| [03](consultas/03_mejores_tiendas_por_zona.sql) | ¿Qué tiendas lideran cada zona? | `RANK` y `PARTITION BY` |
| [04](consultas/04_osa_y_stock_fantasma.sql) | ¿Dónde falta producto aunque el sistema muestre stock? | Indicadores y `NULLIF` |
| [05](consultas/05_venta_perdida.sql) | ¿Cuánta venta se perdió por quiebres? | CTE encadenadas |
| [06](consultas/06_quiebres_consecutivos.sql) | ¿Dónde se repite el quiebre varias semanas? | *Gaps and islands* |
| [07](consultas/07_visitas_y_disponibilidad.sql) | ¿Menos visitas se relacionan con menor OSA? | Agregación antes del `JOIN` |
| [08](consultas/08_tendencia_mensual.sql) | ¿Cómo varió cada mes frente al año anterior? | `LAG` de 12 meses |

Los resultados completos están en la carpeta [`resultados`](resultados).

## Modelo de datos

```mermaid
erDiagram
    mercaderistas ||--o{ tiendas : atiende
    tiendas ||--o{ ventas : registra
    productos ||--o{ ventas : incluye
    tiendas ||--o{ relevos : tiene
    productos ||--o{ relevos : revisa
    tiendas ||--o{ visitas : recibe
```

Las ventas y los relevos tienen 50,400 filas cada uno: 40 tiendas, 12 productos y 105 semanas.

## Cómo ejecutarlo

Solo necesitas Python 3, sin instalar librerías:

```bash
python ejecutar_consultas.py
```

El programa crea la base `canal_moderno.db`, ejecuta las consultas y guarda los resultados en CSV. También puedes abrir la base con [DB Browser for SQLite](https://sqlitebrowser.org/) y ejecutar cada consulta ahí.

## Limitaciones

- La venta perdida es una estimación: supone que, sin quiebre, el producto habría vendido su promedio del trimestre en esa tienda.
- Los datos se generaron de modo que las visitas no realizadas aumenten los quiebres. Por eso la consulta 07 no demuestra esa relación en la realidad.

## Autor

William Yaranga Paquiyauri. Más de 11 años de experiencia en consumo masivo y canal moderno.
