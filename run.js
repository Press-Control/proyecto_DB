// Ejecuta los archivos .sql del proyecto e imprime el resultado.
// Uso: npm run <accion de la app> [datos...] | q1 ... q13 | sql -- "SELECT ..." | reset
const fs = require('fs');
const readline = require('readline/promises');
const { Client, types } = require('pg');

process.loadEnvFile(); // lee DATABASE_URL de .env

// Fechas como texto: '2026-10-20' y '2026-10-20 08:00'
types.setTypeParser(1082, (v) => v);
types.setTypeParser(1184, (v) => v.slice(0, 16));

// Imprime un resultado como tabla:  columna | columna
function imprimir(r) {
  if (r.fields.length === 0) return console.log(r.command, r.rowCount ?? '', '\n');
  const columnas = r.fields.map((f) => f.name);
  const filas = r.rows.map((fila) => columnas.map((c) => String(fila[c] ?? '')));
  const ancho = columnas.map((c, i) => Math.max(c.length, ...filas.map((f) => f[i].length)));
  const linea = (valores) => valores.map((v, i) => v.padEnd(ancho[i])).join(' | ');

  console.log(linea(columnas));
  console.log(ancho.map((a) => '-'.repeat(a)).join('-+-'));
  filas.forEach((f) => console.log(linea(f)));
  console.log(`(${filas.length} ${filas.length === 1 ? 'fila' : 'filas'})\n`);
}

// q1 -> sql/consultas/01_....sql
function leerConsulta(comando) {
  const numero = comando.slice(1).padStart(2, '0');
  const archivo = fs.readdirSync('sql/consultas').find((a) => a.startsWith(numero + '_'));
  if (!archivo) throw new Error(`No existe la consulta ${comando}`);
  return fs.readFileSync(`sql/consultas/${archivo}`, 'utf8');
}

// Acción de la app: sql/app/<comando>.sql con sus datos en $1, $2, ...
async function accionApp(db, comando, datos) {
  const sql = fs.readFileSync(`sql/app/${comando}.sql`, 'utf8');

  // La línea "-- Uso:" del archivo dice qué datos pide: <obligatorio> [opcional]
  const uso = sql.match(/^-- Uso: (.*)$/m)[1];
  const obligatorios = (uso.match(/</g) || []).length;
  if (datos.length < obligatorios) return console.log('Faltan datos. Uso:', uso);

  // Un valor por cada $1, $2, ... (los que no se escribieron van como NULL)
  const cuantos = Math.max(0, ...[...sql.matchAll(/\$(\d+)/g)].map((m) => Number(m[1])));
  const valores = Array.from({ length: cuantos }, (_, i) => datos[i] ?? null);

  console.log(sql.trim() + '\n');
  valores.forEach((v, i) => console.log(`$${i + 1} = ${v}`));
  console.log();
  imprimir(await db.query(sql, valores));
}

// Borra las tablas y las vuelve a crear con los datos de prueba (pide confirmación)
async function reset(db) {
  const rl = readline.createInterface({ input: process.stdin, output: process.stdout });
  const respuesta = await rl.question('Esto BORRA todas las tablas y vuelve a cargar los datos de prueba. Escribe "si" para continuar: ');
  rl.close();
  if (respuesta.trim().toLowerCase() !== 'si') return console.log('Cancelado.');

  // Todo en una transacción: si algo falla, no se borra nada
  await db.query('BEGIN');
  try {
    for (const archivo of ['sql/borrar_tablas.sql', 'sql/ddl.sql', 'sql/dml.sql']) {
      await db.query(fs.readFileSync(archivo, 'utf8'));
      console.log('OK', archivo);
    }
    await db.query('COMMIT');
    console.log('Base reiniciada.');
  } catch (e) {
    await db.query('ROLLBACK');
    throw e;
  }
}

async function main() {
  const [comando, ...datos] = process.argv.slice(2);
  const texto = datos[0];

  const db = new Client({
    connectionString: process.env.DATABASE_URL.replace(/\?.*$/, ''),
    ssl: { rejectUnauthorized: false }, // Supabase pide SSL
  });
  await db.connect();
  await db.query("SET TIME ZONE 'America/Mexico_City'");

  try {
    if (comando === 'reset') {
      await reset(db);
    } else if (fs.existsSync(`sql/app/${comando}.sql`)) {
      await accionApp(db, comando, datos);
    } else {
      if (comando === 'sql' && !texto) throw new Error('Uso: npm run sql -- "SELECT ..."');
      const sql = comando === 'sql' ? texto : leerConsulta(comando);
      console.log(sql.trim() + '\n');
      [].concat(await db.query(sql)).forEach(imprimir);
    }
  } catch (e) {
    console.log('ERROR:', e.message, '\n');
  }
  await db.end();
}

main();
