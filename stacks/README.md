# Stacks

Plantillas de stacks de Docker Compose para desplegar desde Portainer.

## Convención

- Una carpeta por stack: `stacks/<nombre>/`.
- Cada carpeta contiene:
  - `compose.yml`: la plantilla que se pega en el editor web de Portainer.
  - `.env.example`: las variables que hay que rellenar en Portainer.
  - `README.md`: los pasos previos y la importación.
- Los datos de los contenedores van en volúmenes de Docker. Los secretos van en las
  variables de entorno del stack, no en ficheros del servidor.

Para añadir un stack o un servicio nuevo, sigue [ADDING.md](ADDING.md).

## Stacks disponibles

- [`system`](system/README.md): Caddy como proxy y Dockgraph para visualizar la infraestructura.
- [`media`](media/README.md): Prowlarr, Sonarr, Radarr, qBittorrent, Jellyfin, Seerr y Filebrowser, sin VPN.
- [`docs`](docs/README.md): HedgeDoc, notas Markdown colaborativas con modo presentación.

## Importar en Portainer

1. En Portainer, ve a **Stacks** → **Add stack**.
2. Selecciona **Web editor** y pega el contenido de `compose.yml`.
3. En **Environment variables**, añade las variables de `.env.example`.
4. Pulsa **Deploy the stack**.

Los stacks se editan desde Portainer, no desde Git: los cambios hechos en la UI
se conservan porque Portainer no los sobrescribe.
