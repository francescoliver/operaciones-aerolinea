# Operaciones de una aerolínea

[Ver ficha en el portfolio](https://francescoliver.github.io/aerolinea.html)

Un informe ejecutivo que cruza reservas y operaciones para comparar ingresos, ocupación y retrasos por ruta.

## Pregunta de negocio

¿Qué rutas aportan ingresos y dónde se concentra el retraso?

Caso académico de enero y febrero de 2026 con 35 reservas y 12 vuelos. La consulta en SQL Server consolida las tablas y conserva los vuelos operados sin ventas.

## Método

1. Normalizar textos y tipar importes y fechas.
2. Separar capacidad y retraso a nivel de vuelo de los ingresos a nivel de reserva.
3. Construir medidas DAX y filtros por mes, ruta y estado en Power BI.

## Dashboard de Power BI

[![Vista previa del dashboard](archivos/dashboard-aerolinea.png)](archivos/dashboard-aerolinea.pdf)

## Resultados

Se vendieron 31 de 104 plazas y la ocupación comercial fue del 29,8 %, incluidos los no-shows. BOG–MAD y JFK–MAD sumaron 235 de los 285 minutos de retraso.

## Aplicación y alcance

Revisaría la demanda de MAD–LHR, que vendió 3 de 24 plazas, y las dos incidencias más largas. Para evaluar rentabilidad por ruta harían falta costes.

## Archivos

- [Dashboard de Power BI](archivos/dashboard-aerolinea.pdf)
- [Consulta SQL](archivos/extraccion-aerolinea.sql)
- [Métricas por canal](archivos/operaciones-aerolinea.csv)
