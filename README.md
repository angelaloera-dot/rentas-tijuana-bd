# Sistema de base de datos: vivienda en Tijuana

Proyecto final de **Base de Datos Avanzada**, Licenciatura en Inteligencia de Negocios, UABC.

Base de datos MySQL `tijuana_rentals` construida con anuncios reales de vivienda en renta y en venta en Tijuana, que se extrajeron por web scraping en el proyecto de Programación para la Extracción de Datos. Sobre esa base de datos se hicieron procedimientos almacenados para cada operación CRUD, triggers de auditoría, roles de usuario, consultas y reportes. Después se migró a MongoDB con un migrador en Python que funciona con cualquier base de datos MySQL y tiene una interfaz web hecha con Flask.

## Contenido

1. [Ejecución rápida](#ejecución-rápida)
2. [Análisis](#análisis)
3. [Estructura de la base de datos](#estructura-de-la-base-de-datos)
4. [Funciones, procesos, consultas y reportes](#funciones-procesos-consultas-y-reportes)
5. [Auditoría y roles](#auditoría-y-roles)
6. [Migración a MongoDB](#migración-a-mongodb)
7. [Validación de la base de datos NoSQL](#validación-de-la-base-de-datos-nosql)
8. [Interfaz del migrador](#interfaz-del-migrador)
9. [Estructura del repositorio](#estructura-del-repositorio)
10. [Autora](#autora)

## Ejecución rápida

Requisitos: Windows 10 u 11 y conexión a internet la primera vez. **No hay que instalar nada.**

```bash
git clone https://github.com/angelaloera-dot/rentas-tijuana-bd.git
cd rentas-tijuana-bd
ejecutar.bat
```

| Paso | Qué hace | Solo la primera vez |
|---|---|---|
| 1 | Descarga Python 3.13 portable e instala `requirements.txt` | Sí (46 MB) |
| 2 | Descarga MySQL 8.4, MongoDB 9.0 y mongosh dentro de `portable\` | Sí (unos 1.3 GB) |
| 3 | Inicia MySQL en el puerto **3309** y MongoDB en el **27019** | No |
| 4 | Ejecuta en orden `Creacion.sql`, `Insertar.sql`, `Logs.sql`, `StoredProcedures.sql` y `Roles.sql` | Sí |
| 5 | Abre el migrador en http://localhost:5050 | No |

`detener.bat` apaga MySQL y MongoDB. Se usan puertos distintos a los normales (3306 y 27017) para no chocar con servidores que ya estén instalados. Toda la carpeta `portable\` está en `.gitignore`.

| Para conectarse con | Datos |
|---|---|
| MySQL Workbench | host `localhost`, puerto `3309`, usuario `root`, contraseña `1234` |
| MongoDB Compass | `mongodb://localhost:27019` |
| mongosh | `portable\mongosh\bin\mongosh.exe --port 27019` |

Ejecución manual de los scripts en otro servidor MySQL, en este orden:

```bash
mysql -u root -p < Creacion.sql
mysql -u root -p < Insertar.sql
mysql -u root -p < Logs.sql
mysql -u root -p < StoredProcedures.sql
mysql -u root -p < Roles.sql
mysql -u root -p < Consultas.sql
```

## Análisis

**Problema.** En Tijuana el costo de la vivienda pesa cada vez más en el ingreso de las familias, y parte de la oferta se anuncia pensando en dólares. Para medirlo se necesita guardar los anuncios con su ubicación, sus características y su precio en el tiempo, y compararlos con el salario mínimo y la línea de pobreza.

**Origen de los datos.**

| Dato | Fuente | Registros |
|---|---|---:|
| Anuncios de renta y venta | Web scraping del portal Mitula con Selenium y BeautifulSoup (15 de noviembre de 2026) | 887 |
| Amenidades de cada anuncio | Mismo scraping | 5,906 relaciones |
| Ubicación de las colonias | API Nominatim de OpenStreetMap | 175 colonias |
| Tipo de cambio peso-dólar | API SIE de Banxico, serie SF43718 (FIX) | 219 días |
| Salario mínimo 2019-2026 | CONASAMI, publicaciones en el DOF | 16 |
| Líneas de pobreza por ingresos | Boletines mensuales de INEGI | 22 |

**Decisiones de diseño.**

- **Normalización (3FN).** Todo lo que se repite (municipio, zona, colonia, tipo de inmueble, anunciante, amenidad, moneda) es un catálogo y el anuncio solo guarda su llave. El precio en dólares no se guarda: se calcula en la vista `vw_listings_detail` con el tipo de cambio del día.
- **Datos incompletos.** Muchos anuncios no dicen la superficie, si están amueblados o la colonia. Esas columnas aceptan `NULL` en lugar de inventar un valor. Esto también justifica el paso a MongoDB, donde un documento simplemente no tiene ese campo.
- **Historial.** El precio de cada anuncio se guarda por corrida del scraper en `listing_prices`, así se puede ver si sube o baja.
- **Tipos de datos.** Siguen las convenciones del semestre: `INT UNSIGNED` y `SMALLINT UNSIGNED` en llaves, `BIGINT` en tablas que crecen mucho, `DECIMAL(14,2)` en dinero, `DECIMAL(9,6)` en coordenadas, `TINYINT(1)` en banderas, `ENUM` en estados y `created_at`/`updated_at` en todas las tablas.
- **Privacidad.** No se guardan teléfonos ni correos, y los agentes que publican con su nombre personal se guardan como "Agente independiente".

## Estructura de la base de datos

**22 entidades.** Son 21 del modelo más la bitácora `logs`. El detalle de cada campo está en el [diccionario de datos](docs/diccionario_datos.md).

![Diagrama ER](Diagrama%20ER.png)

| Grupo | Entidades |
|---|---|
| Ubicación | `municipalities` → `zones` (delegaciones) → `neighborhoods` (colonias) |
| Anuncio | `listings`, `property_types`, `operation_types`, `sources`, `advertisers`, `advertiser_types` |
| Amenidades (muchos a muchos) | `amenities`, `amenity_categories`, `listing_amenities` |
| Precio y moneda | `listing_prices`, `currencies`, `exchange_rates` |
| Contexto social | `minimum_wages`, `wage_zones`, `poverty_lines` |
| Extracción | `scrape_runs` |
| Usuarios y auditoría | `roles`, `app_users`, `logs` |

Cardinalidades principales:

- Un municipio tiene muchas zonas, y una zona tiene muchas colonias.
- Una colonia tiene muchos anuncios. El anuncio puede no tener colonia (FK opcional).
- Un anuncio tiene muchas amenidades y una amenidad está en muchos anuncios.
- Un anuncio tiene muchos precios en el historial, uno por corrida.

Vistas en `Creacion.sql`:

- `vw_listings_detail`: anuncio con su ubicación, anunciante, precio en dólares y precio por m².
- `vw_rent_affordability`: cada renta expresada en salarios mínimos de la ZLFN y en líneas de pobreza urbanas.

## Funciones, procesos, consultas y reportes

**`StoredProcedures.sql`: 134 procedimientos.**

- **126 de CRUD.** Son seis por cada una de las 21 entidades:

| Procedimiento | Qué hace |
|---|---|
| `sp_<tabla>_create` | Inserta un registro |
| `sp_<tabla>_update` | Actualiza un registro por su llave primaria; un parámetro `NULL` conserva el valor actual |
| `sp_<tabla>_read_all` | Consulta todos los registros |
| `sp_<tabla>_read_one` | Consulta un registro por su llave primaria |
| `sp_<tabla>_delete_one` | Elimina un registro por su llave primaria |
| `sp_<tabla>_delete_all` | Elimina todos los registros de la tabla |

  - Los de escritura van en una transacción con `ROLLBACK` y `RESIGNAL` si hay un error.
  - `update`, `read_one` y `delete_one` validan que el registro exista con `SIGNAL SQLSTATE '45000'`.
  - En la tabla puente `listing_amenities` todas las columnas son llave, así que su `update` recibe la llave actual y la nueva (`p_new_listing_id`, `p_new_amenity_id`).
  - `delete_all` usa `DELETE` y no `TRUNCATE`, para que los triggers registren en `logs` cada registro borrado. Si otra tabla tiene registros que apuntan a la que se quiere vaciar, MySQL lo impide por la llave foránea y no se borra nada; primero hay que vaciar las tablas hijas.
- **2 de procesos:**
  - `sp_listing_change_price`: cambia el precio y deja el historial.
  - `sp_listing_withdraw`: marca un anuncio como retirado.
- **6 de reportes**, con parámetros y validaciones:

| Procedimiento | Reporte |
|---|---|
| `sp_report_price_by_zone('renta')` | Precio promedio, mínimo, máximo y por m² por zona |
| `sp_report_affordable_rents(1.5)` | Rentas que cuestan como máximo N salarios mínimos |
| `sp_report_search_listings('renta', 'Centro', 10000, 25000, 2)` | Búsqueda con filtros opcionales (NULL no filtra) |
| `sp_report_price_history(1)` | Historial de precios de un anuncio con su tipo de cambio |
| `sp_report_top_amenities('renta', 10)` | Amenidades más anunciadas y precio promedio |
| `sp_report_advertiser_share('venta')` | Porcentaje de la oferta de cada anunciante |

**`Consultas.sql`: 25 consultas** que responden las preguntas del proyecto. Usan `INNER JOIN`, `LEFT JOIN` y `RIGHT JOIN`, subconsultas (también correlacionadas), CTE con `WITH`, funciones de ventana (`DENSE_RANK`, `RANK`), `GROUP BY` con `HAVING`, `CASE`, `CONCAT`, `GROUP_CONCAT` y rangos de fechas. Algunos resultados:

- La renta mediana es de **$24,324** al mes, equivalente a **1.81 salarios mínimos** mensuales de la Zona Libre de la Frontera Norte.
- El **18.7 %** de las rentas menciona un precio en dólares.
- La delegación Centro tiene la renta promedio más alta.

## Auditoría y roles

**Bitácora (`Logs.sql`).**

- La tabla `logs` registra la entidad, la fecha, la acción, el usuario y el procedimiento de cada `INSERT`, `UPDATE` y `DELETE`. Las consultas no se registran.
- Hay 63 triggers, tres por tabla (`trg_<tabla>_ai`, `_au` y `_ad`).
- El usuario es el de la conexión (`USER()`), o el que indique la aplicación con `SET @app_user = 'nombre';`.
- Cada procedimiento que modifica datos (`create`, `update`, `delete_one`, `delete_all` y los dos de procesos) guarda su nombre en la variable `@sp_actual` antes del cambio, y el trigger lo anota en la columna `procedure_name`. Si el cambio se hizo directo con SQL, esa columna queda en `NULL`. Si el procedimiento falla, la variable se limpia en el `EXIT HANDLER`.
- Un trigger adicional, `trg_listings_price_au`, guarda en `listing_prices` cada cambio manual de precio.

Ejemplo de lo que queda en `logs` después de usar los procedimientos de `currencies`:

| entity | action | user | record_id | procedure_name |
|---|---|---|---|---|
| currencies | INSERT | rloera | 3 | sp_currencies_create |
| currencies | UPDATE | rloera | 3 | sp_currencies_update |
| currencies | DELETE | rloera | 3 | sp_currencies_delete_one |

**Roles (`Roles.sql`).** Se crean tres roles nativos de MySQL y un usuario de prueba para cada uno:

| Rol | Usuario de prueba | Permisos |
|---|---|---|
| `rol_administrador` | `admin_rentas` | Todos sobre `tijuana_rentals` |
| `rol_analista` | `analista_rentas` | `SELECT` y los procedimientos de lectura y reportes |
| `rol_capturista` | `capturista_rentas` | `SELECT` y los procedimientos para registrar y actualizar anuncios; no puede borrar ni escribir directo en las tablas |

Los procedimientos `sp_<tabla>_delete_all` solo los puede ejecutar el administrador.

Prueba:

```bash
portable\mysql\bin\mysql.exe -h 127.0.0.1 -P 3309 -u analista_rentas -pAnalista_2026
```

```sql
CALL tijuana_rentals.sp_report_affordable_rents(1.5);   -- permitido
INSERT INTO tijuana_rentals.currencies (currency_code, currency_name) VALUES ('EUR', 'Euro');
-- ERROR 1142 (42000): INSERT command denied to user 'analista_rentas'@'localhost'
```

## Migración a MongoDB

El migrador (`migrador/migrador.py`) no está hecho para una sola base de datos. Lee la estructura de cualquier base de datos MySQL desde `information_schema`: sus tablas, columnas, llave primaria y llaves foráneas. Después sigue estos pasos:

1. Recorre las tablas elegidas y hace un `SELECT` de todos sus registros.
2. Convierte cada registro en un documento: un diccionario con el nombre de cada columna y su valor. Las columnas en `NULL` no se guardan.
3. Convierte los tipos que MongoDB no entiende: `DECIMAL` a `double`, `DATE` a `date`, `TIME` a texto, `BLOB` a `binData` y `SET` a arreglo.
4. Inserta los documentos por lotes de 1,000 con `insert_many` en una colección con el mismo nombre que la tabla.
5. Crea un índice único con la llave primaria (`uq_<tabla>_pk`) y un índice por cada llave foránea (`fk_<tabla>_<campo>`).
6. Guarda en la colección `contadores` el último id de cada tabla, porque MongoDB no tiene `AUTO_INCREMENT`.

| Modo | Cómo quedan las relaciones |
|---|---|
| referencias | La llave foránea se queda como número; se une con `$lookup` (como en las migraciones del semestre) |
| embebido | Además del número, el documento lleva dentro el registro relacionado, por ejemplo `listing.neighborhood` |

Resultado con `tijuana_rentals`: **22 colecciones y 8,255 documentos**. En la carpeta [`MongoDB/`](MongoDB) están las consultas equivalentes en mongosh y la explicación de cómo se tradujo el modelo.

El migrador también puede **leer las bases de datos del servidor local** y **crear una base de datos nueva** a partir de un respaldo de `mysqldump` o de un script `.sql`. Si el archivo no dice qué base de datos crea, pide un nombre. Si la base de datos ya existe, no la sobrescribe.

## Validación de la base de datos NoSQL

`migrador/validacion.py` compara MongoDB contra MySQL con cuatro revisiones:

| Revisión | Qué compara | Resultado |
|---|---|---|
| Conteos | Documentos de cada colección contra registros de cada tabla | 22 de 22 iguales |
| Registros | Registros al azar comparados campo por campo con su documento | Sin diferencias |
| Referencias | Que cada llave foránea exista en la colección relacionada | Sin referencias rotas |
| Nulos | Que los campos `NULL` de MySQL no existan en el documento | Coinciden (por ejemplo, 84 anuncios sin superficie) |

## Interfaz del migrador

Es una página web local hecha con **Flask** (`migrador/app.py`), con plantillas HTML en `migrador/templates/` y su hoja de estilos en `migrador/static/estilo.css`. Se abre sola en http://localhost:5050 al ejecutar `ejecutar.bat`. También se puede abrir a mano con `portable\python\python.exe migrador\app.py`.

El diseño toma la idea de la garita de Tijuana: los datos "cruzan" de MySQL a MongoDB, los formularios tienen casillas numeradas como un pedimento y la validación termina en un semáforo verde o rojo.

- **Barra lateral.** Tiene las cuatro secciones en el orden de trabajo y dos luces que indican si hay conexión con MySQL y con MongoDB. En "Cambiar conexión" se escriben otro host, puerto, usuario, contraseña o URI. Por defecto usa los datos de `config.py`.

| Sección | Ruta | Qué permite |
|---|---|---|
| 1. Servidor | `/servidor` | Ver las bases de datos de usuario del servidor MySQL, cuántas tablas tiene cada una y los registros de cada tabla de la base elegida |
| 2. Crear desde SQL | `/crear` | Subir un dump de `mysqldump` o un script `.sql` para crear una base de datos nueva. Si ya existe, avisa y no la sobrescribe |
| 3. Migrar | `/migrar` | Elegir la base de origen, el modo (referencias o embebido), la base destino y las tablas. Al terminar muestra los documentos por colección y un documento de ejemplo |
| 4. Validar | `/validar` | Ejecutar las cuatro revisiones. El resultado general aparece como semáforo y cada revisión en su tabla con OK o Error |

Cada ruta abre su conexión a MySQL y a MongoDB, hace su trabajo con las funciones de `migrador.py` y `validacion.py`, y la cierra al final. La migración y la validación son las mismas que se usan desde consola. La interfaz solo arma los formularios y muestra los resultados.

![Servidor](docs/capturas/migrador_1_servidor.png)

![Migración](docs/capturas/migrador_3_migrar.png)

![Validación](docs/capturas/migrador_4_validar.png)

## Estructura del repositorio

| Archivo | Contenido |
|---|---|
| `Creacion.sql` | Base de datos, 21 tablas y 2 vistas |
| `Insertar.sql` | Datos reales (8,255 registros) |
| `Logs.sql` | Tabla `logs` y 64 triggers |
| `StoredProcedures.sql` | 134 procedimientos almacenados |
| `Roles.sql` | Roles, usuarios y permisos |
| `Consultas.sql` | 25 consultas y reportes |
| `Diagrama ER.png` | Diagrama entidad-relación |
| `MongoDB/` | Consultas en mongosh y explicación de la migración |
| `migrador/` | Migrador (`migrador.py`), validación (`validacion.py`) e interfaz web (`app.py`, `templates/`, `static/`) |
| `docs/` | Diccionario de datos y capturas |
| `ejecutar.bat`, `detener.bat`, `portable.py`, `config.py` | Arranque portable |

## Autora

**Loera Ornelas Rosa Ángela**, grupo 952. Hizo el análisis y el diseño de la base de datos, los scripts SQL (creación, inserción, bitácora, procedimientos, roles y consultas), el migrador a MongoDB, la validación y la interfaz web.

Los datos de `Insertar.sql` vienen del proyecto de Programación para la Extracción de Datos, que se hizo en equipo con García Cota Jesús Antonio, Ríos Rodríguez Jesús Emilio, Rojas García Juan José y Villanueva Chávez César Gabriel.

Profesor: Christian Gandarilla.

Datos de ubicación © colaboradores de OpenStreetMap (licencia ODbL). Los anuncios pertenecen a sus anunciantes y se usan solo con fines académicos.
