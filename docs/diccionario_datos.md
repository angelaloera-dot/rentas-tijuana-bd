# Diccionario de datos: tijuana_rentals

Base de datos MySQL con 22 entidades. Tipos tomados de la base de datos; PK = llave primaria, FK = llave foránea.

## municipalities

Municipios donde están las colonias de los anuncios (Tijuana y Playas de Rosarito). Registros: 2.

| Campo | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| municipality_id | smallint unsigned | No | PK | Identificador del registro. |
| municipality_name | varchar(100) | No |  | Nombre del municipio. |
| state_name | varchar(100) | No |  | Estado al que pertenece el municipio. |
| created_at | timestamp | No |  | Fecha en que se creó el registro. |
| updated_at | timestamp | No |  | Fecha de la última modificación. |

## zones

Delegaciones municipales. Agrupan las colonias para comparar precios por zona. Registros: 8.

| Campo | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| zone_id | smallint unsigned | No | PK | Identificador del registro. |
| municipality_id | smallint unsigned | No | FK → municipalities | Referencia a municipalities. |
| zone_name | varchar(100) | No |  | Nombre de la delegación. |
| created_at | timestamp | No |  | Fecha en que se creó el registro. |
| updated_at | timestamp | No |  | Fecha de la última modificación. |

## neighborhoods

Colonias de los anuncios con su ubicación obtenida de OpenStreetMap. Registros: 175.

| Campo | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| neighborhood_id | int unsigned | No | PK | Identificador del registro. |
| zone_id | smallint unsigned | Sí | FK → zones | Referencia a zones. |
| neighborhood_name | varchar(150) | No |  | Nombre de la colonia. |
| postal_code | char(5) | Sí |  | Código postal de la colonia. |
| latitude | decimal(9,6) | Sí |  | Latitud de la colonia. |
| longitude | decimal(9,6) | Sí |  | Longitud de la colonia. |
| zone_is_estimated | tinyint(1) | No |  | 1 si la delegación se asignó por la colonia más cercana. |
| created_at | timestamp | No |  | Fecha en que se creó el registro. |
| updated_at | timestamp | No |  | Fecha de la última modificación. |

## property_types

Tipos de inmueble: casa, departamento, estudio, etc. Registros: 7.

| Campo | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| property_type_id | smallint unsigned | No | PK | Identificador del registro. |
| type_name | varchar(50) | No |  | Nombre del tipo. |
| created_at | timestamp | No |  | Fecha en que se creó el registro. |
| updated_at | timestamp | No |  | Fecha de la última modificación. |

## operation_types

Tipo de operación del anuncio: renta o venta. Registros: 2.

| Campo | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| operation_type_id | smallint unsigned | No | PK | Identificador del registro. |
| operation_name | varchar(20) | No |  | renta o venta. |
| created_at | timestamp | No |  | Fecha en que se creó el registro. |
| updated_at | timestamp | No |  | Fecha de la última modificación. |

## currencies

Monedas usadas en precios y tipo de cambio (MXN y USD). Registros: 2.

| Campo | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| currency_id | smallint unsigned | No | PK | Identificador del registro. |
| currency_code | char(3) | No |  | Código ISO de la moneda. |
| currency_name | varchar(50) | No |  | Nombre de la moneda. |
| created_at | timestamp | No |  | Fecha en que se creó el registro. |
| updated_at | timestamp | No |  | Fecha de la última modificación. |

## exchange_rates

Tipo de cambio FIX diario de Banxico (serie SF43718). Registros: 219.

| Campo | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| exchange_rate_id | int unsigned | No | PK | Identificador del registro. |
| currency_id | smallint unsigned | No | FK → currencies | Referencia a currencies. |
| rate_date | date | No |  | Fecha del tipo de cambio. |
| mxn_value | decimal(10,4) | No |  | Pesos por unidad de la moneda. |
| series_code | varchar(20) | No |  | Clave de la serie en el SIE de Banxico. |
| created_at | timestamp | No |  | Fecha en que se creó el registro. |
| updated_at | timestamp | No |  | Fecha de la última modificación. |

## sources

Portales de donde se extrajeron los anuncios. Registros: 1.

| Campo | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| source_id | smallint unsigned | No | PK | Identificador del registro. |
| source_name | varchar(100) | No |  | Nombre del portal. |
| base_url | varchar(200) | No |  | Dirección del portal. |
| created_at | timestamp | No |  | Fecha en que se creó el registro. |
| updated_at | timestamp | No |  | Fecha de la última modificación. |

## advertiser_types

Clasificación de los anunciantes (inmobiliaria, agente independiente, etc.). Registros: 5.

| Campo | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| advertiser_type_id | smallint unsigned | No | PK | Identificador del registro. |
| type_name | varchar(50) | No |  | Nombre del tipo. |
| created_at | timestamp | No |  | Fecha en que se creó el registro. |
| updated_at | timestamp | No |  | Fecha de la última modificación. |

## advertisers

Anunciantes que publican los anuncios. Registros: 52.

| Campo | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| advertiser_id | int unsigned | No | PK | Identificador del registro. |
| advertiser_type_id | smallint unsigned | No | FK → advertiser_types | Referencia a advertiser_types. |
| advertiser_name | varchar(150) | No |  | Nombre del anunciante (los agentes personales se guardan como "Agente independiente"). |
| created_at | timestamp | No |  | Fecha en que se creó el registro. |
| updated_at | timestamp | No |  | Fecha de la última modificación. |

## roles

Roles de los usuarios del sistema. Registros: 3.

| Campo | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| role_id | smallint unsigned | No | PK | Identificador del registro. |
| role_name | varchar(50) | No |  | Nombre del rol. |
| description | varchar(255) | Sí |  | Descripción. |
| created_at | timestamp | No |  | Fecha en que se creó el registro. |
| updated_at | timestamp | No |  | Fecha de la última modificación. |

## app_users

Usuarios del sistema (integrantes del equipo). Registros: 5.

| Campo | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| app_user_id | int unsigned | No | PK | Identificador del registro. |
| role_id | smallint unsigned | No | FK → roles | Referencia a roles. |
| username | varchar(50) | No |  | Usuario de acceso. |
| full_name | varchar(150) | No |  | Nombre completo. |
| is_active | tinyint(1) | No |  | 1 si el usuario está activo. |
| created_at | timestamp | No |  | Fecha en que se creó el registro. |
| updated_at | timestamp | No |  | Fecha de la última modificación. |

## scrape_runs

Cada ejecución del scraper por portal y tipo de operación. Registros: 2.

| Campo | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| scrape_run_id | int unsigned | No | PK | Identificador del registro. |
| run_number | int unsigned | No |  | Número de corrida del scraper. |
| source_id | smallint unsigned | No | FK → sources | Referencia a sources. |
| operation_type_id | smallint unsigned | No | FK → operation_types | Referencia a operation_types. |
| registered_by_user_id | int unsigned | Sí | FK → app_users | Usuario que registró la corrida (opcional). |
| started_at | datetime | No |  | Inicio de la corrida. |
| finished_at | datetime | No |  | Fin de la corrida. |
| pages_visited | smallint unsigned | No |  | Páginas de resultados recorridas. |
| listings_found | int unsigned | No |  | Anuncios encontrados en la corrida. |
| created_at | timestamp | No |  | Fecha en que se creó el registro. |
| updated_at | timestamp | No |  | Fecha de la última modificación. |

## listings

Anuncios de vivienda: tabla principal del modelo. Registros: 887.

| Campo | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| listing_id | int unsigned | No | PK | Identificador del registro. |
| source_id | smallint unsigned | No | FK → sources | Referencia a sources. |
| operation_type_id | smallint unsigned | No | FK → operation_types | Referencia a operation_types. |
| property_type_id | smallint unsigned | No | FK → property_types | Referencia a property_types. |
| neighborhood_id | int unsigned | Sí | FK → neighborhoods | Referencia a neighborhoods. |
| advertiser_id | int unsigned | Sí | FK → advertisers | Referencia a advertisers. |
| currency_id | smallint unsigned | No | FK → currencies | Referencia a currencies. |
| source_listing_id | varchar(60) | No |  | Identificador del anuncio en el portal. |
| url | varchar(255) | Sí |  | Liga del anuncio. |
| price | decimal(14,2) | No |  | Precio en pesos (renta mensual o precio de venta). |
| bedrooms | tinyint unsigned | Sí |  | Número de recámaras. |
| bathrooms | decimal(3,1) | Sí |  | Número de baños (los medios baños cuentan 0.5). |
| area_m2 | decimal(10,2) | Sí |  | Superficie en metros cuadrados. |
| is_furnished | tinyint(1) | Sí |  | 1 amueblado, 0 sin amueblar, NULL si el anuncio no lo dice. |
| photo_count | smallint unsigned | Sí |  | Número de fotos del anuncio. |
| mentions_usd | tinyint(1) | No |  | 1 si la descripción menciona un precio en dólares. |
| advertised_usd_price | decimal(14,2) | Sí |  | Precio en dólares que aparece en la descripción. |
| published_date | date | Sí |  | Fecha aproximada de publicación. |
| description | text | Sí |  | Descripción. |
| status | enum('activo','retirado') | No |  | activo o retirado (ya no apareció en la última corrida). |
| first_seen_at | datetime | No |  | Primera vez que se encontró el anuncio. |
| last_seen_at | datetime | No |  | Última vez que se encontró el anuncio. |
| created_at | timestamp | No |  | Fecha en que se creó el registro. |
| updated_at | timestamp | No |  | Fecha de la última modificación. |

## listing_prices

Historial del precio de cada anuncio por corrida o por cambio manual. Registros: 887.

| Campo | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| listing_price_id | bigint unsigned | No | PK | Identificador del registro. |
| listing_id | int unsigned | No | FK → listings | Referencia a listings. |
| scrape_run_id | int unsigned | Sí | FK → scrape_runs | Referencia a scrape_runs. |
| currency_id | smallint unsigned | No | FK → currencies | Referencia a currencies. |
| exchange_rate_id | int unsigned | Sí | FK → exchange_rates | Referencia a exchange_rates. |
| price | decimal(14,2) | No |  | Precio en pesos (renta mensual o precio de venta). |
| recorded_at | datetime | No |  | Fecha en que se registró el precio. |

## amenity_categories

Categorías de amenidades (servicios, espacios, seguridad, etc.). Registros: 7.

| Campo | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| amenity_category_id | smallint unsigned | No | PK | Identificador del registro. |
| category_name | varchar(50) | No |  | Nombre de la categoría. |
| created_at | timestamp | No |  | Fecha en que se creó el registro. |
| updated_at | timestamp | No |  | Fecha de la última modificación. |

## amenities

Catálogo de amenidades que aparecen en los anuncios. Registros: 45.

| Campo | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| amenity_id | smallint unsigned | No | PK | Identificador del registro. |
| amenity_category_id | smallint unsigned | No | FK → amenity_categories | Referencia a amenity_categories. |
| amenity_name | varchar(100) | No |  | Nombre de la amenidad. |
| created_at | timestamp | No |  | Fecha en que se creó el registro. |
| updated_at | timestamp | No |  | Fecha de la última modificación. |

## listing_amenities

Relación muchos a muchos entre anuncios y amenidades. Registros: 5,906.

| Campo | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| listing_id | int unsigned | No | PK, FK → listings | Referencia a listings. |
| amenity_id | smallint unsigned | No | PK, FK → amenities | Referencia a amenities. |
| created_at | timestamp | No |  | Fecha en que se creó el registro. |

## wage_zones

Áreas geográficas del salario mínimo (general y Zona Libre de la Frontera Norte). Registros: 2.

| Campo | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| wage_zone_id | smallint unsigned | No | PK | Identificador del registro. |
| zone_code | varchar(10) | No |  | Clave del área (general o zlfn). |
| zone_name | varchar(100) | No |  | Nombre de la delegación. |
| created_at | timestamp | No |  | Fecha en que se creó el registro. |
| updated_at | timestamp | No |  | Fecha de la última modificación. |

## minimum_wages

Salario mínimo diario por año y área (CONASAMI). Registros: 16.

| Campo | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| minimum_wage_id | int unsigned | No | PK | Identificador del registro. |
| wage_zone_id | smallint unsigned | No | FK → wage_zones | Referencia a wage_zones. |
| wage_year | smallint unsigned | No |  | Año de vigencia. |
| daily_amount | decimal(8,2) | No |  | Salario mínimo diario en pesos. |
| legal_source | varchar(100) | Sí |  | Publicación en el DOF. |
| created_at | timestamp | No |  | Fecha en que se creó el registro. |
| updated_at | timestamp | No |  | Fecha de la última modificación. |

## poverty_lines

Líneas de pobreza por ingresos mensuales por persona (INEGI). Registros: 22.

| Campo | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| poverty_line_id | int unsigned | No | PK | Identificador del registro. |
| period_month | date | No |  | Mes de la línea de pobreza. |
| area | enum('rural','urbano') | No |  | Ámbito: rural o urbano. |
| extreme_poverty_line | decimal(10,2) | No |  | Línea de pobreza extrema (canasta alimentaria), pesos por persona al mes. |
| poverty_line | decimal(10,2) | No |  | Línea de pobreza (canasta alimentaria y no alimentaria), pesos por persona al mes. |
| bulletin | varchar(30) | Sí |  | Boletín de INEGI de donde se tomó el dato. |
| created_at | timestamp | No |  | Fecha en que se creó el registro. |
| updated_at | timestamp | No |  | Fecha de la última modificación. |

## logs

Bitácora de auditoría: cada INSERT, UPDATE y DELETE registrado por triggers. Registros: 0.

| Campo | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| log_id | bigint unsigned | No | PK | Identificador del registro. |
| entity | varchar(64) | No |  | Tabla afectada. |
| log_date | datetime | No |  | Fecha y hora del movimiento. |
| action | enum('INSERT','UPDATE','DELETE') | No |  | INSERT, UPDATE o DELETE. |
| user | varchar(100) | No |  | Usuario de MySQL o @app_user. |
| record_id | varchar(100) | Sí |  | Llave del registro afectado. |
| procedure_name | varchar(64) | Sí |  | Procedimiento que hizo el cambio; NULL si fue directo con SQL. |
