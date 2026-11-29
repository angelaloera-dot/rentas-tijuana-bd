USE tijuana_rentals;

-- Proyecto final. Consultas y reportes sobre la base de datos de vivienda en Tijuana.
-- Cada consulta tiene su enunciado. Usan INNER, LEFT y RIGHT JOIN, subconsultas, CTE,
-- funciones de ventana, agrupaciones con HAVING, CASE, CONCAT y rangos de fechas.

-- Q01. Anuncios de renta con su colonia, zona y municipio (los que no tienen ubicacion tambien aparecen).
SELECT
    l.listing_id,
    pt.type_name AS tipo,
    COALESCE(n.neighborhood_name, 'Sin colonia') AS colonia,
    COALESCE(z.zone_name, 'Sin ubicar') AS zona,
    COALESCE(m.municipality_name, 'Sin ubicar') AS municipio,
    l.price AS renta
FROM listings AS l
INNER JOIN operation_types AS ot ON ot.operation_type_id = l.operation_type_id
INNER JOIN property_types AS pt ON pt.property_type_id = l.property_type_id
LEFT JOIN neighborhoods AS n ON n.neighborhood_id = l.neighborhood_id
LEFT JOIN zones AS z ON z.zone_id = n.zone_id
LEFT JOIN municipalities AS m ON m.municipality_id = z.municipality_id
WHERE ot.operation_name = 'renta'
ORDER BY l.price DESC;

-- Q02. Renta promedio, minima y maxima por zona.
SELECT
    COALESCE(z.zone_name, 'Sin ubicar') AS zona,
    COUNT(*) AS anuncios,
    ROUND(AVG(l.price), 2) AS renta_promedio,
    MIN(l.price) AS renta_minima,
    MAX(l.price) AS renta_maxima
FROM listings AS l
INNER JOIN operation_types AS ot ON ot.operation_type_id = l.operation_type_id
LEFT JOIN neighborhoods AS n ON n.neighborhood_id = l.neighborhood_id
LEFT JOIN zones AS z ON z.zone_id = n.zone_id
WHERE ot.operation_name = 'renta'
GROUP BY zona
ORDER BY renta_promedio DESC;

-- Q03. Precio promedio por metro cuadrado por zona y operacion (solo anuncios con superficie).
SELECT
    ot.operation_name AS operacion,
    COALESCE(z.zone_name, 'Sin ubicar') AS zona,
    COUNT(*) AS anuncios_con_m2,
    ROUND(AVG(l.price / l.area_m2), 2) AS precio_m2
FROM listings AS l
INNER JOIN operation_types AS ot ON ot.operation_type_id = l.operation_type_id
LEFT JOIN neighborhoods AS n ON n.neighborhood_id = l.neighborhood_id
LEFT JOIN zones AS z ON z.zone_id = n.zone_id
WHERE l.area_m2 IS NOT NULL
GROUP BY ot.operation_name, zona
ORDER BY ot.operation_name, precio_m2 DESC;

-- Q04. Las 10 colonias con la renta promedio mas alta, solo colonias con 3 anuncios o mas.
SELECT
    n.neighborhood_name AS colonia,
    z.zone_name AS zona,
    COUNT(*) AS anuncios,
    ROUND(AVG(l.price), 2) AS renta_promedio
FROM listings AS l
INNER JOIN operation_types AS ot ON ot.operation_type_id = l.operation_type_id
INNER JOIN neighborhoods AS n ON n.neighborhood_id = l.neighborhood_id
LEFT JOIN zones AS z ON z.zone_id = n.zone_id
WHERE ot.operation_name = 'renta'
GROUP BY n.neighborhood_name, z.zone_name
HAVING COUNT(*) >= 3
ORDER BY renta_promedio DESC
LIMIT 10;

-- Q05. Las 10 colonias con la renta promedio mas baja, solo colonias con 3 anuncios o mas.
SELECT
    n.neighborhood_name AS colonia,
    z.zone_name AS zona,
    COUNT(*) AS anuncios,
    ROUND(AVG(l.price), 2) AS renta_promedio
FROM listings AS l
INNER JOIN operation_types AS ot ON ot.operation_type_id = l.operation_type_id
INNER JOIN neighborhoods AS n ON n.neighborhood_id = l.neighborhood_id
LEFT JOIN zones AS z ON z.zone_id = n.zone_id
WHERE ot.operation_name = 'renta'
GROUP BY n.neighborhood_name, z.zone_name
HAVING COUNT(*) >= 3
ORDER BY renta_promedio
LIMIT 10;

-- Q06. Cuantos salarios minimos mensuales de la ZLFN cuesta la renta promedio de cada zona.
SELECT
    COALESCE(zone_name, 'Sin ubicar') AS zona,
    COUNT(*) AS anuncios,
    ROUND(AVG(monthly_rent), 2) AS renta_promedio,
    ROUND(AVG(minimum_wages_needed), 2) AS salarios_minimos,
    ROUND(AVG(poverty_lines_needed), 2) AS lineas_de_pobreza
FROM vw_rent_affordability
GROUP BY zona
ORDER BY salarios_minimos DESC;

-- Q07. Clasificacion de las rentas segun los salarios minimos que cuestan.
SELECT
    CASE
        WHEN minimum_wages_needed <= 1 THEN 'Hasta 1 salario minimo'
        WHEN minimum_wages_needed <= 2 THEN 'De 1 a 2 salarios'
        WHEN minimum_wages_needed <= 3 THEN 'De 2 a 3 salarios'
        ELSE 'Mas de 3 salarios'
    END AS rango,
    COUNT(*) AS anuncios,
    ROUND(COUNT(*) * 100 / (SELECT COUNT(*) FROM vw_rent_affordability), 2) AS porcentaje
FROM vw_rent_affordability
GROUP BY rango
ORDER BY MIN(minimum_wages_needed);

-- Q08. Porcentaje de rentas que mencionan un precio en dolares, por zona.
SELECT
    COALESCE(z.zone_name, 'Sin ubicar') AS zona,
    COUNT(*) AS anuncios,
    SUM(l.mentions_usd) AS mencionan_dolares,
    ROUND(SUM(l.mentions_usd) * 100 / COUNT(*), 2) AS porcentaje
FROM listings AS l
INNER JOIN operation_types AS ot ON ot.operation_type_id = l.operation_type_id
LEFT JOIN neighborhoods AS n ON n.neighborhood_id = l.neighborhood_id
LEFT JOIN zones AS z ON z.zone_id = n.zone_id
WHERE ot.operation_name = 'renta'
GROUP BY zona
ORDER BY porcentaje DESC;

-- Q09. Rentas anunciadas en dolares: precio en dolares del anuncio contra el precio en pesos
-- del portal convertido con el tipo de cambio FIX de Banxico del dia de la extraccion.
SELECT
    l.listing_id,
    n.neighborhood_name AS colonia,
    l.advertised_usd_price AS precio_usd_anuncio,
    l.price AS precio_mxn_portal,
    er.mxn_value AS tipo_cambio,
    ROUND(l.advertised_usd_price * er.mxn_value, 2) AS precio_usd_en_pesos
FROM listings AS l
INNER JOIN listing_prices AS lp ON lp.listing_id = l.listing_id
INNER JOIN exchange_rates AS er ON er.exchange_rate_id = lp.exchange_rate_id
LEFT JOIN neighborhoods AS n ON n.neighborhood_id = l.neighborhood_id
WHERE l.advertised_usd_price IS NOT NULL
ORDER BY l.advertised_usd_price DESC;

-- Q10. Anos de renta que equivalen al precio de compra por zona (precio de venta promedio entre
-- la renta anual promedio de la misma zona).
WITH promedios AS (
    SELECT
        z.zone_name,
        ot.operation_name,
        AVG(l.price) AS precio_promedio
    FROM listings AS l
    INNER JOIN operation_types AS ot ON ot.operation_type_id = l.operation_type_id
    INNER JOIN neighborhoods AS n ON n.neighborhood_id = l.neighborhood_id
    INNER JOIN zones AS z ON z.zone_id = n.zone_id
    GROUP BY z.zone_name, ot.operation_name
)
SELECT
    v.zone_name AS zona,
    ROUND(v.precio_promedio, 2) AS venta_promedio,
    ROUND(r.precio_promedio, 2) AS renta_promedio,
    ROUND(v.precio_promedio / (r.precio_promedio * 12), 1) AS anos_de_renta
FROM promedios AS v
INNER JOIN promedios AS r ON r.zone_name = v.zone_name AND r.operation_name = 'renta'
WHERE v.operation_name = 'venta'
ORDER BY anos_de_renta DESC;

-- Q11. Amenidades mas anunciadas en rentas y su categoria.
SELECT
    a.amenity_name AS amenidad,
    ac.category_name AS categoria,
    COUNT(*) AS anuncios
FROM listing_amenities AS la
INNER JOIN amenities AS a ON a.amenity_id = la.amenity_id
INNER JOIN amenity_categories AS ac ON ac.amenity_category_id = a.amenity_category_id
INNER JOIN listings AS l ON l.listing_id = la.listing_id
INNER JOIN operation_types AS ot ON ot.operation_type_id = l.operation_type_id
WHERE ot.operation_name = 'renta'
GROUP BY a.amenity_name, ac.category_name
ORDER BY anuncios DESC
LIMIT 15;

-- Q12. Amenidades que nunca aparecen en un anuncio de renta (RIGHT JOIN hacia el catalogo).
SELECT
    a.amenity_name AS amenidad
FROM listing_amenities AS la
INNER JOIN listings AS l ON l.listing_id = la.listing_id
    AND l.operation_type_id = (SELECT operation_type_id FROM operation_types WHERE operation_name = 'renta')
RIGHT JOIN amenities AS a ON a.amenity_id = la.amenity_id
WHERE la.listing_id IS NULL
ORDER BY a.amenity_name;

-- Q13. Renta promedio de los anuncios amueblados contra los no amueblados.
SELECT
    CASE l.is_furnished
        WHEN 1 THEN 'Amueblado'
        WHEN 0 THEN 'Sin amueblar'
        ELSE 'No lo dice'
    END AS mobiliario,
    COUNT(*) AS anuncios,
    ROUND(AVG(l.price), 2) AS renta_promedio
FROM listings AS l
INNER JOIN operation_types AS ot ON ot.operation_type_id = l.operation_type_id
WHERE ot.operation_name = 'renta'
GROUP BY mobiliario
ORDER BY renta_promedio DESC;

-- Q14. Renta promedio segun el numero de recamaras.
SELECT
    l.bedrooms AS recamaras,
    COUNT(*) AS anuncios,
    ROUND(AVG(l.price), 2) AS renta_promedio,
    ROUND(AVG(l.area_m2), 2) AS m2_promedio
FROM listings AS l
INNER JOIN operation_types AS ot ON ot.operation_type_id = l.operation_type_id
WHERE ot.operation_name = 'renta'
  AND l.bedrooms IS NOT NULL
GROUP BY l.bedrooms
ORDER BY l.bedrooms;

-- Q15. Anunciantes con mas anuncios y su lugar dentro de cada tipo de operacion.
SELECT
    operacion,
    anunciante,
    tipo,
    anuncios,
    lugar
FROM (
    SELECT
        ot.operation_name AS operacion,
        a.advertiser_name AS anunciante,
        adt.type_name AS tipo,
        COUNT(*) AS anuncios,
        DENSE_RANK() OVER (PARTITION BY ot.operation_name ORDER BY COUNT(*) DESC) AS lugar
    FROM listings AS l
    INNER JOIN operation_types AS ot ON ot.operation_type_id = l.operation_type_id
    INNER JOIN advertisers AS a ON a.advertiser_id = l.advertiser_id
    INNER JOIN advertiser_types AS adt ON adt.advertiser_type_id = a.advertiser_type_id
    GROUP BY ot.operation_name, a.advertiser_name, adt.type_name
) AS ranking
WHERE lugar <= 5
ORDER BY operacion, lugar;

-- Q16. Porcentaje de la oferta que concentran los 5 anunciantes con mas anuncios.
WITH por_anunciante AS (
    SELECT
        advertiser_id,
        COUNT(*) AS anuncios
    FROM listings
    WHERE advertiser_id IS NOT NULL
    GROUP BY advertiser_id
    ORDER BY anuncios DESC
    LIMIT 5
)
SELECT
    SUM(anuncios) AS anuncios_top5,
    (SELECT COUNT(*) FROM listings) AS total_anuncios,
    ROUND(SUM(anuncios) * 100 / (SELECT COUNT(*) FROM listings), 2) AS porcentaje
FROM por_anunciante;

-- Q17. Anuncio mas caro de cada zona (con empates).
WITH ranking AS (
    SELECT
        l.listing_id,
        ot.operation_name,
        z.zone_name,
        n.neighborhood_name,
        l.price,
        RANK() OVER (PARTITION BY ot.operation_name, z.zone_name ORDER BY l.price DESC) AS posicion
    FROM listings AS l
    INNER JOIN operation_types AS ot ON ot.operation_type_id = l.operation_type_id
    INNER JOIN neighborhoods AS n ON n.neighborhood_id = l.neighborhood_id
    INNER JOIN zones AS z ON z.zone_id = n.zone_id
)
SELECT
    operation_name AS operacion,
    zone_name AS zona,
    neighborhood_name AS colonia,
    listing_id,
    price AS precio
FROM ranking
WHERE posicion = 1
ORDER BY operacion, precio DESC;

-- Q18. Rentas por encima del promedio de su propia zona (subconsulta correlacionada).
SELECT
    l.listing_id,
    z.zone_name AS zona,
    n.neighborhood_name AS colonia,
    l.price AS renta
FROM listings AS l
INNER JOIN operation_types AS ot ON ot.operation_type_id = l.operation_type_id
INNER JOIN neighborhoods AS n ON n.neighborhood_id = l.neighborhood_id
INNER JOIN zones AS z ON z.zone_id = n.zone_id
WHERE ot.operation_name = 'renta'
  AND l.price > (SELECT AVG(l2.price)
                 FROM listings AS l2
                 INNER JOIN neighborhoods AS n2 ON n2.neighborhood_id = l2.neighborhood_id
                 WHERE n2.zone_id = n.zone_id
                   AND l2.operation_type_id = l.operation_type_id)
ORDER BY z.zone_name, l.price DESC;

-- Q19. Evolucion del salario minimo de la ZLFN contra la linea de pobreza urbana por persona
-- (promedio de los meses publicados en cada anio).
SELECT
    mw.wage_year AS anio,
    mw.daily_amount AS salario_diario,
    ROUND(mw.daily_amount * 30.4, 2) AS salario_mensual,
    ROUND(AVG(pl.poverty_line), 2) AS linea_pobreza_urbana,
    ROUND(mw.daily_amount * 30.4 / AVG(pl.poverty_line), 2) AS personas_que_cubre
FROM minimum_wages AS mw
INNER JOIN wage_zones AS wz ON wz.wage_zone_id = mw.wage_zone_id
LEFT JOIN poverty_lines AS pl ON YEAR(pl.period_month) = mw.wage_year AND pl.area = 'urbano'
WHERE wz.zone_code = 'zlfn'
GROUP BY mw.wage_year, mw.daily_amount
ORDER BY mw.wage_year;

-- Q20. Tipo de cambio FIX promedio, minimo y maximo por mes de 2026.
SELECT
    DATE_FORMAT(er.rate_date, '%Y-%m') AS mes,
    ROUND(AVG(er.mxn_value), 4) AS promedio,
    MIN(er.mxn_value) AS minimo,
    MAX(er.mxn_value) AS maximo
FROM exchange_rates AS er
INNER JOIN currencies AS c ON c.currency_id = er.currency_id
WHERE c.currency_code = 'USD'
  AND er.rate_date >= '2026-01-01' AND er.rate_date < '2027-01-01'
GROUP BY mes
ORDER BY mes;

-- Q21. Resumen de cada corrida del scraper.
SELECT
    sr.run_number AS corrida,
    s.source_name AS portal,
    ot.operation_name AS operacion,
    sr.started_at AS inicio,
    TIMEDIFF(sr.finished_at, sr.started_at) AS duracion,
    sr.pages_visited AS paginas,
    sr.listings_found AS anuncios
FROM scrape_runs AS sr
INNER JOIN sources AS s ON s.source_id = sr.source_id
INNER JOIN operation_types AS ot ON ot.operation_type_id = sr.operation_type_id
ORDER BY sr.run_number, ot.operation_name;

-- Q22. Colonias con su ubicacion y cuantas tienen zona estimada (por cercania) o sin ubicar.
SELECT
    CASE
        WHEN n.zone_id IS NULL THEN 'Sin ubicar'
        WHEN n.zone_is_estimated = 1 THEN 'Zona estimada por cercania'
        ELSE 'Zona de OpenStreetMap'
    END AS origen_de_la_zona,
    COUNT(*) AS colonias,
    GROUP_CONCAT(n.neighborhood_name ORDER BY n.neighborhood_name SEPARATOR ', ') AS ejemplos
FROM neighborhoods AS n
GROUP BY origen_de_la_zona;

-- Q23. Ultimos movimientos registrados en la bitacora y el procedimiento que los hizo (requiere Logs.sql).
SELECT
    log_id,
    entity AS entidad,
    action AS accion,
    user AS usuario,
    record_id AS registro,
    COALESCE(procedure_name, 'Cambio directo con SQL') AS procedimiento,
    log_date AS fecha
FROM logs
ORDER BY log_date DESC, log_id DESC
LIMIT 20;

-- Q24. Movimientos de la bitacora por procedimiento, accion y usuario.
SELECT
    COALESCE(procedure_name, 'Cambio directo con SQL') AS procedimiento,
    action AS accion,
    user AS usuario,
    COUNT(*) AS movimientos,
    MAX(log_date) AS ultimo_movimiento
FROM logs
GROUP BY procedimiento, action, user
ORDER BY movimientos DESC;

-- Q25. Ejemplos de uso de los procedimientos de reportes.
CALL sp_report_price_by_zone('renta');
CALL sp_report_affordable_rents(1.5);
CALL sp_report_search_listings('renta', 'Centro', 10000, 25000, 2);
CALL sp_report_top_amenities('renta', 10);
CALL sp_report_advertiser_share('venta');
CALL sp_report_price_history(1);
