# Bitácora · EventosYa

Registro de lo que hicimos en el *Taller Startup en 3 horas*, en orden, con los problemas que tuvimos y cómo los resolvimos.
Fecha: 5 de diciembre de 2026. Las horas son de Colombia (UTC−5).

[← Volver al README](../README.md)

## Resumen

| Misión | Qué logramos | Estado |
|---|---|---|
| 0 · Idea y repositorio | Variante nueva `eventos` (EventosYa) dentro de la plantilla | ✓ |
| 1 · Supabase | Tabla `eventos` con reglas, RLS y 20 filas de ejemplo | ✓ |
| 2 · Render | API en `https://demo-estudia.onrender.com`, conectada a la base | ✓ |
| 3 · Vercel | Web en `https://demo-estudia.vercel.app`, CORS cerrado | ✓ |
| 4 · GitHub Actions | Pipeline en verde que despliega; lo rompimos, frenó el despliegue y lo arreglamos | ✓ |

## Lo que hicimos, paso a paso

### Misión 0 · Idea y repositorio

1. **Idea:** el restaurante agenda cumpleaños, cenas y eventos corporativos por WhatsApp, y se le cruzan los horarios. La única acción de la app es **reservar un evento**.
2. **Primer intento de repositorio:** el repo `demo-estudia` se creó vacío y solo tenía 3 archivos sueltos en la raíz (`eventos.js`, `index.js`, `validar.test.js`). Faltaban `api/`, `web/`, `db/` y `mision-4/`. → Ver incidente [I-1](#i-1--el-repo-no-tenía-la-plantilla).
3. **Plantilla:** copiamos `dlemusg/startup-3h-plantilla` (commit `936a577`) dentro del repo, sin su historial, como hace *Use this template*.
4. **Variante `eventos`:** 4 archivos, sin tocar la arquitectura ni las otras variantes:
   - `api/src/variantes/eventos.js`: 8 campos, listas cerradas de hora, decoración y platillo, y de 1 a 80 personas.
   - `api/src/variantes/index.js`: una línea para registrarla.
   - `db/eventos.sql`: tabla con `CHECK`, `unique (fecha, hora)` y RLS sin políticas.
   - `api/test/validar.test.js`: prueba "EventosYa: no acepta 0 ni 81 personas".
5. **Verificación local:** `npm test` dio **24 de 24**. El SQL se probó en un PostgreSQL 18 temporal: rechaza el mismo día y hora, 81 personas y una decoración inventada.
6. Ordenamos el repo: unimos el README del equipo y quitamos los 3 archivos sueltos de la raíz, que ya estaban dentro de `api/`.

### Misión 1 · Base de datos en Supabase

1. Proyecto `zyzptzbxramyikrskkhg` en **West US (Oregon)**.
2. Corrimos `db/eventos.sql` y cargamos **20** filas de ejemplo.
3. Copiamos la `DATABASE_URL` del **Session pooler** (puerto 5432). Está solo en Render.

### Misión 2 · API en Render

1. Web Service con Root Directory `api`, `npm ci` y `npm start`, en región **Oregon** para que quede cerca de Supabase.
2. Variables `VARIANTE = eventos` y `DATABASE_URL`. Health Check Path `/salud`.
3. `/salud` respondió `"baseDeDatos":"conectada"` y `/api/registros` mostró las filas.

### Misión 3 · Web en Vercel

1. Proyecto con Root Directory `web`, preset `Other` y `API_URL = https://demo-estudia.onrender.com`.
2. Primero salió un **error 500**. → Ver incidente [I-2](#i-2--error-500-en-vercel).
3. Las tres luces en verde. Hicimos reservas desde el celular.
4. Los registros del celular desaparecieron. → Ver incidente [I-3](#i-3--se-perdieron-los-registros-del-celular).
5. `CORS_ORIGIN = https://demo-estudia.vercel.app` en Render. `/salud` cambió de `"abierto a cualquier origen"` a `["https://demo-estudia.vercel.app"]`.

### Misión 4 · Pruebas y despliegue con GitHub Actions

1. Secreto `RENDER_DEPLOY_HOOK` en GitHub y **Auto-Deploy en Off** en Render.
2. Creamos el workflow, pero Actions no mostraba nada. → Ver incidente [I-4](#i-4--actions-no-mostraba-nada).
3. **Pipeline en verde y con despliegue** (commit `69a8388`): [ejecución 47541372972](https://github.com/thomasT-maker/demo-estudia/actions/runs/47541372972).
   - Pruebas de la API ✅ → Desplegar en Render ✅
   - `/salud` mostró `"version":"69a8388"`, el mismo commit.
4. **Rompimos la app a propósito** (commit `6d82170`): en `api/src/validar.js`, `return errores;` pasó a `return [];`. Resultado: [ejecución 47541790829](https://github.com/thomasT-maker/demo-estudia/actions/runs/47541790829).
   - Pruebas de la API ❌: **9 pasan y 15 fallan** (`rechaza un registro vacío`, `no acepta 0 ni 81 personas`, `guardar un registro inválido responde 400`…).
   - Desplegar en Render ⚪ **skipped**: no se desplegó.
   - `/salud` siguió en `"version":"69a8388"`: la versión buena siguió en línea.
   - Un `POST /api/registros` vacío a la API en línea siguió respondiendo **HTTP 400** con los 7 campos obligatorios.
5. Subimos el README y esta bitácora con la validación todavía rota (commit `1d11002`). El pipeline volvió a fallar y **tampoco desplegó** ([ejecución 47542022497](https://github.com/thomasT-maker/demo-estudia/actions/runs/47542022497)). Así comprobamos que todo push, incluso uno de documentación, pasa por las pruebas.
6. **La arreglamos** (commit `f93b77b`): devolvimos `return errores;` en la línea 41. Resultado: [ejecución 47542249421](https://github.com/thomasT-maker/demo-estudia/actions/runs/47542249421).
   - Pruebas de la API ✅: **24 de 24**.
   - Desplegar en Render ✅.
   - `/salud` mostró `"version":"f93b77b"`, `"baseDeDatos":"conectada"` y CORS cerrado a Vercel.
   - Un `POST /api/registros` vacío responde **HTTP 400**: la validación funciona en línea.

## Capturas

Todas están en [`docs/evidencias/`](evidencias/).

### Misión 1 · Supabase

Tabla `eventos` con las 20 filas de ejemplo:

![Tabla eventos en Supabase](evidencias/mision-1-supabase.png)

### Misión 2 · Render

`/salud` con la base de datos conectada:

![/salud en Render](evidencias/mision-2-render-salud.png)

`/api/registros` con los eventos de Supabase:

![/api/registros en Render](evidencias/mision-2-render-registros.png)

### Misión 3 · Vercel y CORS

La web con las tres luces en verde:

![La web de EventosYa en Vercel](evidencias/mision-3-vercel-web.png)

Reserva hecha desde el celular, y aviso de horario ocupado (regla contra cruces):

<img src="evidencias/mision-3-vercel-movil-reserva.png" alt="Reserva desde el celular" width="300"> <img src="evidencias/mision-3-vercel-cruce.png" alt="Aviso de horario ocupado" width="300">

`CORS_ORIGIN` en Render y `/salud` con CORS cerrado:

![CORS_ORIGIN en Render](evidencias/mision-3-render-cors-origin.png)

![/salud con CORS restringido](evidencias/mision-3-render-salud-cors.png)

### Misión 4 · GitHub Actions

Pipeline en verde, con pruebas y despliegue (`69a8388`):

![Pipeline en verde](evidencias/mision-4-actions-verde.png)

Validación rota a propósito: las pruebas fallan y **Desplegar en Render** se salta (`6d82170`):

![Pipeline en rojo, despliegue skipped](evidencias/mision-4-actions-rota.png)

Arreglada: vuelve a verde y despliega (`f93b77b`):

![Pipeline arreglado en verde](evidencias/mision-4-actions-arreglada.png)

Historial completo de ejecuciones:

![Historial en Actions](evidencias/mision-4-actions-historial.png)

`/salud` después de la ejecución #6 (`cd4c5b1`):

![/salud final](evidencias/mision-4-render-salud-final.png)

## Incidentes: lo que se rompió y cómo lo arreglamos

### I-1 · El repo no tenía la plantilla

- **Síntoma:** no existían `api/`, `db/` ni `mision-4/`, y `npm test` no podía correr.
- **Causa:** el repo no se creó con *Use this template*; solo tenía 3 archivos copiados a mano.
- **Solución:** copiamos la plantilla al repo en un commit aparte.
- **Lección:** la guía lo advierte en la Misión 0: si el repo sale vacío, se usó *Fork* o *New repository*.

### I-2 · Error 500 en Vercel

- **Síntoma:** `https://demo-estudia.vercel.app` respondía `500 · FUNCTION_INVOCATION_FAILED`. Después del redeploy, Vercel dijo: *The specified Root Directory "web " does not exist*.
- **Causa:** el Root Directory quedó escrito como `"web "`, **con un espacio al final**.
- **Solución:** escribir `web` sin espacios en **Settings → Build and Deployment** y hacer **Redeploy**.
- **Lección:** un espacio invisible rompe una configuración. Es mejor elegir la carpeta con el botón **Edit** que escribirla a mano.

### I-3 · Se perdieron los registros del celular

- **Síntoma:** a las 10:33 había 22 registros, con 2 hechos desde el celular. Poco después solo quedaban 20.
- **Causa:** se volvió a correr el SQL en Supabase. Su primera línea, `drop table if exists eventos;`, **borra la tabla con todo**. Las 20 filas tenían la misma hora de creación (10:35:11) y los ids volvieron a empezar en 1: esa es la huella.
- **Solución:** no volver a correr el SQL y registrar de nuevo los eventos.
- **Lección:** el script de la Misión 1 se corre **una sola vez**. Correrlo de nuevo reinicia la base de datos.

### I-4 · Actions no mostraba nada

- **Síntoma:** la pestaña **Actions** estaba vacía y GitHub tenía 0 workflows registrados.
- **Causas:**
  1. El archivo se creó como `.github/workflows/ci.ym`, **sin la `l`**. GitHub solo lee `.yml` o `.yaml`.
  2. Después se editó por error `mision-4/ci.yml` (la copia de referencia) en lugar de renombrar el de `.github/`.
- **Solución:** renombrar a `.github/workflows/ci.yml`, usar `branches: [ main ]` y dejar `mision-4/ci.yml` igual a la plantilla.
- **Lección:** el contenido estaba bien; solo fallaba el nombre. Si Actions no aparece, lo primero es revisar la ruta y la extensión del archivo.

## Datos del proyecto

| Dato | Valor |
|---|---|
| Repositorio | <https://github.com/thomasT-maker/demo-estudia> |
| Web (Vercel) | <https://demo-estudia.vercel.app> |
| API (Render) | <https://demo-estudia.onrender.com> |
| Supabase | Proyecto `zyzptzbxramyikrskkhg`, West US (Oregon) |
| Variante | `eventos` |
| Secretos | `DATABASE_URL` (solo en Render) y `RENDER_DEPLOY_HOOK` (solo en GitHub). **Nunca en el repo** |

## Lo que aprendimos

- **El pipeline protege producción:** con la validación rota, la versión buena siguió en línea porque Render solo despliega cuando GitHub Actions lo ordena.
- **La mayoría de los errores fueron de configuración, no de código:** un espacio en `"web "`, una letra que faltaba en `ci.ym` y un SQL corrido dos veces.
- **Cada capa tiene su forma de comprobarse:** `/salud` para la API y la base de datos, las tres luces en la web y la pestaña Actions para el pipeline.
