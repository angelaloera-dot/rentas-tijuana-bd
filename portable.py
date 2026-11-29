'''

LOERA ORNELAS ROSA ANGELA - GRUPO 952 - 15/11/2026

Arranque portable del proyecto. Descarga MySQL, MongoDB y mongosh dentro de la carpeta portable/,
inicia MySQL y MongoDB en los puertos de config.py y la primera vez carga la base de datos
tijuana_rentals con los scripts del proyecto, en orden. Así el proyecto funciona en Windows sin
instalar nada. La migración a MongoDB no se hace aquí: se hace desde la app del migrador.

Uso:
    python portable.py iniciar
    python portable.py detener
    python portable.py estado

'''

import os
import sys
import time
import shutil
import zipfile
import subprocess
import requests
from mysql.connector import connect, Error
from pymongo import MongoClient
from pymongo.errors import PyMongoError
from config import USUARIO, PASSWORD, PUERTO, BASE_DATOS, MONGO_URI

CARPETA = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'portable')
DESCARGAS = os.path.join(CARPETA, 'descargas')

MYSQL_VERSION = '8.4.13'
MYSQL_URL = f'https://cdn.mysql.com/Downloads/MySQL-8.4/mysql-{MYSQL_VERSION}-winx64.zip'
MYSQL_CARPETA = os.path.join(CARPETA, 'mysql')
MYSQL_BIN = os.path.join(MYSQL_CARPETA, 'bin')
MYSQL_DATOS = os.path.join(CARPETA, 'mysql-data')

MONGO_VERSION = '9.0.8'
MONGO_URL = f'https://fastdl.mongodb.org/windows/mongodb-windows-x86_64-{MONGO_VERSION}.zip'
MONGO_CARPETA = os.path.join(CARPETA, 'mongodb')
MONGO_DATOS = os.path.join(CARPETA, 'mongo-data')
MONGO_PUERTO = int(MONGO_URI.rsplit(':', 1)[1])

MONGOSH_VERSION = '2.14.2'
MONGOSH_URL = f'https://github.com/mongodb-js/mongosh/releases/download/v{MONGOSH_VERSION}/mongosh-{MONGOSH_VERSION}-win32-x64.zip'
MONGOSH_CARPETA = os.path.join(CARPETA, 'mongosh')

# Scripts que se cargan la primera vez, en este orden
SCRIPTS = ['Creacion.sql', 'Insertar.sql', 'Logs.sql', 'StoredProcedures.sql', 'Roles.sql']

# Librerias de Visual C++ que necesitan MySQL y MongoDB. Si Windows no las tiene, se copian del Python portable.
DLLS = ['vcruntime140.dll', 'vcruntime140_1.dll', 'msvcp140.dll']


def descargar(url, destino):
    if os.path.exists(destino) and os.path.getsize(destino) > 0:
        print(f'Ya existe {os.path.basename(destino)}, no se vuelve a descargar.')
        return True

    print(f'Descargando {os.path.basename(destino)} (solo la primera vez, puede tardar) ...')
    response = requests.get(url, stream=True)
    if response.status_code != 200:
        print(f'Error al descargar {url}: {response.status_code}')
        return False

    temporal = destino + '.parcial'
    descargado = 0
    with open(temporal, 'wb') as archivo:
        for bloque in response.iter_content(chunk_size=1024 * 1024):
            archivo.write(bloque)
            descargado += len(bloque)
            if descargado % (100 * 1024 * 1024) < 1024 * 1024:
                print(f'  {descargado // (1024 * 1024)} MB')

    os.replace(temporal, destino)
    return True


def extraer(archivo_zip, destino):
    print(f'Extrayendo {os.path.basename(archivo_zip)} ...')
    with zipfile.ZipFile(archivo_zip) as comprimido:
        for info in comprimido.infolist():
            # Se quita la carpeta principal del zip (por ejemplo mysql-8.4.13-winx64/)
            partes = info.filename.split('/', 1)
            if len(partes) < 2 or partes[1] == '' or info.filename.endswith('/'):
                continue

            ruta = partes[1]
            if ruta.endswith('.pdb') or '/debug/' in ruta:  # archivos de depuracion que no se ocupan
                continue

            salida = os.path.join(destino, ruta)
            os.makedirs(os.path.dirname(salida), exist_ok=True)
            with comprimido.open(info) as origen, open(salida, 'wb') as copia:
                shutil.copyfileobj(origen, copia)


def copiar_dlls(carpeta_bin):
    carpeta_python = os.path.dirname(sys.executable)
    for dll in DLLS:
        en_windows = os.path.join(os.environ.get('WINDIR', 'C:\\Windows'), 'System32', dll)
        en_python = os.path.join(carpeta_python, dll)
        if not os.path.exists(en_windows) and os.path.exists(en_python):
            shutil.copy(en_python, carpeta_bin)


def preparar(nombre, url, carpeta, ejecutable):
    if os.path.exists(os.path.join(carpeta, 'bin', ejecutable)):
        return True
    archivo = os.path.join(DESCARGAS, url.rsplit('/', 1)[1])
    if not descargar(url, archivo):
        print(f'No se pudo descargar {nombre}.')
        return False
    extraer(archivo, carpeta)
    copiar_dlls(os.path.join(carpeta, 'bin'))
    return True


# ===================== MySQL =====================

def conectar(password=PASSWORD):
    try:
        return connect(host='127.0.0.1', user=USUARIO, password=password, port=PUERTO)
    except Error:
        return None


def mysql_activo():
    for password in (PASSWORD, ''):
        conexion = conectar(password)
        if conexion is not None:
            conexion.close()
            return True
    return False


def iniciar_mysql():
    mysqld = os.path.join(MYSQL_BIN, 'mysqld.exe')

    if not os.path.exists(MYSQL_DATOS):
        print('Inicializando la carpeta de datos de MySQL ...')
        resultado = subprocess.run(
            [mysqld, '--initialize-insecure', f'--basedir={MYSQL_CARPETA}', f'--datadir={MYSQL_DATOS}', '--console'],
            capture_output=True, text=True
        )
        if resultado.returncode != 0:
            print('No se pudo inicializar MySQL.')
            print(resultado.stderr)
            shutil.rmtree(MYSQL_DATOS, ignore_errors=True)
            return False

    if mysql_activo():
        print(f'MySQL ya está activo en el puerto {PUERTO}.')
        return True

    print(f'Iniciando MySQL en el puerto {PUERTO} ...')
    log = open(os.path.join(CARPETA, 'mysql.log'), 'a')
    subprocess.Popen(
        [mysqld, f'--basedir={MYSQL_CARPETA}', f'--datadir={MYSQL_DATOS}', f'--port={PUERTO}', '--mysqlx=OFF', '--console'],
        stdout=log, stderr=log,
        creationflags=subprocess.DETACHED_PROCESS | subprocess.CREATE_NEW_PROCESS_GROUP
    )

    for intento in range(60):
        if mysql_activo():
            return True
        time.sleep(1)

    print('MySQL no respondió. Revisa portable/mysql.log')
    return False


def asegurar_password():
    conexion = conectar()
    if conexion is not None:
        conexion.close()
        return True

    # Recien inicializado, root no tiene contraseña. Se le pone la de config.py
    conexion = conectar('')
    if conexion is None:
        print('No se pudo entrar a MySQL con la contraseña de config.py.')
        return False

    cursor = conexion.cursor()
    cursor.execute(f"ALTER USER '{USUARIO}'@'localhost' IDENTIFIED BY '{PASSWORD}'")
    conexion.close()
    return True


def existe_base_datos(nombre):
    conexion = conectar()
    cursor = conexion.cursor()
    cursor.execute('SHOW DATABASES LIKE %s', (nombre,))
    existe = cursor.fetchone() is not None
    conexion.close()
    return existe


def ejecutar_script(ruta, base_datos=None):
    cliente = os.path.join(MYSQL_BIN, 'mysql.exe')
    comando = [cliente, '--host=127.0.0.1', f'--port={PUERTO}', f'--user={USUARIO}', f'--password={PASSWORD}',
               '--default-character-set=utf8mb4']
    if base_datos:
        comando.append(base_datos)

    with open(ruta, 'rb') as archivo:
        resultado = subprocess.run(comando, stdin=archivo, capture_output=True)

    errores = resultado.stderr.decode('utf-8', errors='replace')
    errores = errores.replace('mysql: [Warning] Using a password on the command line interface can be insecure.', '').strip()
    if resultado.returncode != 0:
        print(f'Error al ejecutar {ruta}:')
        print(errores)
        return False, errores
    return True, errores


def cargar_base_datos():
    if existe_base_datos(BASE_DATOS):
        print(f'La base de datos {BASE_DATOS} ya está cargada.')
        return True

    for script in SCRIPTS:
        print(f'Cargando {script} ...')
        correcto, errores = ejecutar_script(script)
        if not correcto:
            return False

    print(f'Base de datos {BASE_DATOS} cargada.')
    return True


# ===================== MongoDB =====================

def mongo_activo():
    try:
        cliente = MongoClient(MONGO_URI, serverSelectionTimeoutMS=1000)
        cliente.admin.command('ping')
        cliente.close()
        return True
    except PyMongoError:
        return False


def iniciar_mongodb():
    if mongo_activo():
        print(f'MongoDB ya está activo en el puerto {MONGO_PUERTO}.')
        return True

    os.makedirs(MONGO_DATOS, exist_ok=True)
    print(f'Iniciando MongoDB en el puerto {MONGO_PUERTO} ...')
    log = os.path.join(CARPETA, 'mongodb.log')
    subprocess.Popen(
        [os.path.join(MONGO_CARPETA, 'bin', 'mongod.exe'), f'--dbpath={MONGO_DATOS}', f'--port={MONGO_PUERTO}',
         '--bind_ip=127.0.0.1', f'--logpath={log}', '--logappend'],
        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
        creationflags=subprocess.DETACHED_PROCESS | subprocess.CREATE_NEW_PROCESS_GROUP
    )

    for intento in range(60):
        if mongo_activo():
            return True
        time.sleep(1)

    print('MongoDB no respondió. Revisa portable/mongodb.log')
    return False


# ===================== Acciones =====================

def iniciar():
    if not preparar('MySQL', MYSQL_URL, MYSQL_CARPETA, 'mysqld.exe'):
        return False
    if not preparar('MongoDB', MONGO_URL, MONGO_CARPETA, 'mongod.exe'):
        return False
    if not preparar('mongosh', MONGOSH_URL, MONGOSH_CARPETA, 'mongosh.exe'):
        return False

    if not iniciar_mysql():
        return False
    if not asegurar_password():
        return False
    if not cargar_base_datos():
        return False
    return iniciar_mongodb()


def detener():
    if mysql_activo():
        subprocess.run(
            [os.path.join(MYSQL_BIN, 'mysqladmin.exe'), '--host=127.0.0.1', f'--port={PUERTO}',
             f'--user={USUARIO}', f'--password={PASSWORD}', 'shutdown'],
            capture_output=True
        )
        print('MySQL detenido.')
    else:
        print('MySQL no está activo.')

    if mongo_activo():
        try:
            cliente = MongoClient(MONGO_URI, serverSelectionTimeoutMS=2000)
            cliente.admin.command('shutdown')
        except PyMongoError:
            pass  # al apagarse, MongoDB corta la conexion y pymongo lo marca como error
        print('MongoDB detenido.')
    else:
        print('MongoDB no está activo.')


def estado():
    print(f'MySQL: activo en el puerto {PUERTO}' if mysql_activo() else 'MySQL: detenido')
    print(f'MongoDB: activo en el puerto {MONGO_PUERTO}' if mongo_activo() else 'MongoDB: detenido')


if __name__ == '__main__':
    os.chdir(os.path.dirname(os.path.abspath(__file__)))
    os.makedirs(DESCARGAS, exist_ok=True)

    accion = sys.argv[1] if len(sys.argv) > 1 else 'iniciar'

    if accion == 'iniciar':
        if not iniciar():
            sys.exit(1)

    elif accion == 'detener':
        detener()

    elif accion == 'estado':
        estado()

    else:
        print('Acción no válida. Usa: iniciar, detener o estado.')
