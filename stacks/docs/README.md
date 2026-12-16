# Stack: docs

Servicio de notas y diapositivas para la ponencia, accesible a través de Caddy:

- **hedgedoc**: HedgeDoc, notas Markdown colaborativas con modo presentación
  (reveal.js). No publica puertos; su Caddyfile apunta a `hedgedoc:3000`. Sus datos
  van en un volumen de Docker (`hedgedoc_data`), con SQLite y las subidas dentro.

Hosts:

- `https://slides.homelab.lan`

## HedgeDoc

- **SQLite**: elegido por simplicidad (un contenedor, sin BD aparte). HedgeDoc no lo
  recomienda para uso intensivo; si el uso crece, migrar a PostgreSQL.
- **Permiso del volumen**: el fichero de la BD vive dentro de
  `/hedgedoc/public/uploads` (volumen `hedgedoc_data`) porque el entrypoint de la
  imagen ejecuta `chown` de ese directorio en cada arranque: el contenedor corre como
  root y baja a uid 10000 con gosu. Un volumen montado en cualquier otra ruta (por
  ejemplo `/data`) queda con dueño `root` y SQLite no puede abrir el fichero
  (`SQLITE_CANTOPEN`).
- **Detrás de Caddy con TLS interno**: `CMD_PROTOCOL_USESSL=true` para que genere
  enlaces HTTPS aunque el puerto interno sea HTTP. `CMD_HSTS_ENABLE` queda en `false`
  a propósito: así los dispositivos que no hayan importado el certificado raíz de
  Caddy (los móviles de la sala) pueden aceptar el aviso del navegador y entrar.
  Activarlo solo cuando todos los usuarios habituales confíen en la CA.
- **Registro abierto en la LAN**: el primero que cree una cuenta puede administrar.
  En una red doméstica es razonable; si se quiere restringir, HedgeDoc admite
  limitar el registro por variables (`CMD_ALLOW_EMAILREGISTER`, `CMD_ALLOW_ANONYMOUS`).
- **Modo presentación**: escribe la nota en Markdown y separa las diapositivas con
  `---` (tres guiones, solos en su línea). El botón de modo diapositivas las
  presenta; los comentarios HTML `<!-- ... -->` quedan como notas, fuera de la vista
  del público.
- **Colaboración**: cada nota se comparte por URL; varios navegadores editan en
  tiempo real. Útil en la sala: quien quiera puede abrir el deck durante la charla.

## Requisitos

- La red `global` debe existir. Créala levantando el compose raíz del repositorio:

  ```sh
  cd /srv/homelab
  docker compose up -d
  ```

## Importar en Portainer

1. Ve a **Stacks** → **Add stack**, con el nombre `docs`.
2. Selecciona **Web editor** y pega el contenido de `compose.yml`.
3. En **Environment variables**, añade las variables de `.env.example`:
   - `DOMAIN`: dominio local (por defecto `homelab.lan`).
   - `HEDGEDOC_SESSION_SECRET`: secreto de sesión. Genera uno con
     `openssl rand -hex 32`. Es obligatorio: sin él las sesiones se pierden en
     cada redespliegue.
4. Pulsa **Deploy the stack**.

Después de desplegar, redespliega el stack `system` para que Caddy cargue el host
`slides.homelab.lan`.
