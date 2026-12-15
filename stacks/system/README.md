# Stack: system

Stack de sistema con dos servicios, ambos accesibles a través de Caddy:

- **caddy**: proxy inverso con TLS interno. Su Caddyfile está dentro de `compose.yml`
  (`configs: content:`), así que se edita desde Portainer. Sus datos van en volúmenes
  de Docker (`caddy_data` y `caddy_config`).
- **dockgraph**: visualizador de la infraestructura Docker. No publica puertos. Su
  contraseña se pasa como variable `DG_PASSWORD`.

Hosts:

- `https://portainer.homelab.lan`
- `https://dockgraph.homelab.lan`
- Los servicios del stack `media` (`prowlarr`, `sonarr`, `radarr`, `qbittorrent`,
  `jellyfin`, `seerr` y `files`, en `*.homelab.lan`). Caddy los enruta aquí, así que hay que
  redesplegar `system` cuando se añadan.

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
- Portainer conserva sus puertos publicados (`8000`, `9000`, `9443`) como vía de
  emergencia si Caddy falla.
