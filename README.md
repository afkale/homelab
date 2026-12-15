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

Instala Docker Engine desde el repositorio `apt` oficial, siguiendo la
[documentación de Docker para Ubuntu](https://docs.docker.com/engine/install/ubuntu/#install-using-the-repository).

Si ya hay paquetes no oficiales instalados, desinstálalos antes (`docker.io`, `docker-compose`, etc.).
Consulta la guía enlazada para el detalle.

1. Configura el repositorio de Docker:

   ```sh
   # Clave GPG oficial de Docker
   sudo apt update
   sudo apt install ca-certificates curl
   sudo install -m 0755 -d /etc/apt/keyrings
   sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
   sudo chmod a+r /etc/apt/keyrings/docker.asc

   # Añade el repositorio a las fuentes de Apt
   sudo tee /etc/apt/sources.list.d/docker.sources <<EOF
   Types: deb
   URIs: https://download.docker.com/linux/ubuntu
   Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
   Components: stable
   Architectures: $(dpkg --print-architecture)
   Signed-By: /etc/apt/keyrings/docker.asc
   EOF

   sudo apt update
   ```

2. Instala los paquetes de Docker, incluido el plugin de Docker Compose:

   ```sh
   sudo apt install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
   ```

3. Comprueba la instalación:

   ```sh
   sudo docker run hello-world
   docker compose version
   ```

Para que los contenedores arranquen con el equipo, habilita el servicio de Docker:

```sh
sudo systemctl enable --now docker
```

### 3. Crear los directorios de configuración

```sh
sudo mkdir -p /srv/config/portainer/data
```

## Servicios

- **portainer**: Portainer CE para gestionar Docker desde el navegador.
  - Puertos: `8000` (edge agent), `9000` (HTTP) y `9443` (HTTPS).
  - Se reinicia automáticamente salvo que lo pares a mano.

## Red

- **global**: red tipo `bridge` compartida por los servicios de este proyecto.

## Volúmenes

La configuración vive en el servidor, en `/srv/config/`, y no en este repositorio.

- `/var/run/docker.sock` → Portainer, para gestionar el daemon de Docker local.
- `/srv/config/portainer/data` → datos de Portainer (`/data` dentro del contenedor).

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

Después, Portainer estará disponible en `https://<servidor>:9443`.

## Makefile

El `Makefile` reproduce algunos pasos de la instalación:

- `sudo make docker-install`: configura el repositorio de Docker e instala los paquetes.
- `sudo make docker-verify`: ejecuta `hello-world` y comprueba Docker Compose.
- `sudo make dirs`: crea `/srv/config/portainer/data`.
- `make up` y `make down`: arrancan y paran los servicios.
