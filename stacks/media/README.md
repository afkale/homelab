# Stack: media

Stack básico de arr con descargas, biblioteca y peticiones. Sin VPN.

Servicios:

- **prowlarr**: indexadores. Conéctalo a Sonarr y Radarr.
- **sonarr**: series.
- **radarr**: películas.
- **qbittorrent**: cliente de descargas. Publica el puerto `6881` TCP/UDP para conexiones entrantes.
- **jellyfin**: servidor multimedia.
- **seerr**: peticiones de contenido.
- **filebrowser**: gestor de archivos del navegador, limitado a `MEDIA_PATH`
  (lectura y escritura).

Hosts (a través de Caddy del stack `system`):

- `https://prowlarr.homelab.lan`
- `https://sonarr.homelab.lan`
- `https://radarr.homelab.lan`
- `https://qbittorrent.homelab.lan`
- `https://jellyfin.homelab.lan`
- `https://seerr.homelab.lan`
- `https://files.homelab.lan`

## Requisitos

- La red `global` debe existir (compose raíz).
- El stack `system` debe estar desplegado, porque Caddy enruta estos hosts. Tras añadir
  los hosts nuevos, redespliega `system`.

## Importar en Portainer

1. Ve a **Stacks** → **Add stack**, con el nombre `media`.
2. Selecciona **Web editor** y pega el contenido de `compose.yml`.
3. En **Environment variables**, añade las variables de `.env.example`:
   - `MEDIA_PATH`: ruta de almacenamiento en el servidor (por defecto `/srv/storage/media`).
   - `TZ`, `PUID` y `PGID`: zona horaria y usuario de los contenedores.
4. Pulsa **Deploy the stack**.

## Rutas dentro de las aplicaciones

- Sonarr y Radarr: biblioteca en `/data/media`, descargas en `/downloads`.
- qBittorrent: descargas en `/downloads`.
- Jellyfin: biblioteca en `/data/media`.

Configura estas rutas en cada aplicación al primer arranque, para que los
enlaces duros y las importaciones funcionen dentro del mismo sistema de ficheros.

## Filebrowser

Filebrowser ve `MEDIA_PATH` como `/srv`. El usuario inicial es `admin` con contraseña
`admin`: cámbiala en el primer acceso, desde la configuración de usuarios.

Filebrowser corre como `PUID:PGID`, igual que el resto de servicios. Para que pueda escribir,
`MEDIA_PATH` debe ser propiedad de ese usuario. Antes del primer despliegue, en el servidor:

```sh
sudo make media-dirs
```

El target crea `MEDIA_PATH/downloads` y da la propiedad a `PUID:PGID` (por defecto 1000:1000).
Si cambias `MEDIA_PATH`, pásalo también al comando: `sudo make media-dirs MEDIA_PATH=/ruta`.

## qBittorrent y Host header

qBittorrent valida la cabecera `Host`. Para acceder por `qbittorrent.homelab.lan`, añade
ese nombre en **Options** → **WebUI** → **Server domains**. Si no, verás error de acceso.
