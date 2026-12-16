# GLOSSARY

Vocabulario canónico de la ponencia. Una sola palabra para cada cosa, en todo el
material (diapositivas, guion, demo).

## Contenedor

Paquete que lleva una aplicación con sus librerías y configuración, y la ejecuta
aislada usando el kernel del anfitrión. La palabra por defecto de la charla: cuando
dudes entre "contenedor" y "servicio" hablando de piezas de Docker, di contenedor.

## Imagen

Plantilla congelada de la que se crea un contenedor. La relación imagen → contenedor
es la misma que ISO → máquina arrancada.

## Máquina virtual (VM)

Sistema operativo completo ejecutándose sobre hardware simulado por un hipervisor.
Contrafigura del contenedor: más aislada y más cara en recursos y arranque.

## Hipervisor

Software que crea y ejecuta máquinas virtuales simulando el hardware completo
(VirtualBox, VMware, Proxmox). Contrapeso del contenedor, que no simula hardware:
se apoya en el kernel del anfitrión.

## Kernel

Núcleo del sistema operativo: la capa que gestiona el hardware y de la que cuelgan
drivers y servicios. La VM trae el suyo; el contenedor comparte el del anfitrión.

## Docker

Herramienta más popular para crear y gestionar contenedores. En la charla nombra
primero el concepto (contenedor) y después la herramienta (Docker).

## Docker Compose

Fichero YAML que declara los contenedores de un proyecto, su red y sus volúmenes.
En la charla se explica como "el plano del homelab".

## Stack

Carpeta del repo con su `compose.yml` (por ejemplo `stacks/system`). Palabra
reservada para nombrar la estructura del repo, no para explicar conceptos.

## Servicio

Aplicación de la casa que ofrece algo al usuario (el DNS, el proxy, Jellyfin como
servicio de streaming). Se llama servicio cuando lo que importa es lo que ofrece,
no el contenedor que lo ejecuta.

## Proxy

Intermediario en una comunicación. Ver Proxy directo y Proxy inverso.

## Proxy directo (forward proxy)

Proxy delante del cliente: los dispositivos salen a internet a través de él. Ejemplo
cotidiano: el proxy de contenido de un instituto que filtra páginas.

## Proxy inverso (reverse proxy)

Proxy delante de los contenedores: recibe el tráfico entrante y lo reparte por el
nombre de dominio. En este homelab, Caddy.

## Servidor DNS

Sistema que traduce nombres de dominio a direcciones IP. Uno propio en casa resuelve
los nombres internos y filtra las consultas hacia internet.

## Dominio local

Nombre bajo el dominio de la red casera (`*.homelab.lan`) que resuelve el DNS
propio y reparte el proxy inverso.
