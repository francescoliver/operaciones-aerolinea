# Operaciones de una aerolínea

**Dashboard ejecutivo de ingresos, ocupación y puntualidad** · Enero–febrero de 2026  
Caso académico con **12 vuelos y 35 reservas** · SQL Server → Excel → Power BI

¿Qué rutas concentran los retrasos, qué vuelos salen con capacidad disponible y qué canales aportan más ingresos? El informe reúne estas tres perspectivas para que Operaciones y Comercial puedan decidir dónde investigar primero.

[Ver la ficha en el portfolio](https://francescoliver.github.io/aerolinea.html) · [Abrir el dashboard en PDF](archivos/dashboard-aerolinea.pdf)

## Resultados del bimestre

| Indicador | Resultado | Cómo se calcula |
| :--- | ---: | :--- |
| Ingreso real | **26.320** | Billete y equipaje extra de reservas confirmadas o no-show en vuelos operados. |
| Ingreso perdido potencial | **1.450** | Importe asociado a cancelaciones de reserva o de vuelo, contado una vez por reserva. |
| Ocupación comercial | **29,8 %** | 31 plazas vendidas de 104 ofertadas en vuelos operados. Incluye los no-shows. |
| Retraso acumulado | **285 min** | Suma de minutos de retraso a nivel de vuelo. |

## Dashboard de Power BI

[![Dashboard de Power BI con ingresos por canal, ocupación comercial y retrasos por ruta](archivos/dashboard-aerolinea.png)](archivos/dashboard-aerolinea.pdf)

## Qué muestran los datos

- **Puntualidad.** BOG–MAD (140 min) y JFK–MAD (95 min) acumularon **235 de los 285 minutos** de retraso, un **82,5 %**. Ambos casos son el punto de partida para revisar las causas operativas.
- **Ocupación.** MAD–LHR vendió **3 de 24 plazas (12,5 %)**, frente al 29,8 % del conjunto. Revisaría la demanda por fecha y franja horaria antes de ajustar precios o capacidad.
- **Canales.** Web aportó **12.900**, casi la mitad del ingreso real. Agencia OTA concentró **755 de los 1.450** de ingreso perdido potencial, aunque tuvo una cancelación entre nueve reservas. Conviene revisar el importe de esa reserva y su causa.

### Desglose por canal

| Canal | Reservas | Ingreso real | Ingreso por equipaje | Ingreso perdido potencial | Reservas afectadas por cancelación |
| :--- | ---: | ---: | ---: | ---: | ---: |
| Web | 15 | 12.900 | 535 | 275 | 2 |
| App | 11 | 9.385 | 0 | 420 | 1 |
| Agencia OTA | 9 | 4.035 | 500 | 755 | 1 |
| **Total** | **35** | **26.320** | **1.035** | **1.450** | **4** |

El ingreso por equipaje ya forma parte del ingreso real. Los importes se expresan en las unidades del dataset. El cálculo presupone que el precio del billete y el cargo de equipaje están en una moneda comparable.

## Cómo se construyó

1. **SQL Server.** Consolidé vuelos, reservas y pasajeros con `LEFT JOIN`. Filtré por fecha de salida, normalicé canales y estados, y calculé la antelación de compra y los indicadores de venta y cancelación. Partí de vuelos para conservar la capacidad de los que operaron sin reservas.
2. **Excel y Power Query.** Preparé la tabla de intercambio y revisé los tipos de fechas e importes antes de cargarla en Power BI.
3. **Power BI y DAX.** Los ingresos se calculan a nivel de reserva. La capacidad y los retrasos se calculan por vuelo único, de modo que un vuelo con varias reservas aporta su capacidad y su retraso una sola vez. El informe permite filtrar por mes, ruta y estado.

Los datos cubren dos meses y 12 vuelos. Para comparar la rentabilidad de las rutas harían falta los costes de operación. Para decidir cambios de capacidad convendría observar más periodos.

## Archivos del proyecto

| Archivo | Qué contiene |
| :--- | :--- |
| [Consulta SQL](archivos/extraccion-aerolinea.sql) | Extracción, reglas de negocio y preparación de la tabla. |
| [Resumen por canal (CSV)](archivos/operaciones-aerolinea.csv) | Agregados de reservas, ingresos, equipaje y cancelaciones. |
| [Dashboard ejecutivo (PDF)](archivos/dashboard-aerolinea.pdf) | Exportación del informe de Power BI. |
