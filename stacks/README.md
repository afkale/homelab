# Stacks

Plantillas de stacks de Docker Compose para desplegar desde Portainer.

## Convención

- Una carpeta por stack: `stacks/<nombre>/`.
- Cada carpeta contiene:
  - `compose.yml`: la plantilla que se pega en el editor web de Portainer.
  - `.env.example`: las variables que hay que rellenar en Portainer.
  - `README.md`: los pasos previos y la importación.
- Los datos y la configuración del servidor viven en `/srv/config/<stack>/`, no en el repositorio.

## Stacks disponibles

- [`system`](system/README.md): Caddy como proxy y Dockgraph para visualizar la infraestructura.

## Importar en Portainer

1. Crea los directorios y secretos que indique el README del stack.
2. En Portainer, ve a **Stacks** → **Add stack** → **Web editor**.
3. Pega el contenido de `compose.yml`.
4. En **Environment variables**, añade las variables de `.env.example`.
5. Pulsa **Deploy the stack**.

Los stacks se editan desde Portainer, no desde Git: los cambios hechos en la UI
se conservan porque Portainer no los sobrescribe.
