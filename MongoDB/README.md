# Vivienda en Tijuana en MongoDB

Migración de `tijuana_rentals` de MySQL a MongoDB. A diferencia de las migraciones del semestre, aquí los documentos no se escriben a mano en un `Insertar.js`: los crea el migrador de Python (`migrador/migrador.py`) leyendo directamente la base de datos MySQL.

| Orden | Script o herramienta | Equivale a | Qué hace |
|---|---|---|---|
| 1 | App del migrador, pestaña **Migrar** | `Creacion.sql` + `Insertar.sql` | Crea una colección por tabla, inserta los documentos y crea los índices |
| 2 | App del migrador, pestaña **Validar** | — | Compara MongoDB contra MySQL |
| 3 | `Consultas.js` | `Consultas.sql` | Diez consultas con `aggregate` y `$lookup` |

## Cómo ejecutarlos

Primero se levantan los servidores con `ejecutar.bat` y se migra desde la app (http://localhost:5050). Para la consulta Q10 hay que migrar también en modo **embebido**. Después:

```bash
portable\mongosh\bin\mongosh.exe --port 27019 --file MongoDB\Consultas.js
```

Para empezar de cero:

```bash
portable\mongosh\bin\mongosh.exe --port 27019 --eval "db.getSiblingDB('tijuana_rentals').dropDatabase()"
```

## Colecciones y documentos

| Colección | Documentos | Contenido |
|---|---:|---|
| `listings` | 887 | Anuncios de renta y venta |
| `listing_amenities` | 5,906 | Relación anuncio-amenidad |
| `listing_prices` | 887 | Historial de precios |
| `exchange_rates` | 219 | Tipo de cambio FIX de Banxico |
| `neighborhoods` | 175 | Colonias con coordenadas |
| `advertisers` | 52 | Anunciantes |
| `amenities` | 45 | Catálogo de amenidades |
| `poverty_lines` | 22 | Líneas de pobreza de INEGI |
| `minimum_wages` | 16 | Salarios mínimos de CONASAMI |
| 12 colecciones de catálogos | 46 | Municipios, zonas, tipos, monedas, roles, usuarios, corridas, etc. |
| `logs` | 0 | Bitácora (crece cuando se usan los procedimientos en MySQL) |
| `contadores` | 20 | Último id de cada colección con datos que en MySQL tenía `AUTO_INCREMENT` |
| `migraciones` | 1 por migración | Registro de cada migración hecha con la app |

## Tipos de datos

| MySQL | Se guarda como |
|---|---|
| `INT`, `SMALLINT`, `BIGINT`, `TINYINT` | `int` / `long` |
| `DECIMAL` | `double` |
| `VARCHAR`, `CHAR`, `TEXT`, `ENUM` | `string` |
| `DATE` | `date` (a las 00:00) |
| `DATETIME`, `TIMESTAMP` | `date` |
| `TIME` | `string` (`"HH:MM:SS"`) |
| `BLOB`, `BINARY` | `binData` |
| `SET` | `array` |
| `NULL` | el campo no se guarda |

## Cómo se tradujo el modelo

- **Tablas:** cada tabla es una colección con el mismo nombre y los mismos nombres de campo.
- **Llave primaria:** se queda en su propio campo (`listing_id`, `zone_id`) con un índice único `uq_<tabla>_pk`. El `_id` es el `ObjectId` que pone MongoDB.
- **Llaves compuestas:** en `listing_amenities` el índice único es compuesto (`listing_id`, `amenity_id`).
- **Llaves foráneas:** en modo referencias se quedan como número y se unen con `$lookup`. En modo embebido, además se copia el documento relacionado dentro, por ejemplo `neighborhood`, `property_type` o `currency` dentro de cada anuncio.
- **Índices:** uno por cada llave foránea (`fk_<tabla>_<campo>`) para que `$lookup` sea rápido.
- **`AUTO_INCREMENT`:** se sustituye con la colección `contadores`, que guarda el último id de cada colección.
- **Datos incompletos:** si un anuncio no tiene superficie, colonia o recámaras, el documento no tiene ese campo. En MySQL la columna existe con `NULL`; en MongoDB el documento es más corto (se consulta con `$exists: false`, ver Q09).

## Diferencias con MySQL

- **Sin restricciones del esquema:** MongoDB no revisa los `CHECK`, los `NOT NULL` ni que las llaves foráneas existan. Por eso se hace la validación después de migrar.
- **Sin triggers ni procedimientos:** la bitácora y los procedimientos se quedan en MySQL, que es la base de datos donde se capturan los cambios. MongoDB se usa para consultar.
- **Modo embebido:** repite información (la misma colonia aparece dentro de muchos anuncios), pero permite consultar sin `$lookup`. Si una colonia cambia de nombre, hay que actualizarla en todos los documentos.

## Origen de los datos

Los datos son los mismos de MySQL. Los anuncios vienen del web scraping del portal Mitula (15 de noviembre de 2026). El tipo de cambio es de la API de Banxico, las ubicaciones de OpenStreetMap, los salarios mínimos de CONASAMI y las líneas de pobreza de INEGI.
