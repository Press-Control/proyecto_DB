# Proyecto POO - Sistema de control de acceso y préstamo de equipo con QR

Proyecto final de Bases de Datos. Es una base de datos PostgreSQL (en Supabase) para registrar las entradas y salidas de las personas y el préstamo de equipo escolar. Cada persona y cada equipo tiene un código QR: un escaneo registra una entrada, una salida, un préstamo o una devolución.

**Equipo:** Bouquet García Edgar Alejandro · Morales Farfán Alberto · Martínez Uribe Ian
**Profesor:** David Torres

## Qué se encuentra en el repositorio

| Archivo / carpeta | Contenido |
|---|---|
| `presentacion_db.pdf` | Presentación: caso de negocio, diagrama E-R, esquema relacional, diccionario de datos y acciones de la app |
| `REPORTE.md` | Reporte de lo que se hizo y lo que se entregó |
| `DOCUMENTACION.md` | Modelo, normalización (1FN a FNBC), diccionario de datos y acciones de la app |
| `COMANDOS_APP.md` | Cómo usar cada acción de la aplicación |
| `GUIA_CONSULTAS.md` | Cómo ejecutar y escribir consultas |
| `sql/ddl.sql` | Creación de las 7 tablas, con sus restricciones e índices |
| `sql/dml.sql` | Datos de prueba (más de 2,000 filas) |
| `sql/borrar_tablas.sql` | Borra todas las tablas |
| `sql/consultas/` | Batería de 13 consultas etiquetadas y comentadas |
| `sql/app/` | 19 acciones de la aplicación (prestar, devolver, entrada, dashboard…) |
| `run.js` | Script en Node.js que ejecuta las consultas y acciones e imprime el resultado |

## Cómo usarlo

Requiere Node.js 20.12 o posterior.

```bash
npm install
cp .env.example .env    # y pon tu DATABASE_URL de Supabase
npm run reset           # crea las tablas y carga los datos de prueba
npm run dashboard       # ejemplo: tablero general
npm run q8              # ejemplo: consulta 8 de la batería
npm run sql -- "SELECT * FROM usuarios LIMIT 5"
```
