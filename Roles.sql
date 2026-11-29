USE tijuana_rentals;

-- Proyecto final. Roles y usuarios de la base de datos.
-- Se crean tres roles con permisos distintos y un usuario de prueba para cada uno:
--   rol_administrador : todos los permisos sobre tijuana_rentals.
--   rol_analista      : solo consulta tablas y vistas y ejecuta los procedimientos de lectura y reportes.
--   rol_capturista    : consulta y ejecuta los procedimientos para registrar y actualizar anuncios,
--                       pero no puede borrar ni modificar las tablas directamente.
-- Los procedimientos sp_<tabla>_delete_all solo los puede ejecutar el administrador.
-- Ejecutar despues de StoredProcedures.sql (los permisos EXECUTE se dan por procedimiento).
-- Las contrasenas son solo de prueba para la demostracion.

DROP USER IF EXISTS 'admin_rentas'@'localhost', 'analista_rentas'@'localhost', 'capturista_rentas'@'localhost';
DROP ROLE IF EXISTS 'rol_administrador', 'rol_analista', 'rol_capturista';

CREATE ROLE 'rol_administrador', 'rol_analista', 'rol_capturista';

-- Administrador
GRANT ALL PRIVILEGES ON tijuana_rentals.* TO 'rol_administrador';

-- Analista: lectura de todo y procedimientos de lectura y reportes
GRANT SELECT ON tijuana_rentals.* TO 'rol_analista';
GRANT EXECUTE ON PROCEDURE tijuana_rentals.sp_report_price_by_zone TO 'rol_analista';
GRANT EXECUTE ON PROCEDURE tijuana_rentals.sp_report_affordable_rents TO 'rol_analista';
GRANT EXECUTE ON PROCEDURE tijuana_rentals.sp_report_search_listings TO 'rol_analista';
GRANT EXECUTE ON PROCEDURE tijuana_rentals.sp_report_price_history TO 'rol_analista';
GRANT EXECUTE ON PROCEDURE tijuana_rentals.sp_report_top_amenities TO 'rol_analista';
GRANT EXECUTE ON PROCEDURE tijuana_rentals.sp_report_advertiser_share TO 'rol_analista';
GRANT EXECUTE ON PROCEDURE tijuana_rentals.sp_listings_read_all TO 'rol_analista';
GRANT EXECUTE ON PROCEDURE tijuana_rentals.sp_listings_read_one TO 'rol_analista';
GRANT EXECUTE ON PROCEDURE tijuana_rentals.sp_neighborhoods_read_all TO 'rol_analista';
GRANT EXECUTE ON PROCEDURE tijuana_rentals.sp_neighborhoods_read_one TO 'rol_analista';
GRANT EXECUTE ON PROCEDURE tijuana_rentals.sp_listing_prices_read_all TO 'rol_analista';
GRANT EXECUTE ON PROCEDURE tijuana_rentals.sp_listing_prices_read_one TO 'rol_analista';

-- Capturista: lectura y procedimientos para dar de alta y actualizar anuncios y sus catalogos
GRANT SELECT ON tijuana_rentals.* TO 'rol_capturista';
GRANT EXECUTE ON PROCEDURE tijuana_rentals.sp_listings_create TO 'rol_capturista';
GRANT EXECUTE ON PROCEDURE tijuana_rentals.sp_listings_update TO 'rol_capturista';
GRANT EXECUTE ON PROCEDURE tijuana_rentals.sp_listings_read_all TO 'rol_capturista';
GRANT EXECUTE ON PROCEDURE tijuana_rentals.sp_listings_read_one TO 'rol_capturista';
GRANT EXECUTE ON PROCEDURE tijuana_rentals.sp_listing_change_price TO 'rol_capturista';
GRANT EXECUTE ON PROCEDURE tijuana_rentals.sp_listing_withdraw TO 'rol_capturista';
GRANT EXECUTE ON PROCEDURE tijuana_rentals.sp_listing_amenities_create TO 'rol_capturista';
GRANT EXECUTE ON PROCEDURE tijuana_rentals.sp_listing_amenities_update TO 'rol_capturista';
GRANT EXECUTE ON PROCEDURE tijuana_rentals.sp_listing_amenities_delete_one TO 'rol_capturista';
GRANT EXECUTE ON PROCEDURE tijuana_rentals.sp_neighborhoods_create TO 'rol_capturista';
GRANT EXECUTE ON PROCEDURE tijuana_rentals.sp_neighborhoods_update TO 'rol_capturista';
GRANT EXECUTE ON PROCEDURE tijuana_rentals.sp_advertisers_create TO 'rol_capturista';
GRANT EXECUTE ON PROCEDURE tijuana_rentals.sp_advertisers_update TO 'rol_capturista';
GRANT EXECUTE ON PROCEDURE tijuana_rentals.sp_amenities_create TO 'rol_capturista';

-- Usuarios de prueba, uno por rol
CREATE USER 'admin_rentas'@'localhost' IDENTIFIED BY 'Admin_2026';
CREATE USER 'analista_rentas'@'localhost' IDENTIFIED BY 'Analista_2026';
CREATE USER 'capturista_rentas'@'localhost' IDENTIFIED BY 'Capturista_2026';

GRANT 'rol_administrador' TO 'admin_rentas'@'localhost';
GRANT 'rol_analista' TO 'analista_rentas'@'localhost';
GRANT 'rol_capturista' TO 'capturista_rentas'@'localhost';

-- Sin esto el usuario entra sin ningun rol activo
SET DEFAULT ROLE 'rol_administrador' TO 'admin_rentas'@'localhost';
SET DEFAULT ROLE 'rol_analista' TO 'analista_rentas'@'localhost';
SET DEFAULT ROLE 'rol_capturista' TO 'capturista_rentas'@'localhost';

-- Pruebas (entrar con cada usuario: mysql -u analista_rentas -p --port=3307):
-- SHOW GRANTS FOR 'analista_rentas'@'localhost' USING 'rol_analista';
-- CALL sp_report_affordable_rents(1.5);                       -- analista: si puede
-- INSERT INTO currencies (currency_code, currency_name) VALUES ('EUR', 'Euro');  -- analista: ERROR 1142
-- CALL sp_listing_change_price(1, 25000);                     -- capturista: si puede
-- DELETE FROM listings WHERE listing_id = 1;                  -- capturista: ERROR 1142
