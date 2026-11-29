'''

LOERA ORNELAS ROSA ANGELA - GRUPO 952 - 15/11/2026

Validación de la base de datos migrada a MongoDB. Compara lo que quedó en MongoDB contra MySQL
con revisiones sencillas:

1. Conteos: cada colección debe tener los mismos documentos que registros tiene su tabla.
2. Registros: se toman algunos registros al azar y se compara campo por campo con su documento.
3. Referencias: cada llave foránea de un documento debe existir en la colección relacionada.
4. Nulos: los campos que en MySQL estaban en NULL no deben existir en el documento.

'''

import pandas as pd
from migrador import obtener_tablas, obtener_llave_primaria, obtener_llaves_foraneas, obtener_columnas, \
    contar_registros, convertir_valor


def comparar_conteos(conexion, base_datos, db_mongo, tablas=None):
    if tablas is None:
        tablas = obtener_tablas(conexion, base_datos)

    data = {'tabla': [], 'registros_mysql': [], 'documentos_mongo': [], 'estado': []}
    for tabla in tablas:
        conteo_mysql = contar_registros(conexion, base_datos, tabla)
        conteo_mongo = db_mongo[tabla].count_documents({})
        data['tabla'].append(tabla)
        data['registros_mysql'].append(conteo_mysql)
        data['documentos_mongo'].append(conteo_mongo)
        if conteo_mysql != conteo_mongo:
            data['estado'].append('Error')
        else:
            data['estado'].append('OK')
    return pd.DataFrame(data)


def iguales(valor_mysql, valor_mongo):
    valor_mysql = convertir_valor(valor_mysql)
    if isinstance(valor_mysql, float) and isinstance(valor_mongo, (int, float)):
        return round(valor_mysql, 4) == round(float(valor_mongo), 4)
    if hasattr(valor_mongo, 'replace') and hasattr(valor_mysql, 'microsecond'):
        # MongoDB guarda las fechas con milisegundos, MySQL puede tener microsegundos
        return abs((valor_mysql - valor_mongo.replace(tzinfo=None)).total_seconds()) < 0.001
    return valor_mysql == valor_mongo


def comparar_registros(conexion, base_datos, db_mongo, tabla, muestra=5):
    llave = obtener_llave_primaria(conexion, base_datos, tabla)
    if not llave:
        return {'tabla': tabla, 'revisados': 0, 'diferencias': 0, 'estado': 'Sin llave primaria', 'detalle': ''}

    cursor = conexion.cursor()
    cursor.execute(f'SELECT * FROM `{base_datos}`.`{tabla}` ORDER BY RAND() LIMIT {int(muestra)}')
    nombres = cursor.column_names
    filas = cursor.fetchall()

    diferencias = []
    for fila in filas:
        registro = dict(zip(nombres, fila))
        filtro = {columna: convertir_valor(registro[columna]) for columna in llave}
        documento = db_mongo[tabla].find_one(filtro)

        if documento is None:
            diferencias.append(f'No existe el documento {filtro}')
            continue

        for columna, valor in registro.items():
            if valor is None:
                continue
            if columna not in documento:
                diferencias.append(f'{filtro}: falta el campo {columna}')
            elif not iguales(valor, documento[columna]):
                diferencias.append(f'{filtro}: {columna} es distinto ({valor} / {documento[columna]})')

    return {
        'tabla': tabla,
        'revisados': len(filas),
        'diferencias': len(diferencias),
        'estado': 'OK' if not diferencias else 'Error',
        'detalle': '; '.join(diferencias[:3])
    }


def revisar_referencias(conexion, base_datos, db_mongo):
    data = {'tabla': [], 'campo': [], 'referencia': [], 'valores_revisados': [], 'sin_referencia': [], 'estado': []}
    for llave in obtener_llaves_foraneas(conexion, base_datos):
        valores = db_mongo[llave['tabla']].distinct(llave['columna'])
        existentes = set(db_mongo[llave['tabla_ref']].distinct(llave['columna_ref']))

        faltantes = 0
        revisados = 0
        for valor in valores:
            if valor is None:  # documentos sin el campo (la llave venia en NULL)
                continue
            revisados += 1
            if valor not in existentes:
                faltantes += 1

        data['tabla'].append(llave['tabla'])
        data['campo'].append(llave['columna'])
        data['referencia'].append(f"{llave['tabla_ref']}.{llave['columna_ref']}")
        data['valores_revisados'].append(revisados)
        data['sin_referencia'].append(faltantes)
        data['estado'].append('OK' if faltantes == 0 else 'Error')
    return pd.DataFrame(data)


def revisar_nulos(conexion, base_datos, db_mongo, tabla):
    cursor = conexion.cursor()
    resultado = []
    for columna in obtener_columnas(conexion, base_datos, tabla):
        if not columna['nulo']:
            continue
        cursor.execute(f"SELECT COUNT(*) FROM `{base_datos}`.`{tabla}` WHERE `{columna['nombre']}` IS NULL")
        nulos_mysql = cursor.fetchone()[0]
        sin_campo = db_mongo[tabla].count_documents({columna['nombre']: {'$exists': False}})
        resultado.append({
            'tabla': tabla,
            'campo': columna['nombre'],
            'nulos_mysql': nulos_mysql,
            'documentos_sin_campo': sin_campo,
            'estado': 'OK' if nulos_mysql == sin_campo else 'Error'
        })
    return resultado


def validar_todo(conexion, base_datos, db_mongo, tablas=None, muestra=5):
    if tablas is None:
        tablas = obtener_tablas(conexion, base_datos)

    conteos = comparar_conteos(conexion, base_datos, db_mongo, tablas)
    registros = pd.DataFrame([comparar_registros(conexion, base_datos, db_mongo, tabla, muestra) for tabla in tablas])
    referencias = revisar_referencias(conexion, base_datos, db_mongo)
    referencias = referencias[referencias.tabla.isin(tablas)]

    nulos = []
    for tabla in tablas:
        nulos.extend(revisar_nulos(conexion, base_datos, db_mongo, tabla))
    nulos = pd.DataFrame(nulos, columns=['tabla', 'campo', 'nulos_mysql', 'documentos_sin_campo', 'estado'])

    return {'conteos': conteos, 'registros': registros, 'referencias': referencias, 'nulos': nulos}


if __name__ == '__main__':
    import os
    import sys
    sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..'))
    from config import HOST, USUARIO, PASSWORD, PUERTO, BASE_DATOS, MONGO_URI, MONGO_BASE
    from migrador import conectar_mysql, conectar_mongo

    conexion = conectar_mysql(HOST, PUERTO, USUARIO, PASSWORD)
    cliente = conectar_mongo(MONGO_URI)
    if conexion is not None and cliente is not None:
        resultados = validar_todo(conexion, BASE_DATOS, cliente[MONGO_BASE])
        for nombre, df in resultados.items():
            print(f'\n======== {nombre.upper()} ========')
            print(df.to_string(index=False))
        conexion.close()
