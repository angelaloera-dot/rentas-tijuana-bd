USE tijuana_rentals;

-- Proyecto final. Entidad de bitacora (logs): registra la entidad, fecha, accion, usuario y
-- procedimiento de cada INSERT, UPDATE y DELETE mediante triggers. Las consultas no se registran.
-- Cada procedimiento que modifica datos (create, update, delete_one y delete_all) guarda su nombre
-- en la variable @sp_actual antes de modificar la tabla; el trigger lo guarda en procedure_name.
-- Si el cambio se hizo directo con SQL y no con un procedimiento, procedure_name queda en NULL.
-- Ejecutar despues de Creacion.sql e Insertar.sql.
-- El usuario es el de la conexion (USER()); una aplicacion puede indicar el usuario final con
--   SET @app_user = 'nombre';

CREATE TABLE IF NOT EXISTS logs (
    log_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    entity VARCHAR(64) NOT NULL,
    log_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    action ENUM('INSERT', 'UPDATE', 'DELETE') NOT NULL,
    user VARCHAR(100) NOT NULL,
    record_id VARCHAR(100) NULL,
    procedure_name VARCHAR(64) NULL,
    INDEX idx_logs_entity_date (entity, log_date)
);

DELIMITER $$

DROP TRIGGER IF EXISTS trg_advertiser_types_ai$$
CREATE TRIGGER trg_advertiser_types_ai AFTER INSERT ON `advertiser_types` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('advertiser_types', NOW(), 'INSERT', COALESCE(@app_user, USER()), NEW.`advertiser_type_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_advertiser_types_au$$
CREATE TRIGGER trg_advertiser_types_au AFTER UPDATE ON `advertiser_types` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('advertiser_types', NOW(), 'UPDATE', COALESCE(@app_user, USER()), NEW.`advertiser_type_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_advertiser_types_ad$$
CREATE TRIGGER trg_advertiser_types_ad AFTER DELETE ON `advertiser_types` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('advertiser_types', NOW(), 'DELETE', COALESCE(@app_user, USER()), OLD.`advertiser_type_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_advertisers_ai$$
CREATE TRIGGER trg_advertisers_ai AFTER INSERT ON `advertisers` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('advertisers', NOW(), 'INSERT', COALESCE(@app_user, USER()), NEW.`advertiser_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_advertisers_au$$
CREATE TRIGGER trg_advertisers_au AFTER UPDATE ON `advertisers` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('advertisers', NOW(), 'UPDATE', COALESCE(@app_user, USER()), NEW.`advertiser_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_advertisers_ad$$
CREATE TRIGGER trg_advertisers_ad AFTER DELETE ON `advertisers` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('advertisers', NOW(), 'DELETE', COALESCE(@app_user, USER()), OLD.`advertiser_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_amenities_ai$$
CREATE TRIGGER trg_amenities_ai AFTER INSERT ON `amenities` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('amenities', NOW(), 'INSERT', COALESCE(@app_user, USER()), NEW.`amenity_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_amenities_au$$
CREATE TRIGGER trg_amenities_au AFTER UPDATE ON `amenities` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('amenities', NOW(), 'UPDATE', COALESCE(@app_user, USER()), NEW.`amenity_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_amenities_ad$$
CREATE TRIGGER trg_amenities_ad AFTER DELETE ON `amenities` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('amenities', NOW(), 'DELETE', COALESCE(@app_user, USER()), OLD.`amenity_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_amenity_categories_ai$$
CREATE TRIGGER trg_amenity_categories_ai AFTER INSERT ON `amenity_categories` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('amenity_categories', NOW(), 'INSERT', COALESCE(@app_user, USER()), NEW.`amenity_category_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_amenity_categories_au$$
CREATE TRIGGER trg_amenity_categories_au AFTER UPDATE ON `amenity_categories` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('amenity_categories', NOW(), 'UPDATE', COALESCE(@app_user, USER()), NEW.`amenity_category_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_amenity_categories_ad$$
CREATE TRIGGER trg_amenity_categories_ad AFTER DELETE ON `amenity_categories` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('amenity_categories', NOW(), 'DELETE', COALESCE(@app_user, USER()), OLD.`amenity_category_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_app_users_ai$$
CREATE TRIGGER trg_app_users_ai AFTER INSERT ON `app_users` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('app_users', NOW(), 'INSERT', COALESCE(@app_user, USER()), NEW.`app_user_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_app_users_au$$
CREATE TRIGGER trg_app_users_au AFTER UPDATE ON `app_users` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('app_users', NOW(), 'UPDATE', COALESCE(@app_user, USER()), NEW.`app_user_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_app_users_ad$$
CREATE TRIGGER trg_app_users_ad AFTER DELETE ON `app_users` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('app_users', NOW(), 'DELETE', COALESCE(@app_user, USER()), OLD.`app_user_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_currencies_ai$$
CREATE TRIGGER trg_currencies_ai AFTER INSERT ON `currencies` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('currencies', NOW(), 'INSERT', COALESCE(@app_user, USER()), NEW.`currency_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_currencies_au$$
CREATE TRIGGER trg_currencies_au AFTER UPDATE ON `currencies` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('currencies', NOW(), 'UPDATE', COALESCE(@app_user, USER()), NEW.`currency_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_currencies_ad$$
CREATE TRIGGER trg_currencies_ad AFTER DELETE ON `currencies` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('currencies', NOW(), 'DELETE', COALESCE(@app_user, USER()), OLD.`currency_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_exchange_rates_ai$$
CREATE TRIGGER trg_exchange_rates_ai AFTER INSERT ON `exchange_rates` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('exchange_rates', NOW(), 'INSERT', COALESCE(@app_user, USER()), NEW.`exchange_rate_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_exchange_rates_au$$
CREATE TRIGGER trg_exchange_rates_au AFTER UPDATE ON `exchange_rates` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('exchange_rates', NOW(), 'UPDATE', COALESCE(@app_user, USER()), NEW.`exchange_rate_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_exchange_rates_ad$$
CREATE TRIGGER trg_exchange_rates_ad AFTER DELETE ON `exchange_rates` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('exchange_rates', NOW(), 'DELETE', COALESCE(@app_user, USER()), OLD.`exchange_rate_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_listing_amenities_ai$$
CREATE TRIGGER trg_listing_amenities_ai AFTER INSERT ON `listing_amenities` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('listing_amenities', NOW(), 'INSERT', COALESCE(@app_user, USER()), CONCAT_WS('-', NEW.`listing_id`, NEW.`amenity_id`), @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_listing_amenities_au$$
CREATE TRIGGER trg_listing_amenities_au AFTER UPDATE ON `listing_amenities` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('listing_amenities', NOW(), 'UPDATE', COALESCE(@app_user, USER()), CONCAT_WS('-', NEW.`listing_id`, NEW.`amenity_id`), @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_listing_amenities_ad$$
CREATE TRIGGER trg_listing_amenities_ad AFTER DELETE ON `listing_amenities` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('listing_amenities', NOW(), 'DELETE', COALESCE(@app_user, USER()), CONCAT_WS('-', OLD.`listing_id`, OLD.`amenity_id`), @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_listing_prices_ai$$
CREATE TRIGGER trg_listing_prices_ai AFTER INSERT ON `listing_prices` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('listing_prices', NOW(), 'INSERT', COALESCE(@app_user, USER()), NEW.`listing_price_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_listing_prices_au$$
CREATE TRIGGER trg_listing_prices_au AFTER UPDATE ON `listing_prices` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('listing_prices', NOW(), 'UPDATE', COALESCE(@app_user, USER()), NEW.`listing_price_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_listing_prices_ad$$
CREATE TRIGGER trg_listing_prices_ad AFTER DELETE ON `listing_prices` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('listing_prices', NOW(), 'DELETE', COALESCE(@app_user, USER()), OLD.`listing_price_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_listings_ai$$
CREATE TRIGGER trg_listings_ai AFTER INSERT ON `listings` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('listings', NOW(), 'INSERT', COALESCE(@app_user, USER()), NEW.`listing_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_listings_au$$
CREATE TRIGGER trg_listings_au AFTER UPDATE ON `listings` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('listings', NOW(), 'UPDATE', COALESCE(@app_user, USER()), NEW.`listing_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_listings_ad$$
CREATE TRIGGER trg_listings_ad AFTER DELETE ON `listings` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('listings', NOW(), 'DELETE', COALESCE(@app_user, USER()), OLD.`listing_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_minimum_wages_ai$$
CREATE TRIGGER trg_minimum_wages_ai AFTER INSERT ON `minimum_wages` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('minimum_wages', NOW(), 'INSERT', COALESCE(@app_user, USER()), NEW.`minimum_wage_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_minimum_wages_au$$
CREATE TRIGGER trg_minimum_wages_au AFTER UPDATE ON `minimum_wages` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('minimum_wages', NOW(), 'UPDATE', COALESCE(@app_user, USER()), NEW.`minimum_wage_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_minimum_wages_ad$$
CREATE TRIGGER trg_minimum_wages_ad AFTER DELETE ON `minimum_wages` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('minimum_wages', NOW(), 'DELETE', COALESCE(@app_user, USER()), OLD.`minimum_wage_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_municipalities_ai$$
CREATE TRIGGER trg_municipalities_ai AFTER INSERT ON `municipalities` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('municipalities', NOW(), 'INSERT', COALESCE(@app_user, USER()), NEW.`municipality_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_municipalities_au$$
CREATE TRIGGER trg_municipalities_au AFTER UPDATE ON `municipalities` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('municipalities', NOW(), 'UPDATE', COALESCE(@app_user, USER()), NEW.`municipality_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_municipalities_ad$$
CREATE TRIGGER trg_municipalities_ad AFTER DELETE ON `municipalities` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('municipalities', NOW(), 'DELETE', COALESCE(@app_user, USER()), OLD.`municipality_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_neighborhoods_ai$$
CREATE TRIGGER trg_neighborhoods_ai AFTER INSERT ON `neighborhoods` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('neighborhoods', NOW(), 'INSERT', COALESCE(@app_user, USER()), NEW.`neighborhood_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_neighborhoods_au$$
CREATE TRIGGER trg_neighborhoods_au AFTER UPDATE ON `neighborhoods` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('neighborhoods', NOW(), 'UPDATE', COALESCE(@app_user, USER()), NEW.`neighborhood_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_neighborhoods_ad$$
CREATE TRIGGER trg_neighborhoods_ad AFTER DELETE ON `neighborhoods` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('neighborhoods', NOW(), 'DELETE', COALESCE(@app_user, USER()), OLD.`neighborhood_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_operation_types_ai$$
CREATE TRIGGER trg_operation_types_ai AFTER INSERT ON `operation_types` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('operation_types', NOW(), 'INSERT', COALESCE(@app_user, USER()), NEW.`operation_type_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_operation_types_au$$
CREATE TRIGGER trg_operation_types_au AFTER UPDATE ON `operation_types` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('operation_types', NOW(), 'UPDATE', COALESCE(@app_user, USER()), NEW.`operation_type_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_operation_types_ad$$
CREATE TRIGGER trg_operation_types_ad AFTER DELETE ON `operation_types` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('operation_types', NOW(), 'DELETE', COALESCE(@app_user, USER()), OLD.`operation_type_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_poverty_lines_ai$$
CREATE TRIGGER trg_poverty_lines_ai AFTER INSERT ON `poverty_lines` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('poverty_lines', NOW(), 'INSERT', COALESCE(@app_user, USER()), NEW.`poverty_line_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_poverty_lines_au$$
CREATE TRIGGER trg_poverty_lines_au AFTER UPDATE ON `poverty_lines` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('poverty_lines', NOW(), 'UPDATE', COALESCE(@app_user, USER()), NEW.`poverty_line_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_poverty_lines_ad$$
CREATE TRIGGER trg_poverty_lines_ad AFTER DELETE ON `poverty_lines` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('poverty_lines', NOW(), 'DELETE', COALESCE(@app_user, USER()), OLD.`poverty_line_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_property_types_ai$$
CREATE TRIGGER trg_property_types_ai AFTER INSERT ON `property_types` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('property_types', NOW(), 'INSERT', COALESCE(@app_user, USER()), NEW.`property_type_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_property_types_au$$
CREATE TRIGGER trg_property_types_au AFTER UPDATE ON `property_types` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('property_types', NOW(), 'UPDATE', COALESCE(@app_user, USER()), NEW.`property_type_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_property_types_ad$$
CREATE TRIGGER trg_property_types_ad AFTER DELETE ON `property_types` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('property_types', NOW(), 'DELETE', COALESCE(@app_user, USER()), OLD.`property_type_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_roles_ai$$
CREATE TRIGGER trg_roles_ai AFTER INSERT ON `roles` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('roles', NOW(), 'INSERT', COALESCE(@app_user, USER()), NEW.`role_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_roles_au$$
CREATE TRIGGER trg_roles_au AFTER UPDATE ON `roles` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('roles', NOW(), 'UPDATE', COALESCE(@app_user, USER()), NEW.`role_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_roles_ad$$
CREATE TRIGGER trg_roles_ad AFTER DELETE ON `roles` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('roles', NOW(), 'DELETE', COALESCE(@app_user, USER()), OLD.`role_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_scrape_runs_ai$$
CREATE TRIGGER trg_scrape_runs_ai AFTER INSERT ON `scrape_runs` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('scrape_runs', NOW(), 'INSERT', COALESCE(@app_user, USER()), NEW.`scrape_run_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_scrape_runs_au$$
CREATE TRIGGER trg_scrape_runs_au AFTER UPDATE ON `scrape_runs` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('scrape_runs', NOW(), 'UPDATE', COALESCE(@app_user, USER()), NEW.`scrape_run_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_scrape_runs_ad$$
CREATE TRIGGER trg_scrape_runs_ad AFTER DELETE ON `scrape_runs` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('scrape_runs', NOW(), 'DELETE', COALESCE(@app_user, USER()), OLD.`scrape_run_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_sources_ai$$
CREATE TRIGGER trg_sources_ai AFTER INSERT ON `sources` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('sources', NOW(), 'INSERT', COALESCE(@app_user, USER()), NEW.`source_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_sources_au$$
CREATE TRIGGER trg_sources_au AFTER UPDATE ON `sources` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('sources', NOW(), 'UPDATE', COALESCE(@app_user, USER()), NEW.`source_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_sources_ad$$
CREATE TRIGGER trg_sources_ad AFTER DELETE ON `sources` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('sources', NOW(), 'DELETE', COALESCE(@app_user, USER()), OLD.`source_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_wage_zones_ai$$
CREATE TRIGGER trg_wage_zones_ai AFTER INSERT ON `wage_zones` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('wage_zones', NOW(), 'INSERT', COALESCE(@app_user, USER()), NEW.`wage_zone_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_wage_zones_au$$
CREATE TRIGGER trg_wage_zones_au AFTER UPDATE ON `wage_zones` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('wage_zones', NOW(), 'UPDATE', COALESCE(@app_user, USER()), NEW.`wage_zone_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_wage_zones_ad$$
CREATE TRIGGER trg_wage_zones_ad AFTER DELETE ON `wage_zones` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('wage_zones', NOW(), 'DELETE', COALESCE(@app_user, USER()), OLD.`wage_zone_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_zones_ai$$
CREATE TRIGGER trg_zones_ai AFTER INSERT ON `zones` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('zones', NOW(), 'INSERT', COALESCE(@app_user, USER()), NEW.`zone_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_zones_au$$
CREATE TRIGGER trg_zones_au AFTER UPDATE ON `zones` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('zones', NOW(), 'UPDATE', COALESCE(@app_user, USER()), NEW.`zone_id`, @sp_actual);
END$$

DROP TRIGGER IF EXISTS trg_zones_ad$$
CREATE TRIGGER trg_zones_ad AFTER DELETE ON `zones` FOR EACH ROW
BEGIN
    INSERT INTO logs (entity, log_date, action, user, record_id, procedure_name)
    VALUES ('zones', NOW(), 'DELETE', COALESCE(@app_user, USER()), OLD.`zone_id`, @sp_actual);
END$$

-- =====================================================================
-- Complemento: historial de precios.
-- Cuando el precio de un anuncio cambia fuera de una corrida del scraper (por ejemplo con
-- sp_listing_change_price) se guarda el nuevo precio en listing_prices con scrape_run_id NULL.
-- Se ejecuta despues del trigger de logs de la misma tabla.
-- =====================================================================
DROP TRIGGER IF EXISTS trg_listings_price_au$$
CREATE TRIGGER trg_listings_price_au AFTER UPDATE ON `listings` FOR EACH ROW FOLLOWS trg_listings_au
BEGIN
    IF NEW.`price` <> OLD.`price` THEN
        INSERT INTO listing_prices (listing_id, scrape_run_id, currency_id, exchange_rate_id, price, recorded_at)
        VALUES (NEW.`listing_id`, NULL, NEW.`currency_id`, NULL, NEW.`price`, NOW());
    END IF;
END$$

DELIMITER ;