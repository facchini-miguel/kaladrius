---
sidebar_position: 4
title: Configuración
---

# Configuración

Todo lo que cambia de una instalación a otra está en el archivo **`.env`**, junto al código (servidor propio) o en `/opt/kaladrius/.env` (Google Cloud). Contiene contraseñas: déjelo legible solo por root (`chmod 600`) y nunca lo ponga en Git.

Después de cambiarlo, reinicie: `kaladrius up -d` (se recrean los contenedores cuya configuración cambió).

## Django

| Variable | Predeterminado | Qué hace |
|---|---|---|
| `DJANGO_SECRET_KEY` | **obligatoria** | Firma sesiones y tokens. Un valor aleatorio largo; cambiarlo cierra la sesión de todos |
| `DJANGO_DEBUG` | `0` | `1` muestra los detalles de los errores. **Nunca `1` en un servidor** |
| `DJANGO_ALLOWED_HOSTS` | `localhost,127.0.0.1` | Dominios a los que responde el sistema, separados por coma |
| `DJANGO_CSRF_TRUSTED_ORIGINS` | vacío | Los mismos dominios con `https://`, separados por coma |
| `DJANGO_SECURE` | `0` | `1` activa las protecciones de HTTPS: redirige a HTTPS, cookies seguras, HSTS de un año. Use `1` en un servidor |
| `DJANGO_REVERSE_PROXY` | `0` | `1` cuando está detrás de Caddy (u otro proxy): toma la IP del visitante de `X-Forwarded-For`, para la auditoría y el bloqueo de ingreso |
| `DJANGO_DEMO` | desactivado | Solo en el servidor de la demostración pública: activa el reinicio diario de la demostración (decisión 086). Nunca en el servidor de una clínica |
| `DJANGO_BACKUP_MONITORED` | activado cuando `DJANGO_DEBUG=0` | Avisa a los superusuarios cuando no se registró ningún backup en las últimas 26 horas |
| `DJANGO_HEALTH_MONITORED` | activado cuando `DJANGO_DEBUG=0` | Avisa a los superusuarios cuando la recolección de la salud del servidor se detiene o un recurso queda crítico. Use `0` fuera de la instalación de Google Cloud |
| `DJANGO_HEALTH_DIR` | `/health` | Carpeta, dentro del contenedor, con las muestras de salud |
| `DJANGO_EMAIL_HOST` | vacío | Servidor SMTP para la recuperación de contraseña por correo; vacío: sin recuperación, el administrador define contraseñas nuevas |
| `DJANGO_EMAIL_PORT` | `587` | Puerto del SMTP |
| `DJANGO_EMAIL_USER` / `DJANGO_EMAIL_PASSWORD` | vacío | Usuario del SMTP |
| `DJANGO_EMAIL_TLS` | `1` | STARTTLS en la conexión SMTP |
| `DJANGO_EMAIL_SSL` | `0` | SSL desde el inicio (puerto 465) en lugar de STARTTLS. Con Gmail: `smtp.gmail.com`, puerto `587`, la dirección de Gmail como usuario y una [contraseña de aplicación](https://myaccount.google.com/apppasswords) (requiere la verificación en dos pasos en la cuenta de Google; unos 500 correos al día) |
| `DJANGO_EMAIL_FROM` | el usuario del SMTP | Remitente de los correos |
| `DJANGO_DOCS_URL` | `https://kaladrius-docs.facchini.eti.br` | Este sitio de documentación. El menú **Ayuda** lo abre en el idioma del usuario |

Antes de la decisión 149 estas cinco variables tenían nombres en portugués (`DJANGO_PROXY_REVERSO`, `DJANGO_DEMONSTRACAO`, `DJANGO_BACKUP_MONITORADO`, `DJANGO_SAUDE_MONITORADA`, `DJANGO_SAUDE_DIR`); las cuatro primeras todavía se leen cuando la nueva no está definida.

## Base de datos

| Variable | Predeterminado | Qué hace |
|---|---|---|
| `POSTGRES_DB` | `kaladrius` | Nombre de la base |
| `POSTGRES_USER` | `kaladrius` | Usuario de la base |
| `POSTGRES_PASSWORD` | vacío | Contraseña de la base. Use una fuerte |
| `POSTGRES_HOST` | `localhost` | `db` con Docker Compose |
| `POSTGRES_PORT` | `5432` | |

El contenedor de la base crea la base y el usuario con estos valores la primera vez que inicia. Cambiarlos después no modifica una base que ya existe.

## Primer administrador

Usadas solo por `python manage.py create_admin`, que no hace nada si el usuario ya existe.

| Variable | Predeterminado | Qué hace |
|---|---|---|
| `DJANGO_ADMIN_USERNAME` | `admin` | Nombre de usuario del superusuario |
| `DJANGO_ADMIN_PASSWORD` | **exigida por el comando** | Contraseña del superusuario |
| `DJANGO_ADMIN_EMAIL` | vacío | E-mail del superusuario |

Después del primer ingreso, puede quitar `DJANGO_ADMIN_PASSWORD` del archivo.

## Producción

| Variable | Predeterminado | Qué hace |
|---|---|---|
| `SITE_HOSTNAME` | **obligatoria** | Dominio(s) que Caddy atiende y para los que obtiene el certificado HTTPS, separados por coma, p. ej. `clinica.ejemplo.com, www.clinica.ejemplo.com` |
| `APP_IMAGE` | `kaladrius:latest` (la imagen construida a mano) | Imagen Docker de la app, p. ej. `ghcr.io/facchini-miguel/kaladrius:X.Y.Z` para una versión publicada. Los scripts del servidor la definen solos |
| `GOOGLE_CLOUD_PROJECT` | el proyecto de la propia VM (servidor de metadatos) | Solo en la instalación en Google Cloud: el proyecto cuyo Artifact Registry guarda las imágenes |

## Solo para desarrollo

| Variable | Qué hace |
|---|---|
| `DJANGO_SEED_PASSWORD` | Contraseña de los usuarios ficticios creados por `seed_sample_data`. **Nunca** ejecute ese comando en un servidor con datos reales: todos los usuarios ficticios comparten esta contraseña |

## Configuración fija

Está en `config/settings.py` y vale para todas las instalaciones:

- **Zona horaria** `America/Sao_Paulo` e **idioma predeterminado** portugués (cada usuario puede cambiar a inglés o español).
- **Sesiones** que terminan después de 30 minutos sin uso y al cerrar el navegador.
- **Bloqueo de ingreso:** 5 contraseñas erróneas para el mismo usuario desde la misma dirección lo bloquean por 1 hora; 20 ingresos erróneos desde una dirección, sea cual sea el usuario, bloquean esa dirección por 1 hora.
- **Envío de archivos** hasta 6 MB (el mayor es un extracto bancario OFX), limitado por Caddy.
