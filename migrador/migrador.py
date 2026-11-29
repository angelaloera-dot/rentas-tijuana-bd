'''

LOERA ORNELAS ROSA ANGELA - GRUPO 952 - 15/11/2026

Migrador de MySQL a MongoDB. Funciona con cualquier base de datos MySQL porque lee su estructura
de information_schema (tablas, columnas, llave primaria y llaves foráneas).

Proceso:
1. Se consultan las tablas de la base de datos elegida.
2. Por cada tabla se hace un SELECT de todos sus registros.
3. Cada registro se convierte en un documento: un diccionario con el nombre de cada columna y su
   valor. Las columnas en NULL no se guardan, porque en MongoDB un documento puede no tener un campo.
4. Los documentos se insertan por lotes en una colección con el mismo nombre de la tabla.

Hay dos modos:
- referencias: las llaves foráneas se quedan como números, igual que en MySQL ($lookup para unirlas).
- embebido: además del número, se agrega el documento de la tabla relacionada dentro del documento.

También se pueden crear bases de datos en MySQL a partir de un dump o de un script .sql.

'''

import os
import re
import time
import datetime
import decimal
import subprocess
import pandas as pd
from mysql.connector import connect, Error
from pymongo import MongoClient
from pymongo.errors import PyMongoError
from bson.binary import Binary

BASES_SISTEMA = ('information_schema', 'mysql', 'performance_schema', 'sys')
CLIENTE_MYSQL = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', 'portable', 'mysql', 'bin', 'mysql.exe'))
LOTE = 1000  # documentos por cada insert_many


# ===================== Conexiones =====================

def conectar_mysql(host, puerto, usuario, password, base_datos=None):
    try:
        return connect(host=host, port=int(puerto), user=usuario, password=password, database=base_datos)
    except Error as e:
        print(f'Error de conexión con MySQL: {e}')
        return None


def conectar_mongo(uri):
    try:
        cliente = MongoClient(uri, serverSelectionTimeoutMS=3000)
        cliente.admin.command('ping')
        return cliente
    except PyMongoError as e:
        print(f'Error de conexión con MongoDB: {e}')
        return None


# ===================== Lectura de la estructura =====================

def listar_bases_datos(conexion):
    cursor = conexion.cursor()
    cursor.execute('SHOW DATABASES')
    data = {'base_datos': [], 'tablas': []}
    for (nombre,) in cursor.fetchall():
        if nombre not in BASES_SISTEMA:
            data['base_datos'].append(nombre)
            data['tablas'].append(len(obtener_tablas(conexion, nombre)))
    return pd.DataFrame(data)


def obtener_tablas(conexion, base_datos):
    cursor = conexion.cursor()
    cursor.execute("""
        SELECT table_name
        FROM information_schema.tables
        WHERE table_schema = %s AND table_type = 'BASE TABLE'
        ORDER BY table_name
    """, (base_datos,))
    return [fila[0] for fila in cursor.fetchall()]


def contar_registros(conexion, base_datos, tabla):
    cursor = conexion.cursor()
    cursor.execute(f'SELECT COUNT(*) FROM `{base_datos}`.`{tabla}`')
    return cursor.fetchone()[0]


def obtener_columnas(conexion, base_datos, tabla):
    cursor = conexion.cursor()
    cursor.execute("""
        SELECT column_name, data_type, column_type, is_nullable, extra
        FROM information_schema.columns
        WHERE table_schema = %s AND table_name = %s
        ORDER BY ordinal_position
    """, (base_datos, tabla))
    columnas = []
    for nombre, tipo, tipo_completo, nulo, extra in cursor.fetchall():
        columnas.append({'nombre': nombre, 'tipo': tipo, 'tipo_completo': tipo_completo,
                         'nulo': nulo == 'YES', 'auto_incremento': 'auto_increment' in extra})
    return columnas


def obtener_llave_primaria(conexion, base_datos, tabla):
    cursor = conexion.cursor()
    cursor.execute("""
        SELECT column_name
        FROM information_schema.key_column_usage
        WHERE table_schema = %s AND table_name = %s AND constraint_name = 'PRIMARY'
        ORDER BY ordinal_position
    """, (base_datos, tabla))
    return [fila[0] for fila in cursor.fetchall()]


def obtener_llaves_foraneas(conexion, base_datos):
    cursor = conexion.cursor()
    cursor.execute("""
        SELECT table_name, column_name, referenced_table_name, referenced_column_name
        FROM information_schema.key_column_usage
        WHERE table_schema = %s AND referenced_table_name IS NOT NULL
        ORDER BY table_name, column_name
    """, (base_datos,))
    llaves = []
    for tabla, columna, tabla_ref, columna_ref in cursor.fetchall():
        llaves.append({'tabla': tabla, 'columna': columna, 'tabla_ref': tabla_ref, 'columna_ref': columna_ref})
    return llaves


# ===================== Conversion de registros a documentos =====================

def convertir_valor(valor):
    # MongoDB no entiende algunos tipos de Python que regresa mysql.connector
    if isinstance(valor, decimal.Decimal):
        return float(valor)
    if isinstance(valor, datetime.datetime):
        return valor
    if isinstance(valor, datetime.date):
        return datetime.datetime(valor.year, valor.month, valor.day)
    if isinstance(valor, (datetime.timedelta, datetime.time)):
        return str(valor)  # columnas TIME
    if isinstance(valor, (bytes, bytearray)):
        return Binary(bytes(valor))
    if isinstance(valor, set):
        return sorted(valor)  # columnas SET
    return valor


def crear_documento(nombres, fila):
    documento = {}
    for nombre, valor in zip(nombres, fila):
        if valor is None:
            continue  # el campo no se guarda: es el dato incompleto
        documento[nombre] = convertir_valor(valor)
    return documento


def leer_documentos(conexion, base_datos, tabla):
    cursor = conexion.cursor()
    cursor.execute(f'SELECT * FROM `{base_datos}`.`{tabla}`')
    nombres = cursor.column_names
    documentos = []
    for fila in cursor.fetchall():
        documentos.append(crear_documento(nombres, fila))
    return documentos


def nombre_embebido(columna):
    # zone_id -> zone, registered_by_user_id -> registered_by_user
    if columna.endswith('_id'):
        return columna[:-3]
    return columna + '_doc'


def cargar_padres(conexion, base_datos, llaves):
    # Documentos de las tablas referenciadas, por su llave: {tabla: {valor_llave: documento}}
    padres = {}
    for llave in llaves:
        tabla_ref = llave['tabla_ref']
        columna_ref = llave['columna_ref']
        if (tabla_ref, columna_ref) in padres:
            continue
        indice = {}
        for documento in leer_documentos(conexion, base_datos, tabla_ref):
            if columna_ref in documento:
                indice[documento[columna_ref]] = documento
        padres[(tabla_ref, columna_ref)] = indice
    return padres


# ===================== Migracion =====================

def crear_indices(coleccion, tabla, llave_primaria, llaves_tabla):
    if llave_primaria:
        campos = [(columna, 1) for columna in llave_primaria]
        coleccion.create_index(campos, unique=True, name=f'uq_{tabla}_pk')
    for llave in llaves_tabla:
        coleccion.create_index([(llave['columna'], 1)], name=f"fk_{tabla}_{llave['columna']}")


def migrar_tabla(conexion, base_datos, db_mongo, tabla, modo, llaves, padres):
    inicio = time.time()
    llave_primaria = obtener_llave_primaria(conexion, base_datos, tabla)
    llaves_tabla = [llave for llave in llaves if llave['tabla'] == tabla]
    documentos = leer_documentos(conexion, base_datos, tabla)

    if modo == 'embebido':
        for documento in documentos:
            for llave in llaves_tabla:
                valor = documento.get(llave['columna'])
                padre = padres.get((llave['tabla_ref'], llave['columna_ref']), {}).get(valor)
                if padre is not None:
                    documento[nombre_embebido(llave['columna'])] = dict(padre)

    coleccion = db_mongo[tabla]
    coleccion.drop()  # si ya se habia migrado antes, se reemplaza
    for i in range(0, len(documentos), LOTE):
        coleccion.insert_many(documentos[i:i + LOTE])

    crear_indices(coleccion, tabla, llave_primaria, llaves_tabla)

    # La coleccion contadores sustituye al AUTO_INCREMENT de MySQL
    columnas = obtener_columnas(conexion, base_datos, tabla)
    auto = [columna['nombre'] for columna in columnas if columna['auto_incremento']]
    if auto and documentos:
        maximo = max(documento.get(auto[0], 0) for documento in documentos)
        db_mongo['contadores'].update_one({'_id': tabla}, {'$set': {'seq': maximo}}, upsert=True)

    return {
        'tabla': tabla,
        'registros_mysql': contar_registros(conexion, base_datos, tabla),
        'documentos_mongo': coleccion.count_documents({}),
        'segundos': round(time.time() - inicio, 2)
    }


def migrar_base(conexion, cliente_mongo, base_datos, base_mongo=None, tablas=None, modo='referencias', avance=None):
    if modo not in ('referencias', 'embebido'):
        print('El modo debe ser referencias o embebido.')
        return None

    todas = obtener_tablas(conexion, base_datos)
    if tablas is None:
        tablas = todas
    tablas = [tabla for tabla in tablas if tabla in todas]
    if not tablas:
        print('No hay tablas para migrar.')
        return None

    db_mongo = cliente_mongo[base_mongo or base_datos]
    llaves = obtener_llaves_foraneas(conexion, base_datos)
    padres = cargar_padres(conexion, base_datos, llaves) if modo == 'embebido' else {}

    resumen = []
    for i, tabla in enumerate(tablas):
        resultado = migrar_tabla(conexion, base_datos, db_mongo, tabla, modo, llaves, padres)
        resumen.append(resultado)
        print(f"{tabla}: {resultado['documentos_mongo']} documentos")
        if avance is not None:
            avance(i + 1, len(tablas), tabla)

    # Se guarda como se hizo la migracion, para que la validacion sepa el modo
    db_mongo['migraciones'].insert_one({'base_mysql': base_datos, 'modo': modo, 'tablas': tablas,
                                        'fecha': datetime.datetime.now()})
    return pd.DataFrame(resumen)


# ===================== Crear una base de datos desde un archivo .sql =====================

def nombre_en_script(texto):
    # Busca "CREATE DATABASE nombre" (tambien el formato de mysqldump) o "USE nombre"
    creacion = re.search(r'CREATE\s+DATABASE\s+(?:/\*!\d+\s+)?(?:IF\s+NOT\s+EXISTS\s+)?(?:\*/\s*)?`?(\w+)`?', texto, re.I)
    if creacion:
        return creacion.group(1), True
    uso = re.search(r'^\s*USE\s+`?(\w+)`?\s*;', texto, re.I | re.M)
    if uso:
        return uso.group(1), False
    return None, False


def crear_base_desde_sql(conexion, contenido, nombre=None, host='127.0.0.1', puerto=3309, usuario='root', password=''):
    texto = contenido.decode('utf-8', errors='replace')
    nombre_script, crea_base = nombre_en_script(texto)

    if nombre_script is None and not nombre:
        return False, 'El archivo no dice qué base de datos crea. Escribe un nombre para la nueva base de datos.'
    if nombre_script is not None and nombre and nombre != nombre_script:
        return False, f'El archivo trabaja con la base de datos "{nombre_script}". Deja el nombre vacío o escribe ese mismo.'

    destino = nombre_script or nombre
    if not re.fullmatch(r'\w+', destino):
        return False, 'El nombre solo puede tener letras, números y guion bajo.'

    existentes = listar_bases_datos(conexion).base_datos.tolist()
    if destino in existentes:
        return False, f'La base de datos "{destino}" ya existe. No se sobrescribió.'

    if not os.path.exists(CLIENTE_MYSQL):
        return False, 'No se encontró el cliente de MySQL portable. Ejecuta primero ejecutar.bat.'

    cursor = conexion.cursor()
    if not crea_base:
        cursor.execute(f'CREATE DATABASE `{destino}`')

    comando = [CLIENTE_MYSQL, f'--host={host}', f'--port={puerto}', f'--user={usuario}', f'--password={password}',
               '--default-character-set=utf8mb4']
    if not crea_base:
        comando.append(destino)

    resultado = subprocess.run(comando, input=contenido, capture_output=True)
    errores = resultado.stderr.decode('utf-8', errors='replace')
    errores = errores.replace('mysql: [Warning] Using a password on the command line interface can be insecure.', '').strip()

    if resultado.returncode != 0:
        return False, f'MySQL marcó un error al ejecutar el archivo:\n{errores}'

    tablas = len(obtener_tablas(conexion, destino))
    return True, f'Base de datos "{destino}" creada con {tablas} tablas.'


if __name__ == '__main__':
    import sys
    sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..'))
    from config import HOST, USUARIO, PASSWORD, PUERTO, BASE_DATOS, MONGO_URI, MONGO_BASE

    conexion = conectar_mysql(HOST, PUERTO, USUARIO, PASSWORD)
    cliente = conectar_mongo(MONGO_URI)
    if conexion is not None and cliente is not None:
        print(listar_bases_datos(conexion))
        print(migrar_base(conexion, cliente, BASE_DATOS, MONGO_BASE))
        conexion.close()
