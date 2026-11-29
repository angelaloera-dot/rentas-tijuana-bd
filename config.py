'''

LOERA ORNELAS ROSA ANGELA - GRUPO 952 - 15/11/2026

Configuración del proyecto. Los valores apuntan a los servidores portables que levanta
ejecutar.bat: MySQL en el puerto 3309 y MongoDB en el puerto 27019. Se usan puertos distintos
a los normales (3306 y 27017) para no chocar con un MySQL o MongoDB que ya esté instalado.

'''

HOST = 'localhost'
USUARIO = 'root'
PASSWORD = '1234'
PUERTO = 3309
BASE_DATOS = 'tijuana_rentals'

MONGO_URI = 'mongodb://localhost:27019'
MONGO_BASE = 'tijuana_rentals'
