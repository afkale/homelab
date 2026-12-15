# Homelab

Configuración de Docker Compose para el servidor del homelab.

## Instalación

### 1. Clonar el repositorio

Clona el proyecto en `/srv/homelab`. La URL es un ejemplo: sustitúyela por la del repositorio real.

```sh
sudo git clone https://github.com/afkale/homelab.git /srv/homelab
cd /srv/homelab
```

### 2. Instalar Docker

Instala Docker Engine con el script oficial de Docker para Ubuntu, que también instala el plugin de
Docker Compose y activa el servicio para que arranque con el equipo:

```sh
sudo make docker-install
```

El target descarga `https://get.docker.com` y lo ejecuta. Si ya hay paquetes no oficiales
instalados (`docker.io`, `docker-compose`, etc.), desinstálalos antes.

Comprueba la instalación:

```sh
sudo make docker-verify
```

Más detalle en la
[documentación de Docker para Ubuntu](https://docs.docker.com/engine/install/ubuntu/).

## Servicios

- **portainer**: Portainer CE para gestionar Docker desde el navegador.
  - Acceso normal: `https://portainer.homelab.lan`, a través de Caddy (stack `system`).
  - Puertos publicados como vía de emergencia: `8000` (edge agent), `9000` (HTTP) y `9443` (HTTPS).
  - Se reinicia automáticamente salvo que lo pares a mano.

## Red

- **global**: red tipo `bridge` compartida por los servicios de este proyecto.

## Volúmenes

- `/var/run/docker.sock` → Portainer, para gestionar el daemon de Docker local.
- `portainer_data` (volumen Docker) → datos de Portainer (`/data` dentro del contenedor).

## Uso

Ejecuta los comandos desde `/srv/homelab`.

Arrancar los servicios:

```sh
docker compose up -d
```

Parar y eliminar los contenedores:

```sh
docker compose down
```

Después, Portainer estará disponible en `https://portainer.homelab.lan`. Si Caddy falla, usa
`https://<servidor>:9443` como vía de emergencia.

Caddy y el resto de stacks se gestionan desde Portainer. Consulta [`stacks/README.md`](stacks/README.md).

## Makefile

El `Makefile` reproduce algunos pasos de la instalación:

- `sudo make docker-install`: descarga e instala Docker con el script oficial.
- `sudo make docker-verify`: ejecuta `hello-world` y comprueba Docker Compose.
- `make up` y `make down`: arrancan y paran los servicios.
