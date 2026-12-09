# Pasarle Torque & Orden a otro dueño

Torque & Orden vive en 4 lugares. Para que deje de depender del dueño actual,
cada uno tiene que quedar a nombre del nuevo dueño. Ninguno de estos pasos
borra datos de los talleres.

| Qué | Para qué sirve | Cómo se pasa |
|---|---|---|
| **GitHub** (repo `torque-orden`) | El código y la copia de seguridad nocturna | Transferir el repo |
| **Supabase** (proyecto de la base) | Todos los datos: clientes, órdenes, fotos, usuarios | Transferir el proyecto |
| **Vercel** (proyecto `torque-orden`) | Publica la app en `torque-orden.vercel.app` | Proyecto nuevo en la cuenta del nuevo dueño |
| **Anthropic** (clave `ANTHROPIC_API_KEY`) | Las funciones con IA (leer fotos, comprobantes, etc.) | Clave nueva del nuevo dueño; la vieja se borra |

Además, dentro de la base, el **administrador del sistema** (`admins_sistema`)
es el único que puede subir de plan. Se cambia con `sql/2026-12-09_traspaso.sql`.

## Orden recomendado

### 0. El nuevo dueño crea sus cuentas
- GitHub: https://github.com/signup
- Supabase: https://supabase.com/dashboard (crear una "organization", plan Free)
- Vercel: https://vercel.com/signup (entrar con su GitHub)
- Anthropic: https://console.anthropic.com (cargar crédito y crear una API key)

### 1. Base: administrador y plan (lo corre el dueño actual)
En Supabase > SQL Editor, correr `sql/2026-12-09_traspaso.sql` de a un paso,
con los correos reemplazados.

### 2. Supabase: transferir el proyecto
1. El nuevo dueño invita al dueño actual a su organización (rol Developer alcanza).
2. El dueño actual acepta el mail, entra al proyecto > Settings > General >
   **Transfer project** y elige la organización del nuevo dueño.
3. El dueño actual sale de esa organización.
4. El nuevo dueño cambia la contraseña de la base (Settings > Database >
   Reset database password), porque el dueño anterior la conocía.

Antes de transferir: si el proyecto tiene conectada la integración de GitHub
(Settings > Integrations), desconectarla. Y el nuevo dueño no puede tener ya
2 proyectos Free activos.

La dirección y la clave pública de `config.js` no cambian.
Guía oficial: https://supabase.com/docs/guides/platform/project-transfer/transfer-ownership

### 3. GitHub: transferir el repo
Repo > Settings > General > al final, **Transfer ownership** > escribir el
usuario de GitHub del nuevo dueño. Él acepta desde el mail.
Después, en el repo ya suyo: Settings > Secrets and variables > Actions,
cargar (o reemplazar) `SUPABASE_DB_URL` (con la contraseña nueva) y
`BACKUP_PASSPHRASE` (una contraseña nueva que guarde él). Ver `docs/BACKUP.md`.

### 4. Vercel: proyecto nuevo
1. El nuevo dueño, en Vercel > Add New > Project, importa el repo `torque-orden`.
2. Antes de "Deploy", en Environment Variables carga:
   - `SUPABASE_URL` = la de `config.js`
   - `SUPABASE_ANON_KEY` = la de `config.js`
   - `ANTHROPIC_API_KEY` = su clave nueva de Anthropic
3. Probar la app en la dirección que le da Vercel (entrar, ver una orden, usar una función con IA).
4. El dueño anterior borra su proyecto de Vercel (Settings > General > Delete).
5. El nuevo dueño renombra el suyo a `torque-orden` (Settings > General > Project Name),
   así vuelve a quedar en `torque-orden.vercel.app` y la app instalada sigue andando.
6. En Supabase > Authentication > URL Configuration, revisar que "Site URL" sea
   `https://torque-orden.vercel.app`.

### 5. Limpieza del dueño anterior
- Borrar su clave en https://console.anthropic.com (API keys).
- Confirmar que ya no aparece en Supabase, Vercel ni GitHub del proyecto.

## Datos legales
`LICENSE` y `js/legal.js` tienen lugares para el nombre del titular. Si el nuevo
dueño va a vender la app a otros talleres, los completa con sus datos (ver `docs/LEGAL.md`).
