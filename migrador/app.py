'''

LOERA ORNELAS ROSA ANGELA - GRUPO 952 - 27/11/2026

Interfaz gráfica del migrador de MySQL a MongoDB hecha con Flask.
Es una página web local con cuatro secciones:
1. Servidor: bases de datos del servidor MySQL con sus tablas y registros.
2. Crear desde SQL: crea una base de datos a partir de un dump o un script .sql.
3. Migrar: pasa las tablas elegidas a MongoDB en modo referencias o embebido.
4. Validar: compara MongoDB contra MySQL y muestra el semáforo de la validación.

Ejecutar desde la carpeta del proyecto con:  python migrador/app.py
y abrir http://localhost:5050

'''

import os
import sys
import json
from flask import Flask, render_template, request, redirect, url_for

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
from config import HOST, USUARIO, PASSWORD, PUERTO, BASE_DATOS, MONGO_URI
from migrador import conectar_mysql, conectar_mongo, listar_bases_datos, obtener_tablas, contar_registros, \
    migrar_base, crear_base_desde_sql
from validacion import validar_todo

PUERTO_APP = 5050
BASES_INTERNAS_MONGO = ('admin', 'config', 'local')

app = Flask(__name__)
app.config['MAX_CONTENT_LENGTH'] = 200 * 1024 * 1024  # archivos .sql de hasta 200 MB

# Datos de conexion que se pueden cambiar desde la pagina. Al iniciar se usan los de config.py
conexion_datos = {'host': HOST, 'puerto': PUERTO, 'usuario': USUARIO, 'password': PASSWORD, 'uri': MONGO_URI}

# Lo ultimo que se eligio y migro, para proponerlo en las otras secciones
ultima = {'base': BASE_DATOS, 'destino': BASE_DATOS}


# ===================== Funciones de apoyo =====================

def abrir_conexiones():
    conexion = conectar_mysql(conexion_datos['host'], conexion_datos['puerto'], conexion_datos['usuario'],
                              conexion_datos['password'])
    cliente = conectar_mongo(conexion_datos['uri'])
    return conexion, cliente


def cerrar_conexiones(conexion, cliente):
    if conexion is not None:
        conexion.close()
    if cliente is not None:
        cliente.close()


def a_texto(documento):
    # Convierte un documento de MongoDB (con ObjectId y fechas) a texto JSON con sangria
    return json.dumps(documento, default=str, indent=2, ensure_ascii=False)


def pagina(plantilla, seccion, conexion, cliente, **datos):
    # Todas las paginas reciben el estado de las conexiones para el encabezado
    return render_template(plantilla, seccion=seccion, datos=conexion_datos,
                           mysql_ok=conexion is not None, mongo_ok=cliente is not None, **datos)


# ===================== Rutas =====================

@app.route('/')
def inicio():
    return redirect(url_for('servidor'))


@app.route('/conexion', methods=['POST'])
def cambiar_conexion():
    conexion_datos['host'] = request.form.get('host', HOST).strip() or HOST
    conexion_datos['usuario'] = request.form.get('usuario', USUARIO).strip() or USUARIO
    conexion_datos['password'] = request.form.get('password', '')
    conexion_datos['uri'] = request.form.get('uri', MONGO_URI).strip() or MONGO_URI

    puerto = request.form.get('puerto', '')
    if puerto.isdigit():
        conexion_datos['puerto'] = int(puerto)

    return redirect(request.form.get('volver') or url_for('servidor'))


@app.route('/servidor')
def servidor():
    conexion, cliente = abrir_conexiones()
    bases = []
    tablas = []
    elegida = request.args.get('base', ultima['base'])

    if conexion is not None:
        bases = listar_bases_datos(conexion).to_dict('records')
        nombres = [base['base_datos'] for base in bases]
        if elegida not in nombres:
            elegida = nombres[0] if nombres else None
        if elegida:
            ultima['base'] = elegida
            for tabla in obtener_tablas(conexion, elegida):
                tablas.append({'tabla': tabla, 'registros': contar_registros(conexion, elegida, tabla)})

    total = sum(tabla['registros'] for tabla in tablas)
    respuesta = pagina('servidor.html', 'servidor', conexion, cliente,
                       bases=bases, elegida=elegida, tablas=tablas, total=total)
    cerrar_conexiones(conexion, cliente)
    return respuesta


@app.route('/crear', methods=['GET', 'POST'])
def crear():
    conexion, cliente = abrir_conexiones()
    mensaje = None
    correcto = False

    if request.method == 'POST':
        archivo = request.files.get('archivo')
        nombre = request.form.get('nombre', '').strip()
        if conexion is None:
            mensaje = 'No hay conexión con MySQL.'
        elif archivo is None or archivo.filename == '':
            mensaje = 'Elige un archivo .sql.'
        elif not archivo.filename.lower().endswith('.sql'):
            mensaje = 'El archivo debe tener extensión .sql.'
        else:
            correcto, mensaje = crear_base_desde_sql(conexion, archivo.read(), nombre or None,
                                                     conexion_datos['host'], conexion_datos['puerto'],
                                                     conexion_datos['usuario'], conexion_datos['password'])

    respuesta = pagina('crear.html', 'crear', conexion, cliente, mensaje=mensaje, correcto=correcto)
    cerrar_conexiones(conexion, cliente)
    return respuesta


@app.route('/migrar', methods=['GET', 'POST'])
def migrar():
    conexion, cliente = abrir_conexiones()
    bases = []
    tablas = []
    resumen = None
    ejemplo = None
    mensaje = None
    elegida = request.values.get('base', ultima['base'])
    modo = request.form.get('modo', 'referencias')

    if conexion is not None:
        bases = listar_bases_datos(conexion).base_datos.tolist()
        if elegida not in bases:
            elegida = bases[0] if bases else None
        if elegida:
            tablas = obtener_tablas(conexion, elegida)

    if request.method == 'POST' and request.form.get('accion') == 'migrar':
        elegidas = request.form.getlist('tablas')
        destino = request.form.get('destino', '').strip()
        if destino == '':
            destino = elegida if modo == 'referencias' else f'{elegida}_embebido'

        if cliente is None:
            mensaje = 'No hay conexión con MongoDB.'
        elif not elegidas:
            mensaje = 'Marca al menos una tabla.'
        else:
            datos_resumen = migrar_base(conexion, cliente, elegida, destino, elegidas, modo)
            if datos_resumen is None:
                mensaje = 'No se pudo migrar. Revisa la consola.'
            else:
                ultima['base'] = elegida
                ultima['destino'] = destino
                resumen = {
                    'base': elegida, 'destino': destino, 'modo': modo,
                    'tablas': datos_resumen.to_dict('records'),
                    'documentos': int(datos_resumen.documentos_mongo.sum()),
                    'segundos': round(float(datos_resumen.segundos.sum()), 2)
                }
                # De ejemplo se muestra el documento con mas campos, porque es el que mejor se ve
                for tabla in elegidas:
                    documento = cliente[destino][tabla].find_one()
                    if documento is not None and (ejemplo is None or len(documento) > ejemplo['campos']):
                        ejemplo = {'coleccion': tabla, 'campos': len(documento), 'texto': a_texto(documento)}

    respuesta = pagina('migrar.html', 'migrar', conexion, cliente, bases=bases, elegida=elegida, tablas=tablas,
                       modo=modo, resumen=resumen, ejemplo=ejemplo, mensaje=mensaje)
    cerrar_conexiones(conexion, cliente)
    return respuesta


@app.route('/validar', methods=['GET', 'POST'])
def validar():
    conexion, cliente = abrir_conexiones()
    bases_mysql = []
    bases_mongo = []
    resultados = None
    mensaje = None

    if conexion is not None:
        bases_mysql = listar_bases_datos(conexion).base_datos.tolist()
    if cliente is not None:
        bases_mongo = [base for base in cliente.list_database_names() if base not in BASES_INTERNAS_MONGO]

    origen = request.form.get('origen', ultima['base'])
    destino = request.form.get('destino', ultima['destino'])
    muestra = request.form.get('muestra', '5')
    muestra = int(muestra) if muestra.isdigit() and 1 <= int(muestra) <= 50 else 5

    if request.method == 'POST':
        if conexion is None or cliente is None:
            mensaje = 'Se necesita conexión con MySQL y con MongoDB.'
        elif origen not in bases_mysql or destino not in bases_mongo:
            mensaje = 'Elige una base de datos de origen y una de destino.'
        else:
            colecciones = cliente[destino].list_collection_names()
            tablas = [tabla for tabla in obtener_tablas(conexion, origen) if tabla in colecciones]
            if not tablas:
                mensaje = f'"{origen}" y "{destino}" no tienen tablas y colecciones en común.'
            else:
                datos = validar_todo(conexion, origen, cliente[destino], tablas, muestra)
                errores = 0
                for df in datos.values():
                    if not df.empty:
                        errores += int((df.estado == 'Error').sum())
                resultados = {
                    'tablas': len(tablas), 'errores': errores,
                    'conteos': datos['conteos'].to_dict('records'),
                    'registros': datos['registros'].to_dict('records'),
                    'referencias': datos['referencias'].to_dict('records'),
                    'nulos': datos['nulos'].to_dict('records')
                }

    respuesta = pagina('validar.html', 'validar', conexion, cliente, bases_mysql=bases_mysql,
                       bases_mongo=bases_mongo, origen=origen, destino=destino, muestra=muestra,
                       resultados=resultados, mensaje=mensaje)
    cerrar_conexiones(conexion, cliente)
    return respuesta


if __name__ == '__main__':
    print(f'Migrador abierto en http://localhost:{PUERTO_APP}  (Ctrl + C para cerrar)')
    app.run(host='127.0.0.1', port=PUERTO_APP, debug=False)
