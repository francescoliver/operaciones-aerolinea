USE AEROLINEA;
GO

/*
CASO: enero y febrero de 2026, segun fecha de salida.
Una fila por reserva, mas una fila para cada vuelo sin reservas.

Reglas del ejercicio:
- Confirmado y No-Show generan ingresos en vuelos operados.
- Una cancelacion de reserva o de vuelo genera ingreso perdido potencial.
- Si ambas cancelaciones coinciden, se cuenta el importe una sola vez.
- Cancelaciones del vuelo se atribuyen primero a la aerolinea.
- Retraso operativo: cualquier minuto de retraso positivo.
- Billete y equipaje deben estar expresados en una moneda comparable.
  La tabla no informa la moneda del billete ni incorpora tipos de cambio.

IMPORTANTE PARA POWER BI:
capacidad_asientos y minutos_retraso son datos del VUELO y se repiten
en sus reservas. No sumar capacidad ni promediar retrasos directamente
sobre este tablon. Crear una tabla de vuelos unicos para esas medidas.
*/

WITH Base AS (
    SELECT
        v.vuelo_id,
        UPPER(TRIM(v.codigo_vuelo)) AS codigo_vuelo,
        UPPER(TRIM(v.origen)) AS origen,
        UPPER(TRIM(v.destino)) AS destino,
        v.fecha_salida,
        CAST(v.fecha_salida AS date) AS fecha_vuelo,
        v.capacidad_asientos,
        CASE UPPER(TRIM(v.estado_vuelo))
            WHEN 'COMPLETADO' THEN 'Completado'
            WHEN 'RETRASADO' THEN 'Retrasado'
            WHEN 'CANCELADO' THEN 'Cancelado'
            ELSE 'Sin dato'
        END AS estado_vuelo,
        v.minutos_retraso,

        r.reserva_id,
        p.pasajero_id,
        CASE WHEN p.pasajero_id IS NOT NULL THEN
            UPPER(LEFT(TRIM(p.nombre), 1))
            + SUBSTRING(TRIM(p.nombre), 2, LEN(TRIM(p.nombre)))
        END AS nombre,
        UPPER(TRIM(p.pais)) AS pais,
        CASE WHEN p.pasajero_id IS NOT NULL THEN
            COALESCE(NULLIF(TRIM(p.nivel_fidelidad), ''), 'Sin dato')
        END AS nivel_fidelidad,
        r.fecha_compra,
        CASE WHEN r.reserva_id IS NOT NULL THEN
            COALESCE(NULLIF(TRIM(r.clase), ''), 'Sin dato')
        END AS clase,

        CASE
            WHEN r.reserva_id IS NULL THEN 'Sin venta'
            WHEN UPPER(TRIM(r.canal_venta)) = 'WEB' THEN 'Web'
            WHEN UPPER(TRIM(r.canal_venta)) = 'APP' THEN 'App'
            WHEN UPPER(TRIM(r.canal_venta)) IN
                 ('AGENCIA_OTA', 'AGENCIA OTA', 'AGENCIA', 'OTA')
                THEN 'Agencia_OTA'
            ELSE 'Sin dato'
        END AS canal_venta,

        CASE
            WHEN r.reserva_id IS NULL THEN 'Sin reserva'
            WHEN UPPER(TRIM(r.estado_reserva)) = 'CONFIRMADO'
                THEN 'Confirmado'
            WHEN UPPER(TRIM(r.estado_reserva)) IN ('NO-SHOW', 'NO SHOW')
                THEN 'No-Show'
            WHEN UPPER(TRIM(r.estado_reserva)) = 'CANCELADO'
                THEN 'Cancelado'
            ELSE 'Sin dato'
        END AS estado_reserva,

        COALESCE(r.precio_billete, 0) AS precio_billete,
        COALESCE(r.equipaje_extra_usd, 0) AS equipaje_extra_usd

    FROM dbo.vuelos v
    LEFT JOIN dbo.reservas r
        ON v.vuelo_id = r.vuelo_id
    LEFT JOIN dbo.pasajeros p
        ON r.pasajero_id = p.pasajero_id

    -- Se filtra el periodo de los vuelos, no el de compra.
    WHERE v.fecha_salida >= '20260101'
      AND v.fecha_salida <  '20260301'
),
Indicadores AS (
    SELECT
        *,
        CASE WHEN reserva_id IS NOT NULL THEN 1 ELSE 0 END AS es_reserva,
        CASE WHEN estado_vuelo IN ('Completado', 'Retrasado')
            THEN 1 ELSE 0 END AS es_vuelo_operado,

        CASE WHEN reserva_id IS NOT NULL
                  AND estado_vuelo IN ('Completado', 'Retrasado')
                  AND estado_reserva IN ('Confirmado', 'No-Show')
            THEN 1 ELSE 0 END AS es_venta_valida,

        CASE WHEN reserva_id IS NOT NULL
                  AND (estado_reserva = 'Cancelado' OR estado_vuelo = 'Cancelado')
            THEN 1 ELSE 0 END AS es_cancelacion_total,

        CASE WHEN reserva_id IS NOT NULL AND estado_vuelo = 'Cancelado'
            THEN 1 ELSE 0 END AS es_cancelacion_aerolinea,

        CASE WHEN reserva_id IS NOT NULL
                  AND estado_reserva = 'Cancelado'
                  AND estado_vuelo IN ('Completado', 'Retrasado')
            THEN 1 ELSE 0 END AS es_cancelacion_cliente,

        CASE WHEN reserva_id IS NOT NULL
                  AND estado_reserva = 'No-Show'
                  AND estado_vuelo IN ('Completado', 'Retrasado')
            THEN 1 ELSE 0 END AS es_no_show
    FROM Base
)

SELECT
    vuelo_id,
    codigo_vuelo,
    origen,
    destino,
    CONCAT(origen, ' -> ', destino) AS ruta,
    fecha_salida,
    fecha_vuelo,
    capacidad_asientos,
    estado_vuelo,
    CASE
        WHEN estado_vuelo = 'Cancelado' THEN 'Cancelado'
        WHEN es_vuelo_operado = 1 AND minutos_retraso > 0 THEN 'Con retraso'
        WHEN es_vuelo_operado = 1 AND minutos_retraso = 0 THEN 'Sin retraso'
        ELSE 'Sin dato'
    END AS estado_operativo,
    minutos_retraso,
    es_vuelo_operado,

    CASE WHEN reserva_id IS NULL THEN 'Vuelo sin reservas'
         ELSE 'Reserva' END AS tipo_fila,
    reserva_id,
    pasajero_id,
    nombre,
    pais,
    nivel_fidelidad,
    fecha_compra,
    DATEDIFF(day, fecha_compra, fecha_vuelo) AS antelacion_compra_dias,
    clase,
    canal_venta,
    estado_reserva,
    precio_billete,
    equipaje_extra_usd,

    precio_billete + equipaje_extra_usd AS ingreso_potencial,
    CASE WHEN es_venta_valida = 1
         THEN precio_billete + equipaje_extra_usd
         ELSE 0 END AS ingreso_real,
    CASE WHEN es_cancelacion_total = 1
         THEN precio_billete + equipaje_extra_usd
         ELSE 0 END AS ingreso_perdido,
    CASE WHEN es_venta_valida = 1
         THEN equipaje_extra_usd ELSE 0 END AS ingreso_equipaje_real,

    es_reserva,
    es_venta_valida,
    es_cancelacion_total,
    es_cancelacion_aerolinea,
    es_cancelacion_cliente,
    es_no_show

FROM Indicadores
ORDER BY fecha_salida, vuelo_id, reserva_id;
