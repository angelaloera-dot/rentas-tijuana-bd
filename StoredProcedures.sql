USE tijuana_rentals;

-- Proyecto final. Stored procedures CRUD para cada entidad de la BD.
-- Por cada tabla se crean seis procedimientos:
--   sp_<tabla>_create      : inserta un registro; las columnas con valor por defecto aceptan NULL.
--   sp_<tabla>_update      : actualiza un registro por llave primaria; un parametro NULL conserva el valor actual.
--   sp_<tabla>_read_all    : consulta todos los registros.
--   sp_<tabla>_read_one    : consulta un registro por llave primaria.
--   sp_<tabla>_delete_one  : elimina un registro por llave primaria.
--   sp_<tabla>_delete_all  : elimina todos los registros de la tabla.
-- update, read_one y delete_one validan que el registro exista y usan SIGNAL SQLSTATE '45000' si no existe.
-- create, update, delete_one y delete_all guardan su nombre en @sp_actual y el trigger de la tabla
-- lo anota en procedure_name de logs. Las consultas (read_all y read_one) no se registran.
-- Las operaciones de escritura se ejecutan en una transaccion; ante un error se hace ROLLBACK
-- y el error original se propaga con RESIGNAL.
-- delete_all usa DELETE (no TRUNCATE) para que los triggers registren cada registro en logs. Si otra
-- tabla tiene registros que apuntan a esta, MySQL lo impide por la llave foranea: primero hay que
-- vaciar las tablas hijas.

DELIMITER $$

-- ===================== advertiser_types =====================
DROP PROCEDURE IF EXISTS sp_advertiser_types_create$$
CREATE PROCEDURE sp_advertiser_types_create(
    IN p_type_name varchar(50)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_advertiser_types_create';
    START TRANSACTION;
    INSERT INTO `advertiser_types` (`type_name`)
    VALUES (p_type_name);
    COMMIT;
    SET @sp_actual = NULL;
    SELECT LAST_INSERT_ID() AS `advertiser_type_id`;
END$$

DROP PROCEDURE IF EXISTS sp_advertiser_types_update$$
CREATE PROCEDURE sp_advertiser_types_update(
    IN p_advertiser_type_id smallint unsigned,
    IN p_type_name varchar(50)
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `advertiser_types` WHERE `advertiser_type_id` = p_advertiser_type_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en advertiser_types';
    END IF;
    SET @sp_actual = 'sp_advertiser_types_update';
    START TRANSACTION;
    UPDATE `advertiser_types`
    SET `type_name` = COALESCE(p_type_name, `type_name`)
    WHERE `advertiser_type_id` = p_advertiser_type_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_actualizadas;
END$$

DROP PROCEDURE IF EXISTS sp_advertiser_types_read_all$$
CREATE PROCEDURE sp_advertiser_types_read_all()
BEGIN
    SELECT * FROM `advertiser_types`
    ORDER BY `advertiser_type_id`;
END$$

DROP PROCEDURE IF EXISTS sp_advertiser_types_read_one$$
CREATE PROCEDURE sp_advertiser_types_read_one(
    IN p_advertiser_type_id smallint unsigned
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM `advertiser_types` WHERE `advertiser_type_id` = p_advertiser_type_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en advertiser_types';
    END IF;
    SELECT * FROM `advertiser_types`
    WHERE `advertiser_type_id` = p_advertiser_type_id;
END$$

DROP PROCEDURE IF EXISTS sp_advertiser_types_delete_one$$
CREATE PROCEDURE sp_advertiser_types_delete_one(
    IN p_advertiser_type_id smallint unsigned
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `advertiser_types` WHERE `advertiser_type_id` = p_advertiser_type_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en advertiser_types';
    END IF;
    SET @sp_actual = 'sp_advertiser_types_delete_one';
    START TRANSACTION;
    DELETE FROM `advertiser_types` WHERE `advertiser_type_id` = p_advertiser_type_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

DROP PROCEDURE IF EXISTS sp_advertiser_types_delete_all$$
CREATE PROCEDURE sp_advertiser_types_delete_all()
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_advertiser_types_delete_all';
    START TRANSACTION;
    DELETE FROM `advertiser_types`;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

-- ===================== advertisers =====================
DROP PROCEDURE IF EXISTS sp_advertisers_create$$
CREATE PROCEDURE sp_advertisers_create(
    IN p_advertiser_type_id smallint unsigned,
    IN p_advertiser_name varchar(150)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_advertisers_create';
    START TRANSACTION;
    INSERT INTO `advertisers` (`advertiser_type_id`, `advertiser_name`)
    VALUES (p_advertiser_type_id, p_advertiser_name);
    COMMIT;
    SET @sp_actual = NULL;
    SELECT LAST_INSERT_ID() AS `advertiser_id`;
END$$

DROP PROCEDURE IF EXISTS sp_advertisers_update$$
CREATE PROCEDURE sp_advertisers_update(
    IN p_advertiser_id int unsigned,
    IN p_advertiser_type_id smallint unsigned,
    IN p_advertiser_name varchar(150)
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `advertisers` WHERE `advertiser_id` = p_advertiser_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en advertisers';
    END IF;
    SET @sp_actual = 'sp_advertisers_update';
    START TRANSACTION;
    UPDATE `advertisers`
    SET `advertiser_type_id` = COALESCE(p_advertiser_type_id, `advertiser_type_id`),
        `advertiser_name` = COALESCE(p_advertiser_name, `advertiser_name`)
    WHERE `advertiser_id` = p_advertiser_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_actualizadas;
END$$

DROP PROCEDURE IF EXISTS sp_advertisers_read_all$$
CREATE PROCEDURE sp_advertisers_read_all()
BEGIN
    SELECT * FROM `advertisers`
    ORDER BY `advertiser_id`;
END$$

DROP PROCEDURE IF EXISTS sp_advertisers_read_one$$
CREATE PROCEDURE sp_advertisers_read_one(
    IN p_advertiser_id int unsigned
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM `advertisers` WHERE `advertiser_id` = p_advertiser_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en advertisers';
    END IF;
    SELECT * FROM `advertisers`
    WHERE `advertiser_id` = p_advertiser_id;
END$$

DROP PROCEDURE IF EXISTS sp_advertisers_delete_one$$
CREATE PROCEDURE sp_advertisers_delete_one(
    IN p_advertiser_id int unsigned
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `advertisers` WHERE `advertiser_id` = p_advertiser_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en advertisers';
    END IF;
    SET @sp_actual = 'sp_advertisers_delete_one';
    START TRANSACTION;
    DELETE FROM `advertisers` WHERE `advertiser_id` = p_advertiser_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

DROP PROCEDURE IF EXISTS sp_advertisers_delete_all$$
CREATE PROCEDURE sp_advertisers_delete_all()
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_advertisers_delete_all';
    START TRANSACTION;
    DELETE FROM `advertisers`;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

-- ===================== amenities =====================
DROP PROCEDURE IF EXISTS sp_amenities_create$$
CREATE PROCEDURE sp_amenities_create(
    IN p_amenity_category_id smallint unsigned,
    IN p_amenity_name varchar(100)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_amenities_create';
    START TRANSACTION;
    INSERT INTO `amenities` (`amenity_category_id`, `amenity_name`)
    VALUES (p_amenity_category_id, p_amenity_name);
    COMMIT;
    SET @sp_actual = NULL;
    SELECT LAST_INSERT_ID() AS `amenity_id`;
END$$

DROP PROCEDURE IF EXISTS sp_amenities_update$$
CREATE PROCEDURE sp_amenities_update(
    IN p_amenity_id smallint unsigned,
    IN p_amenity_category_id smallint unsigned,
    IN p_amenity_name varchar(100)
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `amenities` WHERE `amenity_id` = p_amenity_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en amenities';
    END IF;
    SET @sp_actual = 'sp_amenities_update';
    START TRANSACTION;
    UPDATE `amenities`
    SET `amenity_category_id` = COALESCE(p_amenity_category_id, `amenity_category_id`),
        `amenity_name` = COALESCE(p_amenity_name, `amenity_name`)
    WHERE `amenity_id` = p_amenity_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_actualizadas;
END$$

DROP PROCEDURE IF EXISTS sp_amenities_read_all$$
CREATE PROCEDURE sp_amenities_read_all()
BEGIN
    SELECT * FROM `amenities`
    ORDER BY `amenity_id`;
END$$

DROP PROCEDURE IF EXISTS sp_amenities_read_one$$
CREATE PROCEDURE sp_amenities_read_one(
    IN p_amenity_id smallint unsigned
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM `amenities` WHERE `amenity_id` = p_amenity_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en amenities';
    END IF;
    SELECT * FROM `amenities`
    WHERE `amenity_id` = p_amenity_id;
END$$

DROP PROCEDURE IF EXISTS sp_amenities_delete_one$$
CREATE PROCEDURE sp_amenities_delete_one(
    IN p_amenity_id smallint unsigned
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `amenities` WHERE `amenity_id` = p_amenity_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en amenities';
    END IF;
    SET @sp_actual = 'sp_amenities_delete_one';
    START TRANSACTION;
    DELETE FROM `amenities` WHERE `amenity_id` = p_amenity_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

DROP PROCEDURE IF EXISTS sp_amenities_delete_all$$
CREATE PROCEDURE sp_amenities_delete_all()
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_amenities_delete_all';
    START TRANSACTION;
    DELETE FROM `amenities`;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

-- ===================== amenity_categories =====================
DROP PROCEDURE IF EXISTS sp_amenity_categories_create$$
CREATE PROCEDURE sp_amenity_categories_create(
    IN p_category_name varchar(50)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_amenity_categories_create';
    START TRANSACTION;
    INSERT INTO `amenity_categories` (`category_name`)
    VALUES (p_category_name);
    COMMIT;
    SET @sp_actual = NULL;
    SELECT LAST_INSERT_ID() AS `amenity_category_id`;
END$$

DROP PROCEDURE IF EXISTS sp_amenity_categories_update$$
CREATE PROCEDURE sp_amenity_categories_update(
    IN p_amenity_category_id smallint unsigned,
    IN p_category_name varchar(50)
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `amenity_categories` WHERE `amenity_category_id` = p_amenity_category_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en amenity_categories';
    END IF;
    SET @sp_actual = 'sp_amenity_categories_update';
    START TRANSACTION;
    UPDATE `amenity_categories`
    SET `category_name` = COALESCE(p_category_name, `category_name`)
    WHERE `amenity_category_id` = p_amenity_category_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_actualizadas;
END$$

DROP PROCEDURE IF EXISTS sp_amenity_categories_read_all$$
CREATE PROCEDURE sp_amenity_categories_read_all()
BEGIN
    SELECT * FROM `amenity_categories`
    ORDER BY `amenity_category_id`;
END$$

DROP PROCEDURE IF EXISTS sp_amenity_categories_read_one$$
CREATE PROCEDURE sp_amenity_categories_read_one(
    IN p_amenity_category_id smallint unsigned
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM `amenity_categories` WHERE `amenity_category_id` = p_amenity_category_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en amenity_categories';
    END IF;
    SELECT * FROM `amenity_categories`
    WHERE `amenity_category_id` = p_amenity_category_id;
END$$

DROP PROCEDURE IF EXISTS sp_amenity_categories_delete_one$$
CREATE PROCEDURE sp_amenity_categories_delete_one(
    IN p_amenity_category_id smallint unsigned
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `amenity_categories` WHERE `amenity_category_id` = p_amenity_category_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en amenity_categories';
    END IF;
    SET @sp_actual = 'sp_amenity_categories_delete_one';
    START TRANSACTION;
    DELETE FROM `amenity_categories` WHERE `amenity_category_id` = p_amenity_category_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

DROP PROCEDURE IF EXISTS sp_amenity_categories_delete_all$$
CREATE PROCEDURE sp_amenity_categories_delete_all()
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_amenity_categories_delete_all';
    START TRANSACTION;
    DELETE FROM `amenity_categories`;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

-- ===================== app_users =====================
DROP PROCEDURE IF EXISTS sp_app_users_create$$
CREATE PROCEDURE sp_app_users_create(
    IN p_role_id smallint unsigned,
    IN p_username varchar(50),
    IN p_full_name varchar(150),
    IN p_is_active tinyint(1)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_app_users_create';
    START TRANSACTION;
    INSERT INTO `app_users` (`role_id`, `username`, `full_name`, `is_active`)
    VALUES (p_role_id, p_username, p_full_name, COALESCE(p_is_active, '1'));
    COMMIT;
    SET @sp_actual = NULL;
    SELECT LAST_INSERT_ID() AS `app_user_id`;
END$$

DROP PROCEDURE IF EXISTS sp_app_users_update$$
CREATE PROCEDURE sp_app_users_update(
    IN p_app_user_id int unsigned,
    IN p_role_id smallint unsigned,
    IN p_username varchar(50),
    IN p_full_name varchar(150),
    IN p_is_active tinyint(1)
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `app_users` WHERE `app_user_id` = p_app_user_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en app_users';
    END IF;
    SET @sp_actual = 'sp_app_users_update';
    START TRANSACTION;
    UPDATE `app_users`
    SET `role_id` = COALESCE(p_role_id, `role_id`),
        `username` = COALESCE(p_username, `username`),
        `full_name` = COALESCE(p_full_name, `full_name`),
        `is_active` = COALESCE(p_is_active, `is_active`)
    WHERE `app_user_id` = p_app_user_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_actualizadas;
END$$

DROP PROCEDURE IF EXISTS sp_app_users_read_all$$
CREATE PROCEDURE sp_app_users_read_all()
BEGIN
    SELECT * FROM `app_users`
    ORDER BY `app_user_id`;
END$$

DROP PROCEDURE IF EXISTS sp_app_users_read_one$$
CREATE PROCEDURE sp_app_users_read_one(
    IN p_app_user_id int unsigned
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM `app_users` WHERE `app_user_id` = p_app_user_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en app_users';
    END IF;
    SELECT * FROM `app_users`
    WHERE `app_user_id` = p_app_user_id;
END$$

DROP PROCEDURE IF EXISTS sp_app_users_delete_one$$
CREATE PROCEDURE sp_app_users_delete_one(
    IN p_app_user_id int unsigned
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `app_users` WHERE `app_user_id` = p_app_user_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en app_users';
    END IF;
    SET @sp_actual = 'sp_app_users_delete_one';
    START TRANSACTION;
    DELETE FROM `app_users` WHERE `app_user_id` = p_app_user_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

DROP PROCEDURE IF EXISTS sp_app_users_delete_all$$
CREATE PROCEDURE sp_app_users_delete_all()
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_app_users_delete_all';
    START TRANSACTION;
    DELETE FROM `app_users`;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

-- ===================== currencies =====================
DROP PROCEDURE IF EXISTS sp_currencies_create$$
CREATE PROCEDURE sp_currencies_create(
    IN p_currency_code char(3),
    IN p_currency_name varchar(50)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_currencies_create';
    START TRANSACTION;
    INSERT INTO `currencies` (`currency_code`, `currency_name`)
    VALUES (p_currency_code, p_currency_name);
    COMMIT;
    SET @sp_actual = NULL;
    SELECT LAST_INSERT_ID() AS `currency_id`;
END$$

DROP PROCEDURE IF EXISTS sp_currencies_update$$
CREATE PROCEDURE sp_currencies_update(
    IN p_currency_id smallint unsigned,
    IN p_currency_code char(3),
    IN p_currency_name varchar(50)
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `currencies` WHERE `currency_id` = p_currency_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en currencies';
    END IF;
    SET @sp_actual = 'sp_currencies_update';
    START TRANSACTION;
    UPDATE `currencies`
    SET `currency_code` = COALESCE(p_currency_code, `currency_code`),
        `currency_name` = COALESCE(p_currency_name, `currency_name`)
    WHERE `currency_id` = p_currency_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_actualizadas;
END$$

DROP PROCEDURE IF EXISTS sp_currencies_read_all$$
CREATE PROCEDURE sp_currencies_read_all()
BEGIN
    SELECT * FROM `currencies`
    ORDER BY `currency_id`;
END$$

DROP PROCEDURE IF EXISTS sp_currencies_read_one$$
CREATE PROCEDURE sp_currencies_read_one(
    IN p_currency_id smallint unsigned
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM `currencies` WHERE `currency_id` = p_currency_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en currencies';
    END IF;
    SELECT * FROM `currencies`
    WHERE `currency_id` = p_currency_id;
END$$

DROP PROCEDURE IF EXISTS sp_currencies_delete_one$$
CREATE PROCEDURE sp_currencies_delete_one(
    IN p_currency_id smallint unsigned
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `currencies` WHERE `currency_id` = p_currency_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en currencies';
    END IF;
    SET @sp_actual = 'sp_currencies_delete_one';
    START TRANSACTION;
    DELETE FROM `currencies` WHERE `currency_id` = p_currency_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

DROP PROCEDURE IF EXISTS sp_currencies_delete_all$$
CREATE PROCEDURE sp_currencies_delete_all()
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_currencies_delete_all';
    START TRANSACTION;
    DELETE FROM `currencies`;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

-- ===================== exchange_rates =====================
DROP PROCEDURE IF EXISTS sp_exchange_rates_create$$
CREATE PROCEDURE sp_exchange_rates_create(
    IN p_currency_id smallint unsigned,
    IN p_rate_date date,
    IN p_mxn_value decimal(10,4),
    IN p_series_code varchar(20)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_exchange_rates_create';
    START TRANSACTION;
    INSERT INTO `exchange_rates` (`currency_id`, `rate_date`, `mxn_value`, `series_code`)
    VALUES (p_currency_id, p_rate_date, p_mxn_value, COALESCE(p_series_code, 'SF43718'));
    COMMIT;
    SET @sp_actual = NULL;
    SELECT LAST_INSERT_ID() AS `exchange_rate_id`;
END$$

DROP PROCEDURE IF EXISTS sp_exchange_rates_update$$
CREATE PROCEDURE sp_exchange_rates_update(
    IN p_exchange_rate_id int unsigned,
    IN p_currency_id smallint unsigned,
    IN p_rate_date date,
    IN p_mxn_value decimal(10,4),
    IN p_series_code varchar(20)
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `exchange_rates` WHERE `exchange_rate_id` = p_exchange_rate_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en exchange_rates';
    END IF;
    SET @sp_actual = 'sp_exchange_rates_update';
    START TRANSACTION;
    UPDATE `exchange_rates`
    SET `currency_id` = COALESCE(p_currency_id, `currency_id`),
        `rate_date` = COALESCE(p_rate_date, `rate_date`),
        `mxn_value` = COALESCE(p_mxn_value, `mxn_value`),
        `series_code` = COALESCE(p_series_code, `series_code`)
    WHERE `exchange_rate_id` = p_exchange_rate_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_actualizadas;
END$$

DROP PROCEDURE IF EXISTS sp_exchange_rates_read_all$$
CREATE PROCEDURE sp_exchange_rates_read_all()
BEGIN
    SELECT * FROM `exchange_rates`
    ORDER BY `exchange_rate_id`;
END$$

DROP PROCEDURE IF EXISTS sp_exchange_rates_read_one$$
CREATE PROCEDURE sp_exchange_rates_read_one(
    IN p_exchange_rate_id int unsigned
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM `exchange_rates` WHERE `exchange_rate_id` = p_exchange_rate_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en exchange_rates';
    END IF;
    SELECT * FROM `exchange_rates`
    WHERE `exchange_rate_id` = p_exchange_rate_id;
END$$

DROP PROCEDURE IF EXISTS sp_exchange_rates_delete_one$$
CREATE PROCEDURE sp_exchange_rates_delete_one(
    IN p_exchange_rate_id int unsigned
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `exchange_rates` WHERE `exchange_rate_id` = p_exchange_rate_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en exchange_rates';
    END IF;
    SET @sp_actual = 'sp_exchange_rates_delete_one';
    START TRANSACTION;
    DELETE FROM `exchange_rates` WHERE `exchange_rate_id` = p_exchange_rate_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

DROP PROCEDURE IF EXISTS sp_exchange_rates_delete_all$$
CREATE PROCEDURE sp_exchange_rates_delete_all()
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_exchange_rates_delete_all';
    START TRANSACTION;
    DELETE FROM `exchange_rates`;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

-- ===================== listing_amenities =====================
DROP PROCEDURE IF EXISTS sp_listing_amenities_create$$
CREATE PROCEDURE sp_listing_amenities_create(
    IN p_listing_id int unsigned,
    IN p_amenity_id smallint unsigned
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_listing_amenities_create';
    START TRANSACTION;
    INSERT INTO `listing_amenities` (`listing_id`, `amenity_id`)
    VALUES (p_listing_id, p_amenity_id);
    COMMIT;
    SET @sp_actual = NULL;
    SELECT * FROM `listing_amenities` WHERE `listing_id` = p_listing_id AND `amenity_id` = p_amenity_id;
END$$

DROP PROCEDURE IF EXISTS sp_listing_amenities_update$$
CREATE PROCEDURE sp_listing_amenities_update(
    IN p_listing_id int unsigned,
    IN p_amenity_id smallint unsigned,
    IN p_new_listing_id int unsigned,
    IN p_new_amenity_id smallint unsigned
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `listing_amenities` WHERE `listing_id` = p_listing_id AND `amenity_id` = p_amenity_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en listing_amenities';
    END IF;
    SET @sp_actual = 'sp_listing_amenities_update';
    START TRANSACTION;
    UPDATE `listing_amenities`
    SET `listing_id` = COALESCE(p_new_listing_id, `listing_id`),
        `amenity_id` = COALESCE(p_new_amenity_id, `amenity_id`)
    WHERE `listing_id` = p_listing_id AND `amenity_id` = p_amenity_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_actualizadas;
END$$

DROP PROCEDURE IF EXISTS sp_listing_amenities_read_all$$
CREATE PROCEDURE sp_listing_amenities_read_all()
BEGIN
    SELECT * FROM `listing_amenities`
    ORDER BY `listing_id`, `amenity_id`;
END$$

DROP PROCEDURE IF EXISTS sp_listing_amenities_read_one$$
CREATE PROCEDURE sp_listing_amenities_read_one(
    IN p_listing_id int unsigned,
    IN p_amenity_id smallint unsigned
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM `listing_amenities` WHERE `listing_id` = p_listing_id AND `amenity_id` = p_amenity_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en listing_amenities';
    END IF;
    SELECT * FROM `listing_amenities`
    WHERE `listing_id` = p_listing_id AND `amenity_id` = p_amenity_id;
END$$

DROP PROCEDURE IF EXISTS sp_listing_amenities_delete_one$$
CREATE PROCEDURE sp_listing_amenities_delete_one(
    IN p_listing_id int unsigned,
    IN p_amenity_id smallint unsigned
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `listing_amenities` WHERE `listing_id` = p_listing_id AND `amenity_id` = p_amenity_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en listing_amenities';
    END IF;
    SET @sp_actual = 'sp_listing_amenities_delete_one';
    START TRANSACTION;
    DELETE FROM `listing_amenities` WHERE `listing_id` = p_listing_id AND `amenity_id` = p_amenity_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

DROP PROCEDURE IF EXISTS sp_listing_amenities_delete_all$$
CREATE PROCEDURE sp_listing_amenities_delete_all()
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_listing_amenities_delete_all';
    START TRANSACTION;
    DELETE FROM `listing_amenities`;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

-- ===================== listing_prices =====================
DROP PROCEDURE IF EXISTS sp_listing_prices_create$$
CREATE PROCEDURE sp_listing_prices_create(
    IN p_listing_id int unsigned,
    IN p_scrape_run_id int unsigned,
    IN p_currency_id smallint unsigned,
    IN p_exchange_rate_id int unsigned,
    IN p_price decimal(14,2),
    IN p_recorded_at datetime
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_listing_prices_create';
    START TRANSACTION;
    INSERT INTO `listing_prices` (`listing_id`, `scrape_run_id`, `currency_id`, `exchange_rate_id`, `price`, `recorded_at`)
    VALUES (p_listing_id, p_scrape_run_id, p_currency_id, p_exchange_rate_id, p_price, p_recorded_at);
    COMMIT;
    SET @sp_actual = NULL;
    SELECT LAST_INSERT_ID() AS `listing_price_id`;
END$$

DROP PROCEDURE IF EXISTS sp_listing_prices_update$$
CREATE PROCEDURE sp_listing_prices_update(
    IN p_listing_price_id bigint unsigned,
    IN p_listing_id int unsigned,
    IN p_scrape_run_id int unsigned,
    IN p_currency_id smallint unsigned,
    IN p_exchange_rate_id int unsigned,
    IN p_price decimal(14,2),
    IN p_recorded_at datetime
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `listing_prices` WHERE `listing_price_id` = p_listing_price_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en listing_prices';
    END IF;
    SET @sp_actual = 'sp_listing_prices_update';
    START TRANSACTION;
    UPDATE `listing_prices`
    SET `listing_id` = COALESCE(p_listing_id, `listing_id`),
        `scrape_run_id` = COALESCE(p_scrape_run_id, `scrape_run_id`),
        `currency_id` = COALESCE(p_currency_id, `currency_id`),
        `exchange_rate_id` = COALESCE(p_exchange_rate_id, `exchange_rate_id`),
        `price` = COALESCE(p_price, `price`),
        `recorded_at` = COALESCE(p_recorded_at, `recorded_at`)
    WHERE `listing_price_id` = p_listing_price_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_actualizadas;
END$$

DROP PROCEDURE IF EXISTS sp_listing_prices_read_all$$
CREATE PROCEDURE sp_listing_prices_read_all()
BEGIN
    SELECT * FROM `listing_prices`
    ORDER BY `listing_price_id`;
END$$

DROP PROCEDURE IF EXISTS sp_listing_prices_read_one$$
CREATE PROCEDURE sp_listing_prices_read_one(
    IN p_listing_price_id bigint unsigned
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM `listing_prices` WHERE `listing_price_id` = p_listing_price_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en listing_prices';
    END IF;
    SELECT * FROM `listing_prices`
    WHERE `listing_price_id` = p_listing_price_id;
END$$

DROP PROCEDURE IF EXISTS sp_listing_prices_delete_one$$
CREATE PROCEDURE sp_listing_prices_delete_one(
    IN p_listing_price_id bigint unsigned
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `listing_prices` WHERE `listing_price_id` = p_listing_price_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en listing_prices';
    END IF;
    SET @sp_actual = 'sp_listing_prices_delete_one';
    START TRANSACTION;
    DELETE FROM `listing_prices` WHERE `listing_price_id` = p_listing_price_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

DROP PROCEDURE IF EXISTS sp_listing_prices_delete_all$$
CREATE PROCEDURE sp_listing_prices_delete_all()
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_listing_prices_delete_all';
    START TRANSACTION;
    DELETE FROM `listing_prices`;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

-- ===================== listings =====================
DROP PROCEDURE IF EXISTS sp_listings_create$$
CREATE PROCEDURE sp_listings_create(
    IN p_source_id smallint unsigned,
    IN p_operation_type_id smallint unsigned,
    IN p_property_type_id smallint unsigned,
    IN p_neighborhood_id int unsigned,
    IN p_advertiser_id int unsigned,
    IN p_currency_id smallint unsigned,
    IN p_source_listing_id varchar(60),
    IN p_url varchar(255),
    IN p_price decimal(14,2),
    IN p_bedrooms tinyint unsigned,
    IN p_bathrooms decimal(3,1),
    IN p_area_m2 decimal(10,2),
    IN p_is_furnished tinyint(1),
    IN p_photo_count smallint unsigned,
    IN p_mentions_usd tinyint(1),
    IN p_advertised_usd_price decimal(14,2),
    IN p_published_date date,
    IN p_description text,
    IN p_status enum('activo','retirado'),
    IN p_first_seen_at datetime,
    IN p_last_seen_at datetime
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_listings_create';
    START TRANSACTION;
    INSERT INTO `listings` (`source_id`, `operation_type_id`, `property_type_id`, `neighborhood_id`, `advertiser_id`, `currency_id`, `source_listing_id`, `url`, `price`, `bedrooms`, `bathrooms`, `area_m2`, `is_furnished`, `photo_count`, `mentions_usd`, `advertised_usd_price`, `published_date`, `description`, `status`, `first_seen_at`, `last_seen_at`)
    VALUES (p_source_id, p_operation_type_id, p_property_type_id, p_neighborhood_id, p_advertiser_id, p_currency_id, p_source_listing_id, p_url, p_price, p_bedrooms, p_bathrooms, p_area_m2, p_is_furnished, p_photo_count, COALESCE(p_mentions_usd, '0'), p_advertised_usd_price, p_published_date, p_description, COALESCE(p_status, 'activo'), p_first_seen_at, p_last_seen_at);
    COMMIT;
    SET @sp_actual = NULL;
    SELECT LAST_INSERT_ID() AS `listing_id`;
END$$

DROP PROCEDURE IF EXISTS sp_listings_update$$
CREATE PROCEDURE sp_listings_update(
    IN p_listing_id int unsigned,
    IN p_source_id smallint unsigned,
    IN p_operation_type_id smallint unsigned,
    IN p_property_type_id smallint unsigned,
    IN p_neighborhood_id int unsigned,
    IN p_advertiser_id int unsigned,
    IN p_currency_id smallint unsigned,
    IN p_source_listing_id varchar(60),
    IN p_url varchar(255),
    IN p_price decimal(14,2),
    IN p_bedrooms tinyint unsigned,
    IN p_bathrooms decimal(3,1),
    IN p_area_m2 decimal(10,2),
    IN p_is_furnished tinyint(1),
    IN p_photo_count smallint unsigned,
    IN p_mentions_usd tinyint(1),
    IN p_advertised_usd_price decimal(14,2),
    IN p_published_date date,
    IN p_description text,
    IN p_status enum('activo','retirado'),
    IN p_first_seen_at datetime,
    IN p_last_seen_at datetime
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `listings` WHERE `listing_id` = p_listing_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en listings';
    END IF;
    SET @sp_actual = 'sp_listings_update';
    START TRANSACTION;
    UPDATE `listings`
    SET `source_id` = COALESCE(p_source_id, `source_id`),
        `operation_type_id` = COALESCE(p_operation_type_id, `operation_type_id`),
        `property_type_id` = COALESCE(p_property_type_id, `property_type_id`),
        `neighborhood_id` = COALESCE(p_neighborhood_id, `neighborhood_id`),
        `advertiser_id` = COALESCE(p_advertiser_id, `advertiser_id`),
        `currency_id` = COALESCE(p_currency_id, `currency_id`),
        `source_listing_id` = COALESCE(p_source_listing_id, `source_listing_id`),
        `url` = COALESCE(p_url, `url`),
        `price` = COALESCE(p_price, `price`),
        `bedrooms` = COALESCE(p_bedrooms, `bedrooms`),
        `bathrooms` = COALESCE(p_bathrooms, `bathrooms`),
        `area_m2` = COALESCE(p_area_m2, `area_m2`),
        `is_furnished` = COALESCE(p_is_furnished, `is_furnished`),
        `photo_count` = COALESCE(p_photo_count, `photo_count`),
        `mentions_usd` = COALESCE(p_mentions_usd, `mentions_usd`),
        `advertised_usd_price` = COALESCE(p_advertised_usd_price, `advertised_usd_price`),
        `published_date` = COALESCE(p_published_date, `published_date`),
        `description` = COALESCE(p_description, `description`),
        `status` = COALESCE(p_status, `status`),
        `first_seen_at` = COALESCE(p_first_seen_at, `first_seen_at`),
        `last_seen_at` = COALESCE(p_last_seen_at, `last_seen_at`)
    WHERE `listing_id` = p_listing_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_actualizadas;
END$$

DROP PROCEDURE IF EXISTS sp_listings_read_all$$
CREATE PROCEDURE sp_listings_read_all()
BEGIN
    SELECT * FROM `listings`
    ORDER BY `listing_id`;
END$$

DROP PROCEDURE IF EXISTS sp_listings_read_one$$
CREATE PROCEDURE sp_listings_read_one(
    IN p_listing_id int unsigned
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM `listings` WHERE `listing_id` = p_listing_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en listings';
    END IF;
    SELECT * FROM `listings`
    WHERE `listing_id` = p_listing_id;
END$$

DROP PROCEDURE IF EXISTS sp_listings_delete_one$$
CREATE PROCEDURE sp_listings_delete_one(
    IN p_listing_id int unsigned
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `listings` WHERE `listing_id` = p_listing_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en listings';
    END IF;
    SET @sp_actual = 'sp_listings_delete_one';
    START TRANSACTION;
    DELETE FROM `listings` WHERE `listing_id` = p_listing_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

DROP PROCEDURE IF EXISTS sp_listings_delete_all$$
CREATE PROCEDURE sp_listings_delete_all()
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_listings_delete_all';
    START TRANSACTION;
    DELETE FROM `listings`;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

-- ===================== minimum_wages =====================
DROP PROCEDURE IF EXISTS sp_minimum_wages_create$$
CREATE PROCEDURE sp_minimum_wages_create(
    IN p_wage_zone_id smallint unsigned,
    IN p_wage_year smallint unsigned,
    IN p_daily_amount decimal(8,2),
    IN p_legal_source varchar(100)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_minimum_wages_create';
    START TRANSACTION;
    INSERT INTO `minimum_wages` (`wage_zone_id`, `wage_year`, `daily_amount`, `legal_source`)
    VALUES (p_wage_zone_id, p_wage_year, p_daily_amount, p_legal_source);
    COMMIT;
    SET @sp_actual = NULL;
    SELECT LAST_INSERT_ID() AS `minimum_wage_id`;
END$$

DROP PROCEDURE IF EXISTS sp_minimum_wages_update$$
CREATE PROCEDURE sp_minimum_wages_update(
    IN p_minimum_wage_id int unsigned,
    IN p_wage_zone_id smallint unsigned,
    IN p_wage_year smallint unsigned,
    IN p_daily_amount decimal(8,2),
    IN p_legal_source varchar(100)
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `minimum_wages` WHERE `minimum_wage_id` = p_minimum_wage_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en minimum_wages';
    END IF;
    SET @sp_actual = 'sp_minimum_wages_update';
    START TRANSACTION;
    UPDATE `minimum_wages`
    SET `wage_zone_id` = COALESCE(p_wage_zone_id, `wage_zone_id`),
        `wage_year` = COALESCE(p_wage_year, `wage_year`),
        `daily_amount` = COALESCE(p_daily_amount, `daily_amount`),
        `legal_source` = COALESCE(p_legal_source, `legal_source`)
    WHERE `minimum_wage_id` = p_minimum_wage_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_actualizadas;
END$$

DROP PROCEDURE IF EXISTS sp_minimum_wages_read_all$$
CREATE PROCEDURE sp_minimum_wages_read_all()
BEGIN
    SELECT * FROM `minimum_wages`
    ORDER BY `minimum_wage_id`;
END$$

DROP PROCEDURE IF EXISTS sp_minimum_wages_read_one$$
CREATE PROCEDURE sp_minimum_wages_read_one(
    IN p_minimum_wage_id int unsigned
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM `minimum_wages` WHERE `minimum_wage_id` = p_minimum_wage_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en minimum_wages';
    END IF;
    SELECT * FROM `minimum_wages`
    WHERE `minimum_wage_id` = p_minimum_wage_id;
END$$

DROP PROCEDURE IF EXISTS sp_minimum_wages_delete_one$$
CREATE PROCEDURE sp_minimum_wages_delete_one(
    IN p_minimum_wage_id int unsigned
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `minimum_wages` WHERE `minimum_wage_id` = p_minimum_wage_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en minimum_wages';
    END IF;
    SET @sp_actual = 'sp_minimum_wages_delete_one';
    START TRANSACTION;
    DELETE FROM `minimum_wages` WHERE `minimum_wage_id` = p_minimum_wage_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

DROP PROCEDURE IF EXISTS sp_minimum_wages_delete_all$$
CREATE PROCEDURE sp_minimum_wages_delete_all()
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_minimum_wages_delete_all';
    START TRANSACTION;
    DELETE FROM `minimum_wages`;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

-- ===================== municipalities =====================
DROP PROCEDURE IF EXISTS sp_municipalities_create$$
CREATE PROCEDURE sp_municipalities_create(
    IN p_municipality_name varchar(100),
    IN p_state_name varchar(100)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_municipalities_create';
    START TRANSACTION;
    INSERT INTO `municipalities` (`municipality_name`, `state_name`)
    VALUES (p_municipality_name, COALESCE(p_state_name, 'Baja California'));
    COMMIT;
    SET @sp_actual = NULL;
    SELECT LAST_INSERT_ID() AS `municipality_id`;
END$$

DROP PROCEDURE IF EXISTS sp_municipalities_update$$
CREATE PROCEDURE sp_municipalities_update(
    IN p_municipality_id smallint unsigned,
    IN p_municipality_name varchar(100),
    IN p_state_name varchar(100)
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `municipalities` WHERE `municipality_id` = p_municipality_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en municipalities';
    END IF;
    SET @sp_actual = 'sp_municipalities_update';
    START TRANSACTION;
    UPDATE `municipalities`
    SET `municipality_name` = COALESCE(p_municipality_name, `municipality_name`),
        `state_name` = COALESCE(p_state_name, `state_name`)
    WHERE `municipality_id` = p_municipality_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_actualizadas;
END$$

DROP PROCEDURE IF EXISTS sp_municipalities_read_all$$
CREATE PROCEDURE sp_municipalities_read_all()
BEGIN
    SELECT * FROM `municipalities`
    ORDER BY `municipality_id`;
END$$

DROP PROCEDURE IF EXISTS sp_municipalities_read_one$$
CREATE PROCEDURE sp_municipalities_read_one(
    IN p_municipality_id smallint unsigned
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM `municipalities` WHERE `municipality_id` = p_municipality_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en municipalities';
    END IF;
    SELECT * FROM `municipalities`
    WHERE `municipality_id` = p_municipality_id;
END$$

DROP PROCEDURE IF EXISTS sp_municipalities_delete_one$$
CREATE PROCEDURE sp_municipalities_delete_one(
    IN p_municipality_id smallint unsigned
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `municipalities` WHERE `municipality_id` = p_municipality_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en municipalities';
    END IF;
    SET @sp_actual = 'sp_municipalities_delete_one';
    START TRANSACTION;
    DELETE FROM `municipalities` WHERE `municipality_id` = p_municipality_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

DROP PROCEDURE IF EXISTS sp_municipalities_delete_all$$
CREATE PROCEDURE sp_municipalities_delete_all()
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_municipalities_delete_all';
    START TRANSACTION;
    DELETE FROM `municipalities`;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

-- ===================== neighborhoods =====================
DROP PROCEDURE IF EXISTS sp_neighborhoods_create$$
CREATE PROCEDURE sp_neighborhoods_create(
    IN p_zone_id smallint unsigned,
    IN p_neighborhood_name varchar(150),
    IN p_postal_code char(5),
    IN p_latitude decimal(9,6),
    IN p_longitude decimal(9,6),
    IN p_zone_is_estimated tinyint(1)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_neighborhoods_create';
    START TRANSACTION;
    INSERT INTO `neighborhoods` (`zone_id`, `neighborhood_name`, `postal_code`, `latitude`, `longitude`, `zone_is_estimated`)
    VALUES (p_zone_id, p_neighborhood_name, p_postal_code, p_latitude, p_longitude, COALESCE(p_zone_is_estimated, '0'));
    COMMIT;
    SET @sp_actual = NULL;
    SELECT LAST_INSERT_ID() AS `neighborhood_id`;
END$$

DROP PROCEDURE IF EXISTS sp_neighborhoods_update$$
CREATE PROCEDURE sp_neighborhoods_update(
    IN p_neighborhood_id int unsigned,
    IN p_zone_id smallint unsigned,
    IN p_neighborhood_name varchar(150),
    IN p_postal_code char(5),
    IN p_latitude decimal(9,6),
    IN p_longitude decimal(9,6),
    IN p_zone_is_estimated tinyint(1)
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `neighborhoods` WHERE `neighborhood_id` = p_neighborhood_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en neighborhoods';
    END IF;
    SET @sp_actual = 'sp_neighborhoods_update';
    START TRANSACTION;
    UPDATE `neighborhoods`
    SET `zone_id` = COALESCE(p_zone_id, `zone_id`),
        `neighborhood_name` = COALESCE(p_neighborhood_name, `neighborhood_name`),
        `postal_code` = COALESCE(p_postal_code, `postal_code`),
        `latitude` = COALESCE(p_latitude, `latitude`),
        `longitude` = COALESCE(p_longitude, `longitude`),
        `zone_is_estimated` = COALESCE(p_zone_is_estimated, `zone_is_estimated`)
    WHERE `neighborhood_id` = p_neighborhood_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_actualizadas;
END$$

DROP PROCEDURE IF EXISTS sp_neighborhoods_read_all$$
CREATE PROCEDURE sp_neighborhoods_read_all()
BEGIN
    SELECT * FROM `neighborhoods`
    ORDER BY `neighborhood_id`;
END$$

DROP PROCEDURE IF EXISTS sp_neighborhoods_read_one$$
CREATE PROCEDURE sp_neighborhoods_read_one(
    IN p_neighborhood_id int unsigned
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM `neighborhoods` WHERE `neighborhood_id` = p_neighborhood_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en neighborhoods';
    END IF;
    SELECT * FROM `neighborhoods`
    WHERE `neighborhood_id` = p_neighborhood_id;
END$$

DROP PROCEDURE IF EXISTS sp_neighborhoods_delete_one$$
CREATE PROCEDURE sp_neighborhoods_delete_one(
    IN p_neighborhood_id int unsigned
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `neighborhoods` WHERE `neighborhood_id` = p_neighborhood_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en neighborhoods';
    END IF;
    SET @sp_actual = 'sp_neighborhoods_delete_one';
    START TRANSACTION;
    DELETE FROM `neighborhoods` WHERE `neighborhood_id` = p_neighborhood_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

DROP PROCEDURE IF EXISTS sp_neighborhoods_delete_all$$
CREATE PROCEDURE sp_neighborhoods_delete_all()
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_neighborhoods_delete_all';
    START TRANSACTION;
    DELETE FROM `neighborhoods`;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

-- ===================== operation_types =====================
DROP PROCEDURE IF EXISTS sp_operation_types_create$$
CREATE PROCEDURE sp_operation_types_create(
    IN p_operation_name varchar(20)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_operation_types_create';
    START TRANSACTION;
    INSERT INTO `operation_types` (`operation_name`)
    VALUES (p_operation_name);
    COMMIT;
    SET @sp_actual = NULL;
    SELECT LAST_INSERT_ID() AS `operation_type_id`;
END$$

DROP PROCEDURE IF EXISTS sp_operation_types_update$$
CREATE PROCEDURE sp_operation_types_update(
    IN p_operation_type_id smallint unsigned,
    IN p_operation_name varchar(20)
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `operation_types` WHERE `operation_type_id` = p_operation_type_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en operation_types';
    END IF;
    SET @sp_actual = 'sp_operation_types_update';
    START TRANSACTION;
    UPDATE `operation_types`
    SET `operation_name` = COALESCE(p_operation_name, `operation_name`)
    WHERE `operation_type_id` = p_operation_type_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_actualizadas;
END$$

DROP PROCEDURE IF EXISTS sp_operation_types_read_all$$
CREATE PROCEDURE sp_operation_types_read_all()
BEGIN
    SELECT * FROM `operation_types`
    ORDER BY `operation_type_id`;
END$$

DROP PROCEDURE IF EXISTS sp_operation_types_read_one$$
CREATE PROCEDURE sp_operation_types_read_one(
    IN p_operation_type_id smallint unsigned
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM `operation_types` WHERE `operation_type_id` = p_operation_type_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en operation_types';
    END IF;
    SELECT * FROM `operation_types`
    WHERE `operation_type_id` = p_operation_type_id;
END$$

DROP PROCEDURE IF EXISTS sp_operation_types_delete_one$$
CREATE PROCEDURE sp_operation_types_delete_one(
    IN p_operation_type_id smallint unsigned
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `operation_types` WHERE `operation_type_id` = p_operation_type_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en operation_types';
    END IF;
    SET @sp_actual = 'sp_operation_types_delete_one';
    START TRANSACTION;
    DELETE FROM `operation_types` WHERE `operation_type_id` = p_operation_type_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

DROP PROCEDURE IF EXISTS sp_operation_types_delete_all$$
CREATE PROCEDURE sp_operation_types_delete_all()
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_operation_types_delete_all';
    START TRANSACTION;
    DELETE FROM `operation_types`;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

-- ===================== poverty_lines =====================
DROP PROCEDURE IF EXISTS sp_poverty_lines_create$$
CREATE PROCEDURE sp_poverty_lines_create(
    IN p_period_month date,
    IN p_area enum('rural','urbano'),
    IN p_extreme_poverty_line decimal(10,2),
    IN p_poverty_line decimal(10,2),
    IN p_bulletin varchar(30)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_poverty_lines_create';
    START TRANSACTION;
    INSERT INTO `poverty_lines` (`period_month`, `area`, `extreme_poverty_line`, `poverty_line`, `bulletin`)
    VALUES (p_period_month, p_area, p_extreme_poverty_line, p_poverty_line, p_bulletin);
    COMMIT;
    SET @sp_actual = NULL;
    SELECT LAST_INSERT_ID() AS `poverty_line_id`;
END$$

DROP PROCEDURE IF EXISTS sp_poverty_lines_update$$
CREATE PROCEDURE sp_poverty_lines_update(
    IN p_poverty_line_id int unsigned,
    IN p_period_month date,
    IN p_area enum('rural','urbano'),
    IN p_extreme_poverty_line decimal(10,2),
    IN p_poverty_line decimal(10,2),
    IN p_bulletin varchar(30)
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `poverty_lines` WHERE `poverty_line_id` = p_poverty_line_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en poverty_lines';
    END IF;
    SET @sp_actual = 'sp_poverty_lines_update';
    START TRANSACTION;
    UPDATE `poverty_lines`
    SET `period_month` = COALESCE(p_period_month, `period_month`),
        `area` = COALESCE(p_area, `area`),
        `extreme_poverty_line` = COALESCE(p_extreme_poverty_line, `extreme_poverty_line`),
        `poverty_line` = COALESCE(p_poverty_line, `poverty_line`),
        `bulletin` = COALESCE(p_bulletin, `bulletin`)
    WHERE `poverty_line_id` = p_poverty_line_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_actualizadas;
END$$

DROP PROCEDURE IF EXISTS sp_poverty_lines_read_all$$
CREATE PROCEDURE sp_poverty_lines_read_all()
BEGIN
    SELECT * FROM `poverty_lines`
    ORDER BY `poverty_line_id`;
END$$

DROP PROCEDURE IF EXISTS sp_poverty_lines_read_one$$
CREATE PROCEDURE sp_poverty_lines_read_one(
    IN p_poverty_line_id int unsigned
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM `poverty_lines` WHERE `poverty_line_id` = p_poverty_line_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en poverty_lines';
    END IF;
    SELECT * FROM `poverty_lines`
    WHERE `poverty_line_id` = p_poverty_line_id;
END$$

DROP PROCEDURE IF EXISTS sp_poverty_lines_delete_one$$
CREATE PROCEDURE sp_poverty_lines_delete_one(
    IN p_poverty_line_id int unsigned
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `poverty_lines` WHERE `poverty_line_id` = p_poverty_line_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en poverty_lines';
    END IF;
    SET @sp_actual = 'sp_poverty_lines_delete_one';
    START TRANSACTION;
    DELETE FROM `poverty_lines` WHERE `poverty_line_id` = p_poverty_line_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

DROP PROCEDURE IF EXISTS sp_poverty_lines_delete_all$$
CREATE PROCEDURE sp_poverty_lines_delete_all()
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_poverty_lines_delete_all';
    START TRANSACTION;
    DELETE FROM `poverty_lines`;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

-- ===================== property_types =====================
DROP PROCEDURE IF EXISTS sp_property_types_create$$
CREATE PROCEDURE sp_property_types_create(
    IN p_type_name varchar(50)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_property_types_create';
    START TRANSACTION;
    INSERT INTO `property_types` (`type_name`)
    VALUES (p_type_name);
    COMMIT;
    SET @sp_actual = NULL;
    SELECT LAST_INSERT_ID() AS `property_type_id`;
END$$

DROP PROCEDURE IF EXISTS sp_property_types_update$$
CREATE PROCEDURE sp_property_types_update(
    IN p_property_type_id smallint unsigned,
    IN p_type_name varchar(50)
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `property_types` WHERE `property_type_id` = p_property_type_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en property_types';
    END IF;
    SET @sp_actual = 'sp_property_types_update';
    START TRANSACTION;
    UPDATE `property_types`
    SET `type_name` = COALESCE(p_type_name, `type_name`)
    WHERE `property_type_id` = p_property_type_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_actualizadas;
END$$

DROP PROCEDURE IF EXISTS sp_property_types_read_all$$
CREATE PROCEDURE sp_property_types_read_all()
BEGIN
    SELECT * FROM `property_types`
    ORDER BY `property_type_id`;
END$$

DROP PROCEDURE IF EXISTS sp_property_types_read_one$$
CREATE PROCEDURE sp_property_types_read_one(
    IN p_property_type_id smallint unsigned
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM `property_types` WHERE `property_type_id` = p_property_type_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en property_types';
    END IF;
    SELECT * FROM `property_types`
    WHERE `property_type_id` = p_property_type_id;
END$$

DROP PROCEDURE IF EXISTS sp_property_types_delete_one$$
CREATE PROCEDURE sp_property_types_delete_one(
    IN p_property_type_id smallint unsigned
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `property_types` WHERE `property_type_id` = p_property_type_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en property_types';
    END IF;
    SET @sp_actual = 'sp_property_types_delete_one';
    START TRANSACTION;
    DELETE FROM `property_types` WHERE `property_type_id` = p_property_type_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

DROP PROCEDURE IF EXISTS sp_property_types_delete_all$$
CREATE PROCEDURE sp_property_types_delete_all()
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_property_types_delete_all';
    START TRANSACTION;
    DELETE FROM `property_types`;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

-- ===================== roles =====================
DROP PROCEDURE IF EXISTS sp_roles_create$$
CREATE PROCEDURE sp_roles_create(
    IN p_role_name varchar(50),
    IN p_description varchar(255)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_roles_create';
    START TRANSACTION;
    INSERT INTO `roles` (`role_name`, `description`)
    VALUES (p_role_name, p_description);
    COMMIT;
    SET @sp_actual = NULL;
    SELECT LAST_INSERT_ID() AS `role_id`;
END$$

DROP PROCEDURE IF EXISTS sp_roles_update$$
CREATE PROCEDURE sp_roles_update(
    IN p_role_id smallint unsigned,
    IN p_role_name varchar(50),
    IN p_description varchar(255)
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `roles` WHERE `role_id` = p_role_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en roles';
    END IF;
    SET @sp_actual = 'sp_roles_update';
    START TRANSACTION;
    UPDATE `roles`
    SET `role_name` = COALESCE(p_role_name, `role_name`),
        `description` = COALESCE(p_description, `description`)
    WHERE `role_id` = p_role_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_actualizadas;
END$$

DROP PROCEDURE IF EXISTS sp_roles_read_all$$
CREATE PROCEDURE sp_roles_read_all()
BEGIN
    SELECT * FROM `roles`
    ORDER BY `role_id`;
END$$

DROP PROCEDURE IF EXISTS sp_roles_read_one$$
CREATE PROCEDURE sp_roles_read_one(
    IN p_role_id smallint unsigned
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM `roles` WHERE `role_id` = p_role_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en roles';
    END IF;
    SELECT * FROM `roles`
    WHERE `role_id` = p_role_id;
END$$

DROP PROCEDURE IF EXISTS sp_roles_delete_one$$
CREATE PROCEDURE sp_roles_delete_one(
    IN p_role_id smallint unsigned
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `roles` WHERE `role_id` = p_role_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en roles';
    END IF;
    SET @sp_actual = 'sp_roles_delete_one';
    START TRANSACTION;
    DELETE FROM `roles` WHERE `role_id` = p_role_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

DROP PROCEDURE IF EXISTS sp_roles_delete_all$$
CREATE PROCEDURE sp_roles_delete_all()
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_roles_delete_all';
    START TRANSACTION;
    DELETE FROM `roles`;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

-- ===================== scrape_runs =====================
DROP PROCEDURE IF EXISTS sp_scrape_runs_create$$
CREATE PROCEDURE sp_scrape_runs_create(
    IN p_run_number int unsigned,
    IN p_source_id smallint unsigned,
    IN p_operation_type_id smallint unsigned,
    IN p_registered_by_user_id int unsigned,
    IN p_started_at datetime,
    IN p_finished_at datetime,
    IN p_pages_visited smallint unsigned,
    IN p_listings_found int unsigned
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_scrape_runs_create';
    START TRANSACTION;
    INSERT INTO `scrape_runs` (`run_number`, `source_id`, `operation_type_id`, `registered_by_user_id`, `started_at`, `finished_at`, `pages_visited`, `listings_found`)
    VALUES (p_run_number, p_source_id, p_operation_type_id, p_registered_by_user_id, p_started_at, p_finished_at, p_pages_visited, p_listings_found);
    COMMIT;
    SET @sp_actual = NULL;
    SELECT LAST_INSERT_ID() AS `scrape_run_id`;
END$$

DROP PROCEDURE IF EXISTS sp_scrape_runs_update$$
CREATE PROCEDURE sp_scrape_runs_update(
    IN p_scrape_run_id int unsigned,
    IN p_run_number int unsigned,
    IN p_source_id smallint unsigned,
    IN p_operation_type_id smallint unsigned,
    IN p_registered_by_user_id int unsigned,
    IN p_started_at datetime,
    IN p_finished_at datetime,
    IN p_pages_visited smallint unsigned,
    IN p_listings_found int unsigned
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `scrape_runs` WHERE `scrape_run_id` = p_scrape_run_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en scrape_runs';
    END IF;
    SET @sp_actual = 'sp_scrape_runs_update';
    START TRANSACTION;
    UPDATE `scrape_runs`
    SET `run_number` = COALESCE(p_run_number, `run_number`),
        `source_id` = COALESCE(p_source_id, `source_id`),
        `operation_type_id` = COALESCE(p_operation_type_id, `operation_type_id`),
        `registered_by_user_id` = COALESCE(p_registered_by_user_id, `registered_by_user_id`),
        `started_at` = COALESCE(p_started_at, `started_at`),
        `finished_at` = COALESCE(p_finished_at, `finished_at`),
        `pages_visited` = COALESCE(p_pages_visited, `pages_visited`),
        `listings_found` = COALESCE(p_listings_found, `listings_found`)
    WHERE `scrape_run_id` = p_scrape_run_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_actualizadas;
END$$

DROP PROCEDURE IF EXISTS sp_scrape_runs_read_all$$
CREATE PROCEDURE sp_scrape_runs_read_all()
BEGIN
    SELECT * FROM `scrape_runs`
    ORDER BY `scrape_run_id`;
END$$

DROP PROCEDURE IF EXISTS sp_scrape_runs_read_one$$
CREATE PROCEDURE sp_scrape_runs_read_one(
    IN p_scrape_run_id int unsigned
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM `scrape_runs` WHERE `scrape_run_id` = p_scrape_run_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en scrape_runs';
    END IF;
    SELECT * FROM `scrape_runs`
    WHERE `scrape_run_id` = p_scrape_run_id;
END$$

DROP PROCEDURE IF EXISTS sp_scrape_runs_delete_one$$
CREATE PROCEDURE sp_scrape_runs_delete_one(
    IN p_scrape_run_id int unsigned
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `scrape_runs` WHERE `scrape_run_id` = p_scrape_run_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en scrape_runs';
    END IF;
    SET @sp_actual = 'sp_scrape_runs_delete_one';
    START TRANSACTION;
    DELETE FROM `scrape_runs` WHERE `scrape_run_id` = p_scrape_run_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

DROP PROCEDURE IF EXISTS sp_scrape_runs_delete_all$$
CREATE PROCEDURE sp_scrape_runs_delete_all()
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_scrape_runs_delete_all';
    START TRANSACTION;
    DELETE FROM `scrape_runs`;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

-- ===================== sources =====================
DROP PROCEDURE IF EXISTS sp_sources_create$$
CREATE PROCEDURE sp_sources_create(
    IN p_source_name varchar(100),
    IN p_base_url varchar(200)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_sources_create';
    START TRANSACTION;
    INSERT INTO `sources` (`source_name`, `base_url`)
    VALUES (p_source_name, p_base_url);
    COMMIT;
    SET @sp_actual = NULL;
    SELECT LAST_INSERT_ID() AS `source_id`;
END$$

DROP PROCEDURE IF EXISTS sp_sources_update$$
CREATE PROCEDURE sp_sources_update(
    IN p_source_id smallint unsigned,
    IN p_source_name varchar(100),
    IN p_base_url varchar(200)
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `sources` WHERE `source_id` = p_source_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en sources';
    END IF;
    SET @sp_actual = 'sp_sources_update';
    START TRANSACTION;
    UPDATE `sources`
    SET `source_name` = COALESCE(p_source_name, `source_name`),
        `base_url` = COALESCE(p_base_url, `base_url`)
    WHERE `source_id` = p_source_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_actualizadas;
END$$

DROP PROCEDURE IF EXISTS sp_sources_read_all$$
CREATE PROCEDURE sp_sources_read_all()
BEGIN
    SELECT * FROM `sources`
    ORDER BY `source_id`;
END$$

DROP PROCEDURE IF EXISTS sp_sources_read_one$$
CREATE PROCEDURE sp_sources_read_one(
    IN p_source_id smallint unsigned
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM `sources` WHERE `source_id` = p_source_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en sources';
    END IF;
    SELECT * FROM `sources`
    WHERE `source_id` = p_source_id;
END$$

DROP PROCEDURE IF EXISTS sp_sources_delete_one$$
CREATE PROCEDURE sp_sources_delete_one(
    IN p_source_id smallint unsigned
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `sources` WHERE `source_id` = p_source_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en sources';
    END IF;
    SET @sp_actual = 'sp_sources_delete_one';
    START TRANSACTION;
    DELETE FROM `sources` WHERE `source_id` = p_source_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

DROP PROCEDURE IF EXISTS sp_sources_delete_all$$
CREATE PROCEDURE sp_sources_delete_all()
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_sources_delete_all';
    START TRANSACTION;
    DELETE FROM `sources`;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

-- ===================== wage_zones =====================
DROP PROCEDURE IF EXISTS sp_wage_zones_create$$
CREATE PROCEDURE sp_wage_zones_create(
    IN p_zone_code varchar(10),
    IN p_zone_name varchar(100)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_wage_zones_create';
    START TRANSACTION;
    INSERT INTO `wage_zones` (`zone_code`, `zone_name`)
    VALUES (p_zone_code, p_zone_name);
    COMMIT;
    SET @sp_actual = NULL;
    SELECT LAST_INSERT_ID() AS `wage_zone_id`;
END$$

DROP PROCEDURE IF EXISTS sp_wage_zones_update$$
CREATE PROCEDURE sp_wage_zones_update(
    IN p_wage_zone_id smallint unsigned,
    IN p_zone_code varchar(10),
    IN p_zone_name varchar(100)
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `wage_zones` WHERE `wage_zone_id` = p_wage_zone_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en wage_zones';
    END IF;
    SET @sp_actual = 'sp_wage_zones_update';
    START TRANSACTION;
    UPDATE `wage_zones`
    SET `zone_code` = COALESCE(p_zone_code, `zone_code`),
        `zone_name` = COALESCE(p_zone_name, `zone_name`)
    WHERE `wage_zone_id` = p_wage_zone_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_actualizadas;
END$$

DROP PROCEDURE IF EXISTS sp_wage_zones_read_all$$
CREATE PROCEDURE sp_wage_zones_read_all()
BEGIN
    SELECT * FROM `wage_zones`
    ORDER BY `wage_zone_id`;
END$$

DROP PROCEDURE IF EXISTS sp_wage_zones_read_one$$
CREATE PROCEDURE sp_wage_zones_read_one(
    IN p_wage_zone_id smallint unsigned
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM `wage_zones` WHERE `wage_zone_id` = p_wage_zone_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en wage_zones';
    END IF;
    SELECT * FROM `wage_zones`
    WHERE `wage_zone_id` = p_wage_zone_id;
END$$

DROP PROCEDURE IF EXISTS sp_wage_zones_delete_one$$
CREATE PROCEDURE sp_wage_zones_delete_one(
    IN p_wage_zone_id smallint unsigned
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `wage_zones` WHERE `wage_zone_id` = p_wage_zone_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en wage_zones';
    END IF;
    SET @sp_actual = 'sp_wage_zones_delete_one';
    START TRANSACTION;
    DELETE FROM `wage_zones` WHERE `wage_zone_id` = p_wage_zone_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

DROP PROCEDURE IF EXISTS sp_wage_zones_delete_all$$
CREATE PROCEDURE sp_wage_zones_delete_all()
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_wage_zones_delete_all';
    START TRANSACTION;
    DELETE FROM `wage_zones`;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

-- ===================== zones =====================
DROP PROCEDURE IF EXISTS sp_zones_create$$
CREATE PROCEDURE sp_zones_create(
    IN p_municipality_id smallint unsigned,
    IN p_zone_name varchar(100)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_zones_create';
    START TRANSACTION;
    INSERT INTO `zones` (`municipality_id`, `zone_name`)
    VALUES (p_municipality_id, p_zone_name);
    COMMIT;
    SET @sp_actual = NULL;
    SELECT LAST_INSERT_ID() AS `zone_id`;
END$$

DROP PROCEDURE IF EXISTS sp_zones_update$$
CREATE PROCEDURE sp_zones_update(
    IN p_zone_id smallint unsigned,
    IN p_municipality_id smallint unsigned,
    IN p_zone_name varchar(100)
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `zones` WHERE `zone_id` = p_zone_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en zones';
    END IF;
    SET @sp_actual = 'sp_zones_update';
    START TRANSACTION;
    UPDATE `zones`
    SET `municipality_id` = COALESCE(p_municipality_id, `municipality_id`),
        `zone_name` = COALESCE(p_zone_name, `zone_name`)
    WHERE `zone_id` = p_zone_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_actualizadas;
END$$

DROP PROCEDURE IF EXISTS sp_zones_read_all$$
CREATE PROCEDURE sp_zones_read_all()
BEGIN
    SELECT * FROM `zones`
    ORDER BY `zone_id`;
END$$

DROP PROCEDURE IF EXISTS sp_zones_read_one$$
CREATE PROCEDURE sp_zones_read_one(
    IN p_zone_id smallint unsigned
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM `zones` WHERE `zone_id` = p_zone_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en zones';
    END IF;
    SELECT * FROM `zones`
    WHERE `zone_id` = p_zone_id;
END$$

DROP PROCEDURE IF EXISTS sp_zones_delete_one$$
CREATE PROCEDURE sp_zones_delete_one(
    IN p_zone_id smallint unsigned
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `zones` WHERE `zone_id` = p_zone_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en zones';
    END IF;
    SET @sp_actual = 'sp_zones_delete_one';
    START TRANSACTION;
    DELETE FROM `zones` WHERE `zone_id` = p_zone_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

DROP PROCEDURE IF EXISTS sp_zones_delete_all$$
CREATE PROCEDURE sp_zones_delete_all()
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    SET @sp_actual = 'sp_zones_delete_all';
    START TRANSACTION;
    DELETE FROM `zones`;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_eliminadas;
END$$

-- =====================================================================
-- Procedimientos de procesos y reportes del proyecto.
-- Reciben parametros IN; un parametro NULL no filtra. Los procesos que modifican datos guardan su
-- nombre en @sp_actual para que el trigger lo anote en logs; los reportes solo consultan y no se registran. Si un parametro no tiene sentido
-- (por ejemplo un precio negativo) se detiene con SIGNAL SQLSTATE '45000'.
-- =====================================================================

-- Cambia el precio de un anuncio. El trigger trg_listings_price_au guarda el precio anterior
-- en el historial (listing_prices) y trg_listings_au deja el registro en logs.
DROP PROCEDURE IF EXISTS sp_listing_change_price$$
CREATE PROCEDURE sp_listing_change_price(
    IN p_listing_id int unsigned,
    IN p_new_price decimal(14,2)
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `listings` WHERE `listing_id` = p_listing_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en listings';
    END IF;
    IF p_new_price IS NULL OR p_new_price <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El precio debe ser mayor a 0';
    END IF;
    SET @sp_actual = 'sp_listing_change_price';
    START TRANSACTION;
    UPDATE `listings`
    SET `price` = p_new_price,
        `last_seen_at` = GREATEST(`last_seen_at`, NOW())
    WHERE `listing_id` = p_listing_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_actualizadas;
END$$

-- Marca como retirado un anuncio que ya no aparece en el portal.
DROP PROCEDURE IF EXISTS sp_listing_withdraw$$
CREATE PROCEDURE sp_listing_withdraw(
    IN p_listing_id int unsigned
)
BEGIN
    DECLARE v_filas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET @sp_actual = NULL;
        RESIGNAL;
    END;
    IF NOT EXISTS (SELECT 1 FROM `listings` WHERE `listing_id` = p_listing_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en listings';
    END IF;
    SET @sp_actual = 'sp_listing_withdraw';
    START TRANSACTION;
    UPDATE `listings` SET `status` = 'retirado' WHERE `listing_id` = p_listing_id;
    SET v_filas = ROW_COUNT();
    COMMIT;
    SET @sp_actual = NULL;
    SELECT v_filas AS filas_actualizadas;
END$$

-- Reporte 1. Precio promedio, minimo y maximo por zona para renta o venta.
DROP PROCEDURE IF EXISTS sp_report_price_by_zone$$
CREATE PROCEDURE sp_report_price_by_zone(
    IN p_operation varchar(20)
)
BEGIN
    IF p_operation IS NOT NULL AND p_operation NOT IN ('renta', 'venta') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La operacion debe ser renta o venta';
    END IF;
    SELECT
        ot.operation_name AS operacion,
        COALESCE(z.zone_name, 'Sin ubicar') AS zona,
        COUNT(*) AS anuncios,
        ROUND(AVG(l.price), 2) AS precio_promedio,
        MIN(l.price) AS precio_minimo,
        MAX(l.price) AS precio_maximo,
        ROUND(AVG(l.price / NULLIF(l.area_m2, 0)), 2) AS precio_m2_promedio
    FROM listings AS l
    INNER JOIN operation_types AS ot ON ot.operation_type_id = l.operation_type_id
    LEFT JOIN neighborhoods AS n ON n.neighborhood_id = l.neighborhood_id
    LEFT JOIN zones AS z ON z.zone_id = n.zone_id
    WHERE (p_operation IS NULL OR ot.operation_name = p_operation)
    GROUP BY ot.operation_name, zona
    ORDER BY ot.operation_name, precio_promedio DESC;
END$$

-- Reporte 2. Rentas que cuestan como maximo cierto numero de salarios minimos mensuales (ZLFN).
DROP PROCEDURE IF EXISTS sp_report_affordable_rents$$
CREATE PROCEDURE sp_report_affordable_rents(
    IN p_max_wages decimal(5,2)
)
BEGIN
    IF p_max_wages IS NULL OR p_max_wages <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El numero de salarios minimos debe ser mayor a 0';
    END IF;
    SELECT
        listing_id,
        property_type AS tipo,
        COALESCE(zone_name, 'Sin ubicar') AS zona,
        neighborhood_name AS colonia,
        monthly_rent AS renta,
        minimum_wages_needed AS salarios_minimos,
        poverty_lines_needed AS lineas_pobreza
    FROM vw_rent_affordability
    WHERE minimum_wages_needed <= p_max_wages
    ORDER BY minimum_wages_needed, monthly_rent;
END$$

-- Reporte 3. Busqueda de anuncios con filtros opcionales.
DROP PROCEDURE IF EXISTS sp_report_search_listings$$
CREATE PROCEDURE sp_report_search_listings(
    IN p_operation varchar(20),
    IN p_zone varchar(100),
    IN p_min_price decimal(14,2),
    IN p_max_price decimal(14,2),
    IN p_min_bedrooms tinyint unsigned
)
BEGIN
    IF p_min_price IS NOT NULL AND p_max_price IS NOT NULL AND p_min_price > p_max_price THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El precio minimo no puede ser mayor al precio maximo';
    END IF;
    SELECT
        listing_id,
        operation_name AS operacion,
        property_type AS tipo,
        zone_name AS zona,
        neighborhood_name AS colonia,
        price AS precio,
        bedrooms AS recamaras,
        bathrooms AS banos,
        area_m2,
        advertiser_name AS anunciante
    FROM vw_listings_detail
    WHERE (p_operation IS NULL OR operation_name = p_operation)
      AND (p_zone IS NULL OR zone_name = p_zone)
      AND (p_min_price IS NULL OR price >= p_min_price)
      AND (p_max_price IS NULL OR price <= p_max_price)
      AND (p_min_bedrooms IS NULL OR bedrooms >= p_min_bedrooms)
    ORDER BY price;
END$$

-- Reporte 4. Historial de precios de un anuncio.
DROP PROCEDURE IF EXISTS sp_report_price_history$$
CREATE PROCEDURE sp_report_price_history(
    IN p_listing_id int unsigned
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM `listings` WHERE `listing_id` = p_listing_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el registro solicitado en listings';
    END IF;
    SELECT
        lp.listing_price_id,
        COALESCE(CONCAT('Corrida ', sr.run_number), 'Cambio manual') AS origen,
        lp.recorded_at AS fecha,
        lp.price AS precio,
        c.currency_code AS moneda,
        er.mxn_value AS tipo_cambio,
        ROUND(lp.price / er.mxn_value, 2) AS precio_usd
    FROM listing_prices AS lp
    INNER JOIN currencies AS c ON c.currency_id = lp.currency_id
    LEFT JOIN scrape_runs AS sr ON sr.scrape_run_id = lp.scrape_run_id
    LEFT JOIN exchange_rates AS er ON er.exchange_rate_id = lp.exchange_rate_id
    WHERE lp.listing_id = p_listing_id
    ORDER BY lp.recorded_at;
END$$

-- Reporte 5. Amenidades mas anunciadas y precio promedio de los anuncios que las tienen.
DROP PROCEDURE IF EXISTS sp_report_top_amenities$$
CREATE PROCEDURE sp_report_top_amenities(
    IN p_operation varchar(20),
    IN p_limit int unsigned
)
BEGIN
    IF p_limit IS NULL OR p_limit = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El limite debe ser mayor a 0';
    END IF;
    SELECT
        a.amenity_name AS amenidad,
        ac.category_name AS categoria,
        COUNT(*) AS anuncios,
        ROUND(AVG(l.price), 2) AS precio_promedio
    FROM listing_amenities AS la
    INNER JOIN amenities AS a ON a.amenity_id = la.amenity_id
    INNER JOIN amenity_categories AS ac ON ac.amenity_category_id = a.amenity_category_id
    INNER JOIN listings AS l ON l.listing_id = la.listing_id
    INNER JOIN operation_types AS ot ON ot.operation_type_id = l.operation_type_id
    WHERE (p_operation IS NULL OR ot.operation_name = p_operation)
    GROUP BY a.amenity_name, ac.category_name
    ORDER BY anuncios DESC
    LIMIT p_limit;
END$$

-- Reporte 6. Participacion de cada anunciante en la oferta.
DROP PROCEDURE IF EXISTS sp_report_advertiser_share$$
CREATE PROCEDURE sp_report_advertiser_share(
    IN p_operation varchar(20)
)
BEGIN
    SELECT
        a.advertiser_name AS anunciante,
        adt.type_name AS tipo,
        COUNT(*) AS anuncios,
        ROUND(COUNT(*) * 100 / (SELECT COUNT(*)
                                FROM listings AS l2
                                INNER JOIN operation_types AS ot2 ON ot2.operation_type_id = l2.operation_type_id
                                WHERE p_operation IS NULL OR ot2.operation_name = p_operation), 2) AS porcentaje
    FROM listings AS l
    INNER JOIN operation_types AS ot ON ot.operation_type_id = l.operation_type_id
    INNER JOIN advertisers AS a ON a.advertiser_id = l.advertiser_id
    INNER JOIN advertiser_types AS adt ON adt.advertiser_type_id = a.advertiser_type_id
    WHERE (p_operation IS NULL OR ot.operation_name = p_operation)
    GROUP BY a.advertiser_name, adt.type_name
    ORDER BY anuncios DESC;
END$$

DELIMITER ;
