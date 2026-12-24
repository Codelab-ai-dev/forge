# Despliegue de FORGE en Coolify (VPS Hostinger)

Una sola imagen Docker sirve la PWA y la API en el mismo dominio, junto con un Postgres. Al arrancar, el servidor aplica las migraciones por sí solo.

## 0. Antes de empezar

- **VPS con Coolify v4** instalado. Si tu plan de Hostinger ya trae la plantilla de Coolify, esto está listo.
- **Un dominio o subdominio** (por ejemplo `forge.tudominio.com`) con un registro **A** que apunte a la IP del VPS. Coolify pide el certificado HTTPS (Let's Encrypt) en cuanto el DNS resuelve. Sin HTTPS no funcionan la instalación de la PWA, las notificaciones push ni la cookie segura.
- **El código en un repositorio git** (GitHub privado recomendado) que Coolify pueda leer. El repositorio es la carpeta `forge/`, y la PWA vive en `pwa/`.
- **Opcional:** una cuenta SMTP para los correos (Resend, Brevo, Mailgun o el correo de Hostinger).

## 1. Crear el recurso en Coolify

1. **Projects → (tu proyecto) → + New → Private Repository (with GitHub App)**, o *Public Repository* si el repositorio es público.
2. Elige el repositorio y la rama `main`.
3. **Build Pack:** `Docker Compose`.
4. **Base Directory:** `/pwa`.
5. **Docker Compose Location:** `/docker-compose.yml`.
6. Guarda. Coolify detecta dos servicios: `app` y `postgres`.

## 2. Dominio

En el servicio **app**, escribe en *Domains* `https://forge.tudominio.com:3000`. El `:3000` indica el puerto interno del contenedor; el público será 443. Postgres no lleva dominio ni puerto público.

## 3. Variables de entorno

Configúralas en **Environment Variables**:

| Variable | Valor | Notas |
|---|---|---|
| `POSTGRES_PASSWORD` | contraseña larga aleatoria | **Obligatoria.** Genérala con `openssl rand -base64 32`. No la cambies después del primer arranque: el volumen ya la tiene guardada. |
| `ALLOW_REGISTRATION` | `true` | Crea tu cuenta y luego cámbiala a `false` para cerrar los registros. |
| `VAPID_SUBJECT` | `mailto:tu@correo.com` | Activa los avisos de descanso con el teléfono bloqueado. La clave se genera sola y se guarda en la base de datos. |
| `PUBLIC_URL` | `https://forge.tudominio.com` | Es el origen de los enlaces de los correos. Sin barra final. |
| `SMTP_HOST` | p. ej. `smtp.resend.com` | Vacío = sin correo, y la app oculta "¿Olvidaste tu contraseña?". |
| `SMTP_PORT` | `587` | Usa `465` si tu proveedor usa TLS implícito. |
| `SMTP_USER` / `SMTP_PASSWORD` | credenciales SMTP | Marca la contraseña como *secret*. |
| `SMTP_FROM` | `FORGE <no-reply@tudominio.com>` | El dominio del remitente debe estar verificado en tu proveedor (SPF/DKIM). |
| `GROQ_API_KEY` | clave de [console.groq.com](https://console.groq.com) | Opcional. Vacío = sin análisis con IA (la app lo oculta). Márcala como *secret*. |
| `GROQ_MODEL` | `openai/gpt-oss-120b` | Opcional; es el valor por defecto. |
| `GROQ_BASE_URL` | `https://api.groq.com/openai/v1` | Opcional; es el valor por defecto. |
| `AI_DAILY_LIMIT` | `20` | Opcional. Generaciones de IA por usuario en 24 h (resúmenes, informes semanales y programas, en conjunto). |

Estas ya tienen un valor correcto por defecto y no hace falta tocarlas:
- `COOKIE_SECURE=true`.
- `TRUST_PROXY=true`: toma la IP real del cliente de lo que agrega Traefik, para el límite de intentos de login.
- `LOG_LEVEL=info`.

Si pones **Cloudflare con proxy** (nube naranja) delante de Coolify, hay dos saltos de proxy y el límite contará por la IP de Cloudflare. En ese caso usa el DNS de Cloudflare en modo *DNS only*, o avísame y lo ajusto.

**Opcional:** activa *Include Source Commit in Build*. Así los errores que la app reporta desde el teléfono incluyen la versión.

### Privacidad del análisis con IA

Si pones `GROQ_API_KEY`, cada usuario puede pedir resúmenes de sesión, informes semanales y programas generados con IA. Al pedirlos, el servidor envía a **Groq** (un tercero, fuera de tu servidor) el perfil del atleta (edad, estatura, experiencia, objetivos, notas de lesiones, unidad) y los datos de entrenamiento de la sesión o semana; **nunca** el correo ni el id de usuario. Solo ocurre bajo demanda y después de que el usuario acepte el consentimiento en la app (puede retirarlo cuando quiera; sin consentimiento el servidor responde `403 ai_consent_required`). Los logs del servidor registran modelo, latencia y tokens, pero no el contenido de los mensajes. Los análisis guardados se incluyen en la exportación de la cuenta y se borran con ella. Si no quieres que ningún dato salga del servidor, deja `GROQ_API_KEY` vacío.

## 4. Health check

El contenedor trae su propio `HEALTHCHECK` contra `GET /api/health`, que también comprueba la base de datos. Si quieres además el health check de Coolify, configúralo con la ruta `/api/health` y el puerto `3000`.

## 5. Desplegar

Pulsa **Deploy**. El primer build tarda unos minutos (Node para la PWA, Go para el servidor). Después:

1. Abre `https://forge.tudominio.com`, regístrate y completa el perfil.
2. Cambia `ALLOW_REGISTRATION` a `false` y vuelve a desplegar (*Redeploy*).
3. En el teléfono, abre el dominio:
   - En Android, usa **Instalar app**.
   - En iPhone, entra desde Safari y usa **Compartir → Añadir a pantalla de inicio**. Esto es necesario para recibir los avisos con el teléfono bloqueado.
4. En **Perfil → Ajustes**, activa las notificaciones y envía una de prueba.

Para que cada `git push` a `main` despliegue solo, activa *Auto Deploy*. Viene activado con la GitHub App.

## 6. Respaldos

Los datos viven en el volumen `forge-db` del servicio `postgres`, y los respaldos en el volumen `forge-backups`.

- **Respaldo programado (Scheduled Task de Coolify):** en el recurso, abre **Scheduled Tasks → + Add**.
  - Container: `postgres`.
  - Frecuencia: `0 3 * * *` (diario a las 3:00).
  - Comando:
    ```sh
    sh -c 'pg_dump -U forge -Fc forge > /backups/forge-$(date +%Y%m%d-%H%M).dump && find /backups -name "*.dump" -mtime +14 -delete'
    ```
  - Los respaldos van al volumen `forge-backups`, montado en `/backups`, y se borran los de más de 14 días.
- **Fuera del servidor (recomendado):** un respaldo que vive en el mismo disco no te protege si se pierde el VPS. Copia los `.dump` periódicamente a tu equipo o a S3, por ejemplo con `scp` desde tu Mac, tras un `docker cp <contenedor-postgres>:/backups ./`. Otra opción es usar `scripts/backup.sh` desde un cron del VPS hacia un disco montado o un bucket.
- **Restaurar:** detén el servicio `app` y ejecuta `docker exec -i <contenedor-postgres> pg_restore --clean --if-exists --no-owner -U forge -d forge < forge-AAAAMMDD-HHMM.dump`. Luego arranca `app` de nuevo. Probé que funciona, incluidas las migraciones.
- **Por usuario:** en **Perfil → Tus datos** puedes descargar un JSON con todo, que se puede restaurar en una cuenta nueva.

## 7. Operación

- **Logs:** abre el recurso, servicio `app`, **Logs**. Hay una línea JSON por petición, con `request_id`, ruta, estado y duración. Ahí aparecen también los errores del navegador, con `"msg":"client error"`.
- **Contraseña olvidada sin SMTP:** abre la **Terminal** del contenedor `app` y ejecuta `./forge-server reset-password tu@correo.com`. Escribe la nueva contraseña (mínimo 10 caracteres) y pulsa Enter.
- **Actualizar:** haz `git push` a `main`, con *Auto Deploy* o con un *Redeploy* manual. Las migraciones nuevas se aplican solas al arrancar.

## Comprobación previa hecha en local (15 dic 2026)

Construí la imagen y levanté `docker-compose.yml` en un proyecto aislado. Comprobé lo siguiente:
- **Imagen:** pesa 34.6 MB y corre sin usuario root.
- **Arranque:** las 5 migraciones se aplicaron en una base vacía, el health check respondió `ok` y el push quedó activo.
- **Uso de la app:**
  - El registro y el onboarding con la plantilla "Torso / Pierna 4 días" generaron 48 sesiones.
  - Las rutas de la SPA, el `sw.js` y el manifest responden correctamente.
  - Los assets se sirven con caché inmutable.
- **Seguridad:**
  - Están los encabezados de seguridad (CSP, HSTS, nosniff).
  - Una escritura desde otro origen recibe 403.
  - El límite de 10 intentos de login sigue funcionando aunque se falsifique `X-Forwarded-For`.
- **Respaldo:** el `pg_dump` y su restauración en una base nueva recuperaron el usuario, sus sesiones y la tabla de migraciones.

## Piloto de ciencia en la PWA

El servidor aplica 0008_science y 0009_science_sync al arrancar. Antes de actualizar guarda una copia de PostgreSQL. La pantalla /science se abre desde Perfil o Progreso.

- SCIENCE_SYNC=true activa la sincronización semanal con PubMed (migración 0009_science_sync). Al arrancar y cada seis horas el servidor comprueba si pasaron siete días desde el último lote correcto; si es así, pide a PubMed las 20 revisiones sistemáticas y metaanálisis más recientes sobre entrenamiento de fuerza, concurrente y pliométrico. La consulta es fija: no incluye datos de usuarios ni email. Guarda sólo metadatos bibliográficos (PMID, título, revista, fecha, DOI y tipo de publicación), nunca nombres de autores. Un PMID o DOI que ya está en la biblioteca se omite sin tocar su revisión. Un artículo con metadatos inválidos se salta sin detener el resto, y si PubMed falla el lote no se marca como hecho y se reintenta seis horas después. Cada novedad entra como pendiente y sólo la ve la cuenta revisora hasta que la aprueba. El resultado de cada lote (encontrados, insertados, duplicados, inválidos, fallidos) queda en science_events y en el log. Con false sigue funcionando la biblioteca guardada.
- SCIENCE_ADMIN_ID debe contener el UUID de la cuenta revisora (users.id, disponible como user.id en /api/auth/me), con perfil creado. Vacío deshabilita la revisión. No publiques ese dato en los issues.
- GROQ_API_KEY habilita la IA bajo el consentimiento y la cuota existentes. Se envían el perfil deportivo, preferencias, textos libres, datos semanales y contexto reciente al preguntar. Evita identificadores en los textos. Ni las preguntas del chat ni las notas privadas del diario se incorporan al buscador bibliográfico.
- Prueba con una cuenta de desarrollo. Distribuye 100 puntos, registra equipo y minutos y crea un borrador. Comprueba el presupuesto de tiempo, calendario, ejercicios y avisos antes de iniciar. Los porcentajes expresan prioridades, no fracciones de tiempo ni dosis clínicas.
- Para revisar abre PubMed desde el panel. Verifica si el artículo está vigente, el diseño, población, comparadores, resultados y limitaciones en el texto original. Documenta la aplicabilidad y la incertidumbre antes de aprobar. Las decisiones quedan en science_events. Retirar una referencia la excluye de futuras generaciones, conservando el contexto histórico de planes previos.
- Las dos fichas iniciales son síntesis de partida para adultos, pendientes de revisión profesional para uso comercial. Los enlaces del chat se limitan a la selección del servidor. Una coincidencia de PMID no demuestra que toda la respuesta esté respaldada.
- El ajuste del piloto oculta propuestas de aumento de carga durante la semana elegida con aprobación explícita. Se basa en sesiones y registros de la semana anterior. Puede deshacerse y no altera el historial. El diario muestra las diez últimas entradas al titular. Los datos locales de la PWA se conservan en el dispositivo según la política de caché de la aplicación.
