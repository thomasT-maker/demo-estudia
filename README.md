# EventosYa

Reservas de eventos especiales para un restaurante: fecha, decoración y menú en un solo lugar.

Hoy el restaurante agenda cumpleaños, cenas y eventos corporativos por WhatsApp, y se le cruzan los horarios, la decoración y el menú. EventosYa reemplaza ese chat con un formulario: el cliente reserva y el sistema no deja que dos eventos queden a la misma hora.

Este proyecto es una **variante nueva (`eventos`)** de la plantilla [`dlemusg/startup-3h-plantilla`](https://github.com/dlemusg/startup-3h-plantilla) del *Taller Startup en 3 horas*. No es una app aparte: usa la API, la web, la base de datos y el CI de la plantilla, y solo agrega la definición del negocio.

## Qué hace

Una sola acción, como pide la guía (Misión 0): **reservar un evento**.

| Campo | Tipo | Regla |
|---|---|---|
| Nombre del cliente | texto | obligatorio |
| Teléfono o WhatsApp | texto | obligatorio |
| Fecha del evento | fecha (`AAAA-MM-DD`) | obligatorio |
| Hora | opción | 12:00, 13:00, 18:00, 19:00 o 20:00 |
| Número de personas | número | entre 1 y 80 |
| Plan de decoración | opción | Básico, Romántico, Corporativo o Temático |
| Platillo | opción | Bandeja paisa, Lomo al trapo, Pasta o Menú vegetariano |
| Nota para el restaurante | párrafo | opcional |

Reglas del negocio:

- **No puede haber dos eventos el mismo día a la misma hora.** Lo garantiza la base de datos con `unique (fecha, hora)`. Si pasa, la API responde 409 con el mensaje *"Ya hay un evento ese día a esa hora. Elige otro horario."*
- **Entre 1 y 80 personas por evento.** Lo revisan `validar.js` en la API y un `CHECK` en la base de datos.
- Hora, decoración y platillo son listas cerradas: no se acepta texto libre.

## Enlaces

| | |
|---|---|
| Web | <https://demo-estudia.vercel.app> |
| API | <https://demo-estudia.onrender.com/salud> |
| Pipeline | <https://github.com/thomasT-maker/demo-estudia/actions> |
| Bitácora (paso a paso y problemas que resolvimos) | [docs/BITACORA.md](docs/BITACORA.md) |

## Avance del taller

| Misión | Estado | Evidencia |
|---|---|---|
| 1 · Base de datos (Supabase) | ✓ Lista (4 de 4) | [Ver abajo](#misión-1--base-de-datos) |
| 2 · API (Render) | ✓ Lista | [Ver abajo](#misión-2--api) |
| 3 · Web (Vercel) | ✓ Lista | [Ver abajo](#misión-3--web) |
| 4 · CI (GitHub Actions) | ✓ Lista (5 de 5) | [Ver abajo](#misión-4--ci) |

### Misión 1 · Base de datos

- [x] Creamos el proyecto en Supabase: `https://zyzptzbxramyikrskkhg.supabase.co` (región West US, Oregon).
- [x] Corrimos el SQL de nuestra variante (`db/eventos.sql`) en el SQL Editor.
- [x] Vemos nuestra tabla `eventos` con sus filas de ejemplo.
- [x] Tenemos la `DATABASE_URL` del Session pooler. No se publica aquí: lleva la contraseña de la base y solo va en Render.

Nota: la guía pide 3 filas de ejemplo; nosotros cargamos **20** (clientes, fechas, horas y platillos variados) para tener una lista más realista en la Misión 3.

![Tabla eventos en Supabase con 20 filas](docs/evidencias/mision-1-supabase.png)

### Misión 2 · API

- [x] La API está desplegada en Render: `https://demo-estudia.onrender.com`.
- [x] `VARIANTE` = `eventos`: `/salud` responde `"variante": "eventos"`.
- [x] La API se conecta a Supabase con la `DATABASE_URL`: `/salud` responde `"baseDeDatos": "conectada"`.

Respuesta de [`/salud`](https://demo-estudia.onrender.com/salud):

```json
{
  "estado": "ok",
  "variante": "eventos",
  "version": "e9769d1",
  "baseDeDatos": "conectada",
  "cors": "abierto a cualquier origen"
}
```

`cors` sale "abierto a cualquier origen" porque todavía no definimos `CORS_ORIGIN`. Se cierra en la Misión 3 (paso 4), cuando ya tengamos la URL de Vercel.

![Respuesta de /salud en Render](docs/evidencias/mision-2-render-salud.png)

- [x] La API lee los eventos de Supabase: [`/api/registros`](https://demo-estudia.onrender.com/api/registros) devuelve las filas de la tabla `eventos` con todos sus campos (cliente, teléfono, fecha, hora, personas, decoración, platillo y nota).

![Respuesta de /api/registros en Render](docs/evidencias/mision-2-render-registros.png)

### Misión 3 · Web

- [x] La web está publicada en Vercel: <https://demo-estudia.vercel.app>.
- [x] La web habla con la API y la API con la base: los tres indicadores (Frontend · Vercel → API · Render → Base de datos · Supabase) están en verde.
- [x] El formulario se arma solo desde `/api/meta`: aparecen los campos de EventosYa con sus listas cerradas.
- [x] Se puede reservar desde el celular: la web responde *"¡Listo! Quedó guardado en la base de datos."* y el evento nuevo aparece en **Próximos eventos**.
- [x] CORS cerrado: `CORS_ORIGIN` = `https://demo-estudia.vercel.app` en Render. Ver la evidencia más abajo.
- [x] La regla contra cruces funciona: al reservar una fecha y hora ocupadas (31/12/2026, 18:00), la web muestra *"Ya hay un evento ese día a esa hora. Elige otro horario."* y no guarda el evento.

![La web de EventosYa en Vercel, con los tres indicadores en verde](docs/evidencias/mision-3-vercel-web.png)

Reserva hecha desde el celular:

<img src="docs/evidencias/mision-3-vercel-movil-reserva.png" alt="Reserva guardada desde el celular" width="320">

#### CORS cerrado

Variable `CORS_ORIGIN` en Render (los valores de `DATABASE_URL` y `VARIANTE` van ocultos):

![CORS_ORIGIN en Render](docs/evidencias/mision-3-render-cors-origin.png)

Después de guardar y redesplegar (versión `c9ebc76`), `/salud` responde:

```json
{
  "estado": "ok",
  "variante": "eventos",
  "version": "c9ebc76",
  "baseDeDatos": "conectada",
  "cors": ["https://demo-estudia.vercel.app"]
}
```

![/salud con CORS restringido a Vercel](docs/evidencias/mision-3-render-salud-cors.png)

Comprobación con `curl` sobre `/api/meta`:

| Origen de la petición | Encabezado `access-control-allow-origin` | Resultado en el navegador |
|---|---|---|
| `https://demo-estudia.vercel.app` | `https://demo-estudia.vercel.app` | Permitido |
| `https://ejemplo-malo.com` | (no aparece) | Bloqueado |

#### Regla contra cruces

La base de datos rechaza el segundo evento por `unique (fecha, hora)` y la API devuelve el mensaje de la variante:

<img src="docs/evidencias/mision-3-vercel-cruce.png" alt="Aviso de horario ocupado al reservar" width="320">

### Misión 4 · CI

Flujo: **push → pruebas → solo si pasan, GitHub llama el deploy hook → Render despliega**.

- [x] Guardamos el deploy hook de Render como secreto `RENDER_DEPLOY_HOOK` en GitHub.
- [x] Apagamos Auto-Deploy en Render.
- [x] Nuestro pipeline quedó en verde y desplegó.
- [x] Rompimos la app y el pipeline frenó el despliegue.
- [x] La arreglamos y volvió a verde.

| Ejecución | Commit | Pruebas de la API | Desplegar en Render | `/salud` → `version` |
|---|---|---|---|---|
| [47541372972](https://github.com/thomasT-maker/demo-estudia/actions/runs/47541372972) | `69a8388` | ✅ 24 de 24 | ✅ desplegó | `69a8388` |
| [47541790829](https://github.com/thomasT-maker/demo-estudia/actions/runs/47541790829) | `6d82170` (validación rota a propósito) | ❌ 9 pasan, 15 fallan | ⚪ skipped | sigue en `69a8388` |
| [47542022497](https://github.com/thomasT-maker/demo-estudia/actions/runs/47542022497) | `1d11002` (solo docs, con la validación aún rota) | ❌ 9 pasan, 15 fallan | ⚪ skipped | sigue en `69a8388` |
| [47542249421](https://github.com/thomasT-maker/demo-estudia/actions/runs/47542249421) | `f93b77b` (validación arreglada) | ✅ 24 de 24 | ✅ desplegó | `f93b77b` |
| #6 | `cd4c5b1` (docs con la validación ya arreglada) | ✅ 24 de 24 | ✅ desplegó | `cd4c5b1` |

Con la validación rota (`return [];` en `api/src/validar.js`), el pipeline no desplegó y la versión buena siguió en línea: un `POST /api/registros` vacío a la API siguió respondiendo **HTTP 400** con los 7 campos obligatorios. Al devolver `return errores;`, las pruebas volvieron a 24 de 24, Render desplegó `f93b77b` y la API sigue rechazando el registro vacío con 400.

Desde ahora, cada push a `main` pasa por las pruebas antes de llegar a Render, incluidos los cambios de documentación.

#### Pipeline en verde: pruebas y despliegue

![Ejecución en verde: Pruebas de la API y Desplegar en Render](docs/evidencias/mision-4-actions-verde.png)

#### Validación rota: las pruebas fallan y el despliegue se salta

![Ejecución en rojo: Pruebas de la API falla y Desplegar en Render queda skipped](docs/evidencias/mision-4-actions-rota.png)

#### Arreglada: vuelve a verde y despliega

![Ejecución en verde después del arreglo](docs/evidencias/mision-4-actions-arreglada.png)

#### Historial de ejecuciones

Verde → rojo → rojo → verde: los dos rojos no llegaron a Render.

![Historial de ejecuciones en la pestaña Actions](docs/evidencias/mision-4-actions-historial.png)

#### Versión en línea

Después de la ejecución #6, `/salud` mostró `cd4c5b1`, el mismo commit que desplegó el pipeline. Cada push nuevo que pase las pruebas cambia este valor:

![/salud con la versión cd4c5b1](docs/evidencias/mision-4-render-salud-final.png)

Antes de llegar a verde, Actions no mostraba nada porque el archivo se llamaba `ci.ym` (sin la `l`). Ver el incidente I-4 en la [bitácora](docs/BITACORA.md#i-4--actions-no-mostraba-nada).

## Arquitectura

La de la plantilla, sin cambios:

| Pieza | Dónde corre | Qué hace |
|---|---|---|
| `web/` | Vercel | Formulario y lista. Se arma solo a partir de `/api/meta` |
| `api/` | Render | Express con `/salud`, `/api/meta` y `/api/registros` |
| `db/` | Supabase (PostgreSQL) | Tabla `eventos` |
| `.github/workflows/ci.yml` | GitHub Actions | Corre las pruebas y, si pasan, despliega. `mision-4/ci.yml` queda como la plantilla con espacios en blanco |

La API se conecta a la base con `pg` y `DATABASE_URL` (Session pooler), según el ADR-002 de la plantilla. No se usa `supabase-js` ni la `SERVICE_ROLE_KEY`.

## Archivos de este repo

El repo tiene la plantilla completa (`api/`, `web/`, `db/`, `mision-4/`). La variante EventosYa solo agrega o cambia estos archivos:

| Archivo | Cambio |
|---|---|
| `api/src/variantes/eventos.js` | Nuevo: la variante EventosYa |
| `api/src/variantes/index.js` | Una línea: `eventos: require("./eventos"),`. AgendaYa sigue como predeterminada |
| `api/test/validar.test.js` | Prueba nueva: "EventosYa: no acepta 0 ni 81 personas" |
| `db/eventos.sql` | Nuevo: tabla `eventos` con `CHECK`, `unique (fecha, hora)`, RLS sin políticas y 3 filas de ejemplo |

## Cómo seguir la guía con esta variante

Sigue la *Guía del estudiante* con estos cambios:

| Misión | Qué cambia |
|---|---|
| 0 · Paso 2 | La variante es `eventos`. Anótala en la hoja de datos |
| 1 · Paso 2 | Corre `db/eventos.sql` en vez de `agendaya.sql`. En **Table Editor** busca la tabla `eventos` |
| 2 · Paso 2 | **Region** = `Oregon (US West)`, no Virginia: nuestro Supabase está en West US (Oregon) y la API debe quedar cerca |
| 2 · Paso 3 | En Render, `VARIANTE` = `eventos` |
| 3 | Sin cambios. Si eliges una fecha y hora ocupadas, sale *"Ya hay un evento ese día a esa hora"*: es lo esperado |
| 4 · Paso 4 | El archivo debe llamarse exactamente `.github/workflows/ci.yml`. Con otra extensión (por ejemplo `.ym`), Actions no lo ve |
| 4 · Paso 5 | Espera `pass 24` y `fail 0` (la guía dice 20, ver abajo) |
| 4 · Paso 6 | Igual: si rompes `return errores;` en `validar.js`, fallan 15 pruebas y se bloquea el despliegue |

### Variables de entorno

| Dónde | Variable | Valor |
|---|---|---|
| Render | `VARIANTE` | `eventos` |
| Render | `DATABASE_URL` | Cadena del Session pooler de Supabase |
| Render | `CORS_ORIGIN` | URL del sitio en Vercel |
| Vercel | `API_URL` | URL de la API en Render |

## Pruebas

```bash
cd api
npm test
```

Resultado esperado: `tests 24 · pass 24 · fail 0`.

La guía dice 20 porque cuenta solo las 4 variantes originales. EventosYa suma 3 pruebas automáticas (acepta un registro completo, rechaza uno vacío, rechaza una opción que no existe) y 1 propia (no acepta 0 ni 81 personas).

`db/eventos.sql` se probó en PostgreSQL 16 y 18: crea la tabla, rechaza un segundo evento con la misma fecha y hora (restricción `eventos_horario_unico`), rechaza 81 personas y una decoración que no está en la lista, y se puede correr dos veces seguidas.

## Seguridad

- **RLS activado** en la tabla `eventos`, sin políticas. Así nadie con la llave pública (anon) de Supabase puede leerla ni escribirla; solo la API, con `DATABASE_URL`.
- `DATABASE_URL` vive solo en Render, nunca en el frontend ni en el repo.
- CORS restringido con `CORS_ORIGIN`, no abierto a todos.
- Las consultas usan parámetros (`$1, $2…`), nunca texto concatenado.

## Fase 2 (después del taller): costo, abonos y saldo

No cabe en la plantilla, que maneja una tabla y un solo POST. Queda para después:

- Tabla `abonos` (monto mayor que 0, método de pago Transferencia, Efectivo o Tarjeta) y columna `costo_total` en `eventos`.
- Vista `vista_eventos_admin` con `security_invoker = on`, que calcula total abonado y saldo pendiente sin saltarse RLS.
- Rutas `GET` y `POST /api/eventos/:id/abonos`, protegidas con un `ADMIN_TOKEN`. El abono no puede superar el saldo, y la revisión y el insert van en la misma transacción.
- Pruebas para abono válido, abono que supera el saldo y evento inexistente (404).

Una advertencia: después de crear `abonos` y la vista, no vuelvas a correr `db/eventos.sql`. Su `drop table` falla porque esos objetos dependen de `eventos`.
