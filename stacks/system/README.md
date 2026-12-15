# Stack: system

Stack de sistema con dos servicios, ambos accesibles a través de Caddy:

- **caddy**: proxy inverso con TLS interno. Su Caddyfile está dentro de `compose.yml`
  (`configs: content:`), así que se edita desde Portainer.
- **dockgraph**: visualizador de la infraestructura Docker. No publica puertos.

Hosts:

- `https://portainer.homelab.lan`
- `https://dockgraph.homelab.lan`

## Requisitos

- La red `global` debe existir. Créala levantando el compose raíz del repositorio:

  ```sh
  cd /srv/homelab
  docker compose up -d
  ```

## Preparación

Crea los directorios y la contraseña de Dockgraph en el servidor:

```sh
sudo mkdir -p /srv/config/caddy/data /srv/config/caddy/config /srv/config/dockgraph
printf '%s' 'tu-contraseña' | sudo tee /srv/config/dockgraph/password > /dev/null
sudo chmod 600 /srv/config/dockgraph/password
```

## Importar en Portainer

1. Ve a **Stacks** → **Add stack**, con el nombre `system`.
2. Selecciona **Web editor** y pega el contenido de `compose.yml`.
3. En **Environment variables**, añade las variables de `.env.example`
   (`DOMAIN` y `CONFIG_DIR`).
4. Pulsa **Deploy the stack**.

Para cambiar el Caddyfile, edita el stack en Portainer y redespliega. Compose recrea
el contenedor de Caddy con la nueva configuración.

## Confianza TLS

Caddy usa una CA interna (`tls internal`). Para que el navegador no avise, importa el
certificado raíz de Caddy en tu equipo. Está dentro del contenedor, en
`/data/caddy/pki/authorities/local/root.crt`.

## Puertos

- Caddy publica `80` y `443`.
- Portainer conserva sus puertos publicados (`8000`, `9000`, `9443`) como vía de
  emergencia si Caddy falla.
