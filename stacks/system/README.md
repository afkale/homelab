# Stack: system

Stack de sistema con tres servicios, accesibles a través de Caddy:

- **caddy**: proxy inverso con TLS interno. Su Caddyfile está dentro de `compose.yml`
  (`configs: content:`), así que se edita desde Portainer. Sus datos van en volúmenes
  de Docker (`caddy_data` y `caddy_config`).
- **dockgraph**: visualizador de la infraestructura Docker. No publica puertos. Su
  contraseña se pasa como variable `DG_PASSWORD`.
- **adguard**: AdGuard Home, servidor DNS con bloqueo de anuncios. Publica el puerto
  `53` (TCP y UDP) en el host para que los clientes de la LAN lo usen como DNS; la
  interfaz web no publica puertos y va detrás de Caddy. Sus datos van en volúmenes
  de Docker (`adguard_conf` y `adguard_work`).

Hosts:

- `https://portainer.homelab.lan`
- `https://dockgraph.homelab.lan`
- `https://adguard.homelab.lan`
- Los servicios del stack `media` (`prowlarr`, `sonarr`, `radarr`, `qbittorrent`,
  `jellyfin`, `seerr` y `files`) y del stack `docs` (`slides`), en `*.homelab.lan`. Caddy los
  enruta aquí, así que hay que redesplegar `system` cuando se añadan.

## AdGuard Home

- La interfaz web escucha en el puerto interno `80` (así viene en la configuración
  de la imagen), y es a donde apunta Caddy: entra en `https://adguard.homelab.lan`.
- Si se despliega con el volumen `adguard_conf` vacío, el asistente inicial escucha
  en el `3000`: en `https://adguard.homelab.lan` no se verá nada hasta completarlo.
  Accede al asistente por otro medio (por ejemplo `docker exec` o la IP del
  contenedor) o publica el `3000` temporalmente, y deja la web en el puerto `80`
  para que el proxy funcione sin cambios. El usuario y contraseña de AdGuard se
  crean en el asistente, no son variables del stack.
- Apunta el DNS de los clientes de la LAN a la IP del servidor (puerto `53`).
- No necesita `PUID`/`PGID` ni `MEDIA_PATH`: la imagen oficial no es de linuxserver
  y no toca medios.

El puerto `53` se publica solo en la IP LAN (`HOMELAB_LOCAL_IP`), no en `0.0.0.0`:
`systemd-resolved` mantiene su stub en `127.0.0.53:53`, que impediría publicar en
todas las interfaces. Por eso esa variable es obligatoria y la IP del servidor debe
ser fija. No hace falta tocar `systemd-resolved`.

## Requisitos

- La red `global` debe existir. Créala levantando el compose raíz del repositorio:

  ```sh
  cd /srv/homelab
  docker compose up -d
  ```

## Importar en Portainer

1. Ve a **Stacks** → **Add stack**, con el nombre `system`.
2. Selecciona **Web editor** y pega el contenido de `compose.yml`.
3. En **Environment variables**, añade las variables de `.env.example`:
   - `DOMAIN`: dominio local (por defecto `homelab.lan`).
   - `DG_PASSWORD`: contraseña de Dockgraph. Es obligatoria.
   - `HOMELAB_LOCAL_IP`: IP local fija del servidor, para el DNS de AdGuard. Es obligatoria.
4. Pulsa **Deploy the stack**.

Para cambiar el Caddyfile o la contraseña, edita el stack en Portainer y redespliega.

## Confianza TLS

Caddy usa una CA interna (`tls internal`). Para que el navegador no avise, importa su
certificado raíz en tu equipo. Puedes copiarlo desde el contenedor:

```sh
docker cp caddy:/data/caddy/pki/authorities/local/root.crt ./caddy-root.crt
```

## Puertos

- Caddy publica `80` y `443`.
- AdGuard publica `53` (TCP y UDP) solo en la IP LAN (`HOMELAB_LOCAL_IP`), porque es
  un servidor DNS y publicar en `0.0.0.0` choca con el stub de `systemd-resolved`.
- Portainer conserva sus puertos publicados (`8000`, `9000`, `9443`) como vía de
  emergencia si Caddy falla.
