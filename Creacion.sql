-- Proyecto final. Base de datos de anuncios de vivienda en Tijuana (renta y venta).
-- Guarda los anuncios extraidos del portal Mitula, su ubicacion (municipio, delegacion y colonia),
-- sus amenidades, el historial de precios por corrida de extraccion, el tipo de cambio FIX de Banxico,
-- los salarios minimos de CONASAMI y las lineas de pobreza de INEGI para medir que tan accesible es
-- la vivienda.

CREATE DATABASE IF NOT EXISTS tijuana_rentals;

USE tijuana_rentals;

CREATE TABLE municipalities (
    municipality_id SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    municipality_name VARCHAR(100) NOT NULL UNIQUE,
    state_name VARCHAR(100) NOT NULL DEFAULT 'Baja California',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Las zonas son las delegaciones municipales.
CREATE TABLE zones (
    zone_id SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    municipality_id SMALLINT UNSIGNED NOT NULL,
    zone_name VARCHAR(100) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (municipality_id) REFERENCES municipalities(municipality_id),
    UNIQUE KEY uq_zones_municipality_name (municipality_id, zone_name)
);

-- Una colonia sin ubicacion conocida queda sin zona (zone_id NULL).
CREATE TABLE neighborhoods (
    neighborhood_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    zone_id SMALLINT UNSIGNED NULL,
    neighborhood_name VARCHAR(150) NOT NULL UNIQUE,
    postal_code CHAR(5) NULL,
    latitude DECIMAL(9,6) NULL,
    longitude DECIMAL(9,6) NULL,
    zone_is_estimated TINYINT(1) NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (zone_id) REFERENCES zones(zone_id)
);

CREATE TABLE property_types (
    property_type_id SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    type_name VARCHAR(50) NOT NULL UNIQUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE operation_types (
    operation_type_id SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    operation_name VARCHAR(20) NOT NULL UNIQUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE currencies (
    currency_id SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    currency_code CHAR(3) NOT NULL UNIQUE,
    currency_name VARCHAR(50) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Tipo de cambio FIX de Banxico (serie SF43718): pesos por cada unidad de la moneda.
CREATE TABLE exchange_rates (
    exchange_rate_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    currency_id SMALLINT UNSIGNED NOT NULL,
    rate_date DATE NOT NULL,
    mxn_value DECIMAL(10,4) NOT NULL,
    series_code VARCHAR(20) NOT NULL DEFAULT 'SF43718',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (currency_id) REFERENCES currencies(currency_id),
    UNIQUE KEY uq_exchange_rates_currency_date (currency_id, rate_date),
    CHECK (mxn_value > 0)
);

CREATE TABLE sources (
    source_id SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    source_name VARCHAR(100) NOT NULL UNIQUE,
    base_url VARCHAR(200) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE advertiser_types (
    advertiser_type_id SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    type_name VARCHAR(50) NOT NULL UNIQUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Los agentes que publican con su nombre personal se guardan como "Agente independiente".
CREATE TABLE advertisers (
    advertiser_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    advertiser_type_id SMALLINT UNSIGNED NOT NULL,
    advertiser_name VARCHAR(150) NOT NULL UNIQUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (advertiser_type_id) REFERENCES advertiser_types(advertiser_type_id)
);

CREATE TABLE roles (
    role_id SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL UNIQUE,
    description VARCHAR(255) NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE app_users (
    app_user_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    role_id SMALLINT UNSIGNED NOT NULL,
    username VARCHAR(50) NOT NULL UNIQUE,
    full_name VARCHAR(150) NOT NULL,
    is_active TINYINT(1) NOT NULL DEFAULT 1,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (role_id) REFERENCES roles(role_id)
);

-- Cada ejecucion del scraper por portal y tipo de operacion.
CREATE TABLE scrape_runs (
    scrape_run_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    run_number INT UNSIGNED NOT NULL,
    source_id SMALLINT UNSIGNED NOT NULL,
    operation_type_id SMALLINT UNSIGNED NOT NULL,
    registered_by_user_id INT UNSIGNED NULL,
    started_at DATETIME NOT NULL,
    finished_at DATETIME NOT NULL,
    pages_visited SMALLINT UNSIGNED NOT NULL,
    listings_found INT UNSIGNED NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (source_id) REFERENCES sources(source_id),
    FOREIGN KEY (operation_type_id) REFERENCES operation_types(operation_type_id),
    FOREIGN KEY (registered_by_user_id) REFERENCES app_users(app_user_id),
    UNIQUE KEY uq_scrape_runs_run (run_number, source_id, operation_type_id),
    CHECK (finished_at >= started_at)
);

-- El precio es el de la ultima corrida en la que aparecio el anuncio; el historial va en listing_prices.
CREATE TABLE listings (
    listing_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    source_id SMALLINT UNSIGNED NOT NULL,
    operation_type_id SMALLINT UNSIGNED NOT NULL,
    property_type_id SMALLINT UNSIGNED NOT NULL,
    neighborhood_id INT UNSIGNED NULL,
    advertiser_id INT UNSIGNED NULL,
    currency_id SMALLINT UNSIGNED NOT NULL,
    source_listing_id VARCHAR(60) NOT NULL,
    url VARCHAR(255) NULL,
    price DECIMAL(14,2) NOT NULL,
    bedrooms TINYINT UNSIGNED NULL,
    bathrooms DECIMAL(3,1) NULL,
    area_m2 DECIMAL(10,2) NULL,
    is_furnished TINYINT(1) NULL,
    photo_count SMALLINT UNSIGNED NULL,
    mentions_usd TINYINT(1) NOT NULL DEFAULT 0,
    advertised_usd_price DECIMAL(14,2) NULL,
    published_date DATE NULL,
    description TEXT NULL,
    status ENUM('activo', 'retirado') NOT NULL DEFAULT 'activo',
    first_seen_at DATETIME NOT NULL,
    last_seen_at DATETIME NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (source_id) REFERENCES sources(source_id),
    FOREIGN KEY (operation_type_id) REFERENCES operation_types(operation_type_id),
    FOREIGN KEY (property_type_id) REFERENCES property_types(property_type_id),
    FOREIGN KEY (neighborhood_id) REFERENCES neighborhoods(neighborhood_id),
    FOREIGN KEY (advertiser_id) REFERENCES advertisers(advertiser_id),
    FOREIGN KEY (currency_id) REFERENCES currencies(currency_id),
    UNIQUE KEY uq_listings_source_listing (source_id, source_listing_id),
    CHECK (price > 0),
    CHECK (last_seen_at >= first_seen_at)
);

-- Historial: el precio que tenia cada anuncio en cada corrida.
-- scrape_run_id es NULL cuando el precio se cambio a mano y no en una corrida del scraper.
CREATE TABLE listing_prices (
    listing_price_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    listing_id INT UNSIGNED NOT NULL,
    scrape_run_id INT UNSIGNED NULL,
    currency_id SMALLINT UNSIGNED NOT NULL,
    exchange_rate_id INT UNSIGNED NULL,
    price DECIMAL(14,2) NOT NULL,
    recorded_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (listing_id) REFERENCES listings(listing_id),
    FOREIGN KEY (scrape_run_id) REFERENCES scrape_runs(scrape_run_id),
    FOREIGN KEY (currency_id) REFERENCES currencies(currency_id),
    FOREIGN KEY (exchange_rate_id) REFERENCES exchange_rates(exchange_rate_id),
    UNIQUE KEY uq_listing_prices_run (listing_id, scrape_run_id),
    CHECK (price > 0)
);

CREATE TABLE amenity_categories (
    amenity_category_id SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL UNIQUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE amenities (
    amenity_id SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    amenity_category_id SMALLINT UNSIGNED NOT NULL,
    amenity_name VARCHAR(100) NOT NULL UNIQUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (amenity_category_id) REFERENCES amenity_categories(amenity_category_id)
);

-- Un anuncio tiene varias amenidades y una amenidad aparece en muchos anuncios.
CREATE TABLE listing_amenities (
    listing_id INT UNSIGNED NOT NULL,
    amenity_id SMALLINT UNSIGNED NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (listing_id, amenity_id),
    FOREIGN KEY (listing_id) REFERENCES listings(listing_id),
    FOREIGN KEY (amenity_id) REFERENCES amenities(amenity_id)
);

-- Areas geograficas de CONASAMI: general y Zona Libre de la Frontera Norte (Tijuana).
CREATE TABLE wage_zones (
    wage_zone_id SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    zone_code VARCHAR(10) NOT NULL UNIQUE,
    zone_name VARCHAR(100) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE minimum_wages (
    minimum_wage_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    wage_zone_id SMALLINT UNSIGNED NOT NULL,
    wage_year SMALLINT UNSIGNED NOT NULL,
    daily_amount DECIMAL(8,2) NOT NULL,
    legal_source VARCHAR(100) NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (wage_zone_id) REFERENCES wage_zones(wage_zone_id),
    UNIQUE KEY uq_minimum_wages_zone_year (wage_zone_id, wage_year),
    CHECK (daily_amount > 0)
);

-- Lineas de pobreza por ingresos de INEGI, mensuales y por persona.
CREATE TABLE poverty_lines (
    poverty_line_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    period_month DATE NOT NULL,
    area ENUM('rural', 'urbano') NOT NULL,
    extreme_poverty_line DECIMAL(10,2) NOT NULL,
    poverty_line DECIMAL(10,2) NOT NULL,
    bulletin VARCHAR(30) NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uq_poverty_lines_period_area (period_month, area),
    CHECK (poverty_line >= extreme_poverty_line)
);

-- Vista con el detalle de cada anuncio, su precio en dolares y su precio por metro cuadrado.
-- El tipo de cambio es el del ultimo dia habil anterior o igual a la ultima vez que se vio el anuncio.
CREATE OR REPLACE VIEW vw_listings_detail AS
SELECT
    l.listing_id,
    ot.operation_name,
    pt.type_name AS property_type,
    m.municipality_name,
    z.zone_name,
    n.neighborhood_name,
    n.latitude,
    n.longitude,
    COALESCE(a.advertiser_name, 'Sin dato') AS advertiser_name,
    COALESCE(adt.type_name, 'sin dato') AS advertiser_type,
    l.price,
    ROUND(l.price / er.mxn_value, 2) AS price_usd,
    l.bedrooms,
    l.bathrooms,
    l.area_m2,
    ROUND(l.price / NULLIF(l.area_m2, 0), 2) AS price_per_m2,
    l.is_furnished,
    l.mentions_usd,
    l.advertised_usd_price,
    l.status,
    l.last_seen_at
FROM listings AS l
INNER JOIN operation_types AS ot ON ot.operation_type_id = l.operation_type_id
INNER JOIN property_types AS pt ON pt.property_type_id = l.property_type_id
LEFT JOIN neighborhoods AS n ON n.neighborhood_id = l.neighborhood_id
LEFT JOIN zones AS z ON z.zone_id = n.zone_id
LEFT JOIN municipalities AS m ON m.municipality_id = z.municipality_id
LEFT JOIN advertisers AS a ON a.advertiser_id = l.advertiser_id
LEFT JOIN advertiser_types AS adt ON adt.advertiser_type_id = a.advertiser_type_id
LEFT JOIN exchange_rates AS er ON er.exchange_rate_id = (
    SELECT er2.exchange_rate_id
    FROM exchange_rates AS er2
    INNER JOIN currencies AS c ON c.currency_id = er2.currency_id
    WHERE c.currency_code = 'USD'
      AND er2.rate_date <= DATE(l.last_seen_at)
    ORDER BY er2.rate_date DESC
    LIMIT 1
);

-- Vista de accesibilidad: cuantos salarios minimos mensuales (ZLFN, 30.4 dias) y cuantas lineas de
-- pobreza urbanas representa cada renta. Se usan el salario del anio y la linea del ultimo mes publicado.
CREATE OR REPLACE VIEW vw_rent_affordability AS
SELECT
    l.listing_id,
    pt.type_name AS property_type,
    z.zone_name,
    n.neighborhood_name,
    l.price AS monthly_rent,
    mw.daily_amount * 30.4 AS monthly_minimum_wage,
    ROUND(l.price / (mw.daily_amount * 30.4), 2) AS minimum_wages_needed,
    pl.poverty_line AS urban_poverty_line,
    ROUND(l.price / pl.poverty_line, 2) AS poverty_lines_needed
FROM listings AS l
INNER JOIN operation_types AS ot ON ot.operation_type_id = l.operation_type_id
INNER JOIN property_types AS pt ON pt.property_type_id = l.property_type_id
LEFT JOIN neighborhoods AS n ON n.neighborhood_id = l.neighborhood_id
LEFT JOIN zones AS z ON z.zone_id = n.zone_id
INNER JOIN minimum_wages AS mw ON mw.wage_year = YEAR(l.last_seen_at)
INNER JOIN wage_zones AS wz ON wz.wage_zone_id = mw.wage_zone_id AND wz.zone_code = 'zlfn'
INNER JOIN poverty_lines AS pl ON pl.area = 'urbano'
    AND pl.period_month = (SELECT MAX(pl2.period_month) FROM poverty_lines AS pl2
                           WHERE pl2.area = 'urbano' AND pl2.period_month <= l.last_seen_at)
WHERE ot.operation_name = 'renta';
