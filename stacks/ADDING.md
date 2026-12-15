# Añadir un stack o un servicio

Sigue este proceso para añadir contenedores a `stacks/`. Las reglas vienen de decisiones
ya cerradas con el usuario. Si una petición las contradice, pregunta antes de cambiarlas.

## 1. Confirmar los datos con el usuario

Pregunta con la herramienta `question` lo que la petición no indique:

- Imagen y tag. Por defecto `:latest` o la rama mayor (`caddy:2`). No fijes versiones concretas.
- Stack destino: uno existente o uno nuevo.
- Hostname en Caddy. Por defecto `<servicio>.${DOMAIN}`.
- Puerto interno de la aplicación.
- Volúmenes de datos y si necesita `MEDIA_PATH`.
- Secretos o contraseñas.
- Puertos publicados, si los necesita. Ver la regla de puertos.

Termina este paso cuando tengas todos los datos confirmados.

## 2. Reglas del compose

- **Carpeta:** `stacks/<nombre>/` con `compose.yml`, `.env.example` y `README.md`.
- **Red:** cada servicio se une a `global`. Declara `networks: global: external: true`. No crees redes nuevas.
- **Puertos:** no publiques puertos de aplicaciones web. Solo Caddy publica `80` y `443`.
  Antes de publicar cualquier otro puerto, pregunta al usuario.
- **Acceso web:** cada servicio web se expone por Caddy. Añade un bloque al `Caddyfile` inline
  de `stacks/system/compose.yml`, dentro de `configs: content:`:

  ```
  <nombre>.${DOMAIN:-homelab.lan} {
    tls internal
    reverse_proxy <servicio>:<puerto>
  }
  ```

- **Datos:** volúmenes Docker con nombre, declarados en `volumes:`. Las rutas del host
  solo se usan para `MEDIA_PATH`.
- **Secretos:** variables del stack con `${VAR:?mensaje}`. Los ficheros de secretos no se
  usan, porque Portainer no puede crearlos.
- **Usuario:**
  - Imágenes de linuxserver: `PUID`, `PGID` y `TZ`, con valores por defecto `1000`, `1000` y `Europe/Madrid`.
  - Otras imágenes que escriben en `MEDIA_PATH`: `user: "${PUID:-1000}:${PGID:-1000}"`.
    Explica en el README por qué.
- **Media:** cualquier servicio que lea o escriba medios monta `${MEDIA_PATH:-/srv/storage/media}`.
  Los ficheros de esa ruta son propiedad de `PUID:PGID` (`sudo make media-dirs`).

## 3. Pasos

1. **Compose:** crea o edita `stacks/<nombre>/compose.yml` según las reglas.
   Listo cuando `docker compose -f stacks/<nombre>/compose.yml config -q` pasa.
2. **Variables:** actualiza `.env.example` con las variables nuevas, comentadas en castellano.
   No pongas secretos reales.
3. **Caddy:** añade el bloque en `stacks/system/compose.yml` y el host en `stacks/system/README.md`.
   Listo cuando `DG_PASSWORD=x docker compose -f stacks/system/compose.yml config -q` pasa.
4. **README del stack:** servicios, hosts, pasos previos (por ejemplo `sudo make media-dirs`),
   importación en Portainer y particularidades de la aplicación.
5. **Índice:** añade el stack a `stacks/README.md` si es nuevo.
6. **Revisión:** `grep -rn "/srv/config" stacks/` no debe devolver nada, y no debe haber secretos.
7. **Commit:** solo si el usuario lo pide. Commits atómicos y descriptivos, sin push.

## 4. Lo que el usuario hace en Portainer

- Redesplegar `system` si cambió el Caddyfile.
- Crear el stack nuevo con **Web editor**, pegando `compose.yml` y las variables de `.env.example`.

No compruebes el servidor: está en otro lugar. Las comprobaciones son locales, con `config`.
