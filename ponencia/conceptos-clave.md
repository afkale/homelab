# Conceptos clave para la ponencia

## 1. Contenedores

**Qué es.** Un contenedor empaqueta una aplicación con todo lo que necesita para
funcionar (binarios, librerías, configuración) y la ejecuta aislada del resto del
sistema. Docker es la herramienta más popular para crearlos y gestionarlos.

**Cómo explicarlo en la sala.** No hace falta analogía: están estudiando este temario,
tienen contexto. La forma funciona en dos pasos:

1. Lanza las preguntas sencillas: "¿cómo arrancáis un proyecto de Python? ¿y una VM en
   VirtualBox?". Que lo digan ellos.
2. Remata: "para el proyecto de Python: entorno virtual, instalar dependencias,
   fijar versiones... y rezar para que en la máquina del profe funcione igual. El
   contenedor es ese paquete completo, empaquetado una vez y funcionando igual en
   cualquier sitio".

**Contenedor vs máquina virtual.** La diferencia clave está en **qué virtualiza
cada uno**:

| Aspecto    | VM tradicional        | Contenedor                      |
| ---------- | --------------------- | ------------------------------- |
| Virtualiza | Hardware completo     | Se apoya en el kernel del host  |
| Guest      | SO entero (GB)        | La app y sus librerías (MB)     |
| Arranque   | Minutos               | Segundos                        |

Dos palabras que conviene tener claras antes de seguir:

- **Hipervisor**: el software que crea y ejecuta máquinas virtuales simulando el
  hardware completo (VirtualBox, VMware, Proxmox).
- **Kernel**: el núcleo del sistema operativo, la capa que gestiona el hardware y de
  la que cuelgan drivers y servicios.

El aislamiento del contenedor es más ligero que el de un hipervisor (namespaces y
cgroups frente a hardware simulado), y a cambio el coste es mínimo. Ahí está el
compromiso: la VM trabaja más y aísla más; el contenedor trabaja menos y aísla menos.

**Qué lleva dentro un contenedor (y qué no).** Lleva: la aplicación, sus librerías y
dependencias, y su configuración. Lo que no lleva: kernel ni sistema operativo
completo, porque **usa el kernel del anfitrión**, que ya está arrancado. Eso explica
los números de la tabla: la VM repite todo el trabajo de un ordenador (kernel,
drivers, servicios...), el contenedor solo añade su app sobre una base que comparte.
De ahí los megas frente a los gigas, y los segundos frente a los minutos. Y un matiz
honesto: "más ligero" no es "mejor siempre", el aislamiento de un contenedor es más
débil que el de una VM.

**Docker y Docker Compose.** Dos conceptos que caen seguro si hay preguntas:

- **Imagen**: la plantilla congelada (como una ISO). **Contenedor**: la instancia en
  ejecución de esa imagen (como el portátil arrancado desde la ISO).
- **Docker Compose**: un fichero YAML que describe los contenedores que quieres tener
  funcionando, cómo se conectan entre sí y dónde guardan sus datos. Cada stack de este
  repo es un `compose.yml`: es literalmente el plano del homelab.
- **Registro**: de dónde se descargan las imágenes (Docker Hub, `lscr.io`,
  `ghcr.io`).

**Alternativas a Docker:**

- **Podman**: gestor de contenedores de Red Hat. Compatible con el CLI de Docker
  (`alias docker=podman` funciona casi siempre), sin demonio (daemonless) y pensado
  para funcionar **rootless** (sin privilegios de root), lo que es más seguro. Es la
  primera alternativa que conviene nombrar; en Fedora/RHEL ya es el estándar.
- **containerd / nerdctl**: el motor que Docker usa por debajo; a nivel bajo, poco
  interesante para un homelab pero útil saber que existe.
- **LXC/LXD**: contenedores "de sistema", más parecidos a una VM ligera (arrancan un
  SO entero). Común en Proxmox, que muchos homelabs usan.
- **Kubernetes (k3s, MicroK8s)**: orquestación de contenedores en clúster. Nombrarlo
  solo para decir "esto es lo siguiente, no para empezar": en un homelab es
  complejidad innecesaria.

---

## 2. Proxy inverso

**Qué es un proxy.** Un intermediario. En su versión clásica se coloca **entre el
cliente e internet**: los dispositivos de la red salen a internet a través de él, y
en el camino puede cachear, filtrar o registrar el tráfico. El proxy de contenido
del instituto que bloqueaba páginas es exactamente eso.

**El proxy inverso.** El mismo intermediario, pero al otro lado: se coloca **entre
el contenedor que ofrece el servicio y el cliente que lo consume**, y recibe el
tráfico que llega desde fuera. Todos los contenedores comparten los puertos 80/443
y el proxy los reparte por el nombre del dominio (`jellyfin.homelab.lan` →
contenedor `jellyfin:8096`).

**Por qué es el concepto más importante de la charla.** Sin proxy inverso, cada
servicio necesita su propio puerto (`:8096`, `:5055`, `:8989`...). Con proxy inverso,
todo es HTTPS por el 443 con nombres normales. Es la diferencia entre "un montón de
puertos" y "una dirección de verdad".

**El beneficio de seguridad, que es el argumento fuerte.** Con un solo puerto
expuesto, la superficie de ataque de tu red es mínima: un único punto que endurecer,
auditar y vigilar en los logs, mientras el firewall deja inalcanzable todo lo demás.
Si algo sufre un ataque, es el proxy (que está hecho, parcheado y vigilado para
aguantarlo), no los quince contenedores de detrás. Y de regalo, las comunicaciones
van cifradas de punta a punta.

**Analogía.** Una centralita telefónica: marcas la extensión (el dominio) y la
centralita te conecta con quien buscas (el contenedor), sin que el resto de la
empresa publique su número. Solo el número de la centralita es público.

**Concepto par para aclarar: proxy directo (forward proxy).** El cliente lo usa para
salir a internet; el inverso recibe el tráfico que entra hacia los contenedores.
Directo = entre el cliente e internet; inverso = entre el cliente y el contenedor.

**Alternativas:**

- **Nginx**: el clásico, gigante en producción. Config por ficheros, muy potente,
  más verborreico. **Nginx Proxy Manager** le pone interfaz gráfica encima y es la
  opción habitual en homelabs que quieren "Caddy con GUI".
- **Traefik**: el favorito del ecosistema cloud-native. Se configura con **labels**
  en los propios contenedores y descubre los servicios solo: añades un contenedor y
  el proxy lo detecta. Encaja mejor con Kubernetes/Docker Swarm.
- **HAProxy**: especialista en balanceo de carga y rendimiento bruto; sin TLS
  "mágico" ni descubrimiento. Más perfil ASIR-redes que homelab doméstico.
- **Apache httpd**: el veterano; sigue siendo válido, menos moda hoy en día.

Frase para la charla: "Caddy, Traefik y Nginx resuelven lo mismo; cambian el
modo de configurarlo: fichero, labels o GUI".

---

## 3. Gestión gráfica de Docker

**Qué es.** Interfaces web para ver y controlar contenedores sin vivir en la terminal:
logs, estado, reinicios, despliegue de stacks.

**Por qué mostrarlo en la ponencia.** Reduce el miedo escénico: "no vais a pasar la
vida pegando comandos". Mostrar Portainer con un stack levantado es un momento
visual fuerte.

**Alternativas (aquí hay cultura de homelab, mencionar 2-3):**

- **Portainer**: el más completo. Gestiona Docker, Swarm, Kubernetes, usuarios,
  roles... también su contra: cada vez más funcionalidades de pago (Business
  Edition) y más pesado.
- **Dockge**: del autor de Uptime Kuma. Enfocado exclusivamente a stacks de Docker
  Compose: los gestiona por carpetas (`/opt/stacks`) y el fichero `compose.yml` es
  el dueño de la verdad (la GUI edita el fichero, no una base de datos oculta).
  Filosofía minimalista, ideal para homelabs.
- **Arcane**: alternativa moderna y ligera a Portainer. Interfaz actual, gestión de
  stacks y de eventos, ligada al ecosistema Compose. La opción "fresca" del momento.
- **Yacht**: en la misma categoría que Dockge, desarrollo más parado; mencionar solo
  si preguntan.
- **lazydocker / ctop**: gestión en terminal (TUI). Guiño para el público de la
  terminal sin salir de la charla.
- **Coolify / Dokploy**: un escalón arriba, se acercan a un PaaS autoalojado (despliegue
  de apps desde Git con HTTPS y bases de datos incluidos). Nombrarlas como "lo que
  montaríais si os dedicáis a desplegar vuestros proyectos de DAM".

---

## 4. Servidor DNS

**Qué es.** El sistema que traduce nombres de dominio a direcciones IP: sin él, la web
sería una lista de números. Un **servidor DNS propio** en casa hace dos trabajos a la
vez: resuelve los nombres internos (`jellyfin.homelab.lan` → IP del servidor) y
gestiona las consultas hacia internet del resto de la red.

**Por qué encaja en la charla.** Es la pieza que cierra el círculo del proxy inverso:
Caddy reparte el tráfico por el nombre del dominio, pero **algo tiene que saber** que
`jellyfin.homelab.lan` es tu servidor. Ese "algo" es el DNS local. Además da el momento
"uau" más grande: bloquear anuncios a nivel de red, en la TV y el móvil, sin instalar
nada en cada dispositivo.

**Cómo funciona, en tres pasos (nivel charla):**

1. Un dispositivo pregunta "¿quién es `jellyfin.homelab.lan`?" a su servidor DNS
   configurado (ahora: tu DNS propio).
2. Si el nombre es de tu dominio local, tu DNS responde con la IP del servidor. Si no,
   lo pregunta "aguas arriba" (root → TLD → autoritativo, o un upstream como 1.1.1.1).
3. La respuesta se guarda en **caché** un tiempo (el TTL), para no repetir la pregunta.

**Analogía.** El filtro de llamadas de los móviles de hoy: cada llamada entrante pasa
por el filtro, que la contrasta con una lista, bloquea las sospechosas y deja pasar
el resto. Tu DNS propio es ese filtro para todo el tráfico de la red: revisa cada
consulta, bloquea las que van a servidores de anuncios y rastreadores, y deja pasar
las legítimas... y encima sabe de memoria los números de la casa
(`jellyfin.homelab.lan`).

**Alternativas:**

- **AdGuard Home**: bloqueo de anuncios y rastreadores a nivel de red + DNS interno
  con reescrituras (`*.homelab.lan` → tu IP con una sola regla wildcard). Interfaz
  moderna, todo en uno. La opción más completa para un homelab actual.
- **Pi-hole**: el clásico del bloqueo de anuncios por DNS. Muy popular, mucha
  documentación y gráficas. Necesita algo más de bricolaje (DHCP o reglas por IP).
- **Unbound**: DNS recursivo y de caché, sin bloqueo de anuncios por sí solo (suele
  combinarse con Pi-hole). Perfil ASIR puro: entiendes la consulta desde la raíz.
- **dnsmasq**: minimalista, resolución + DHCP en un solo binario. El que llevan por
  dentro muchos routers. Ligero, sin GUI.
- **Technitium DNS**: servidor DNS completo (autoritativo + recursivo + bloqueo) con
  GUI web. Menos conocido, muy potente.
- **BIND/CoreDNS**: los estándares de la industria (el DNS "de verdad" de internet y
  de Kubernetes). Nombrarlos para que sepan que existen, no para montarlos en casa.

---

## 5. Cómo acceder desde fuera (y el precio de cada camino)

La regla de oro del homelab doméstico: no abrir puertos sin saber qué se expone. Si
se quiere acceso externo, hay cuatro caminos reales, y cada uno cuesta algo distinto:

- **DNS directo: el registro del dominio apunta a tu IP pública.** El camino más
  simple y gratis: das de alta el registro en el proveedor de tu dominio y ya. El
  precio: tu IP queda pública (escaneos automáticos en minutos), estás abriendo
  puertos en el router, y si tu IP es dinámica necesitas un servicio DDNS (DuckDNS,
  por ejemplo). Es el camino con más responsabilidad: la seguridad la pones tú.

- **Túnel de nube (Cloudflare Tunnel, ngrok...).** Un agente en tu servidor
  (`cloudflared`, en el caso de Cloudflare) abre una conexión saliente hacia la nube
  y el tráfico entra por ahí: ningún puerto abierto y tu IP oculta. El precio: el
  tráfico pasa por un tercero (Cloudflare), que inspecciona lo que pasa, y dependes
  de sus límites y su disponibilidad.

- **VPS intermedio.** Un servidor barato (unos euros al mes) con IP fija: las
  peticiones llegan al VPS y este las túnelea a tu casa. Oculta tu IP y tienes
  control total del camino. El precio: pagar el VPS y mantener un sistema más.

- **VPN a casa (Tailscale, WireGuard).** No expones nada: te conectas a tu red como
  si estuvieras en ella. El precio: es para ti, no para compartir; si quieres dar
  acceso a un amigo, tiene que entrar en tu VPN.

Recomendación por defecto para la charla: VPN para ti, túnel de nube si quieres
compartir sin abrir puertos.

---

## 6. Otros conceptos rápidos (por si salen)

- **Volúmenes y bind mounts**: los datos viven fuera del contenedor; borrar el
  contenedor no borra los datos, y ese es el motivo por el que todos los servicios del
  repo declaran volúmenes. Analogía: el contenedor es el cajón del escritorio, el
  volumen es la estantería que sobrevive a cada mudanza.

- **Redes de Docker**: los contenedores se hablan por nombre dentro de una red
  (`reverse_proxy portainer:9000` en el Caddyfile usa el nombre del servicio, no una
  IP). La red `global` del repo es un puente compartido por todos los stacks.

- **Variables de entorno y secretos**: contraseñas fuera del código
  (`${DG_PASSWORD:?define DG_PASSWORD...}`). En un fichero `.env` que nunca se sube al
  repositorio. Concepto que refuerza la parte de seguridad de la charla.

- **TLS interno vs Let's Encrypt**: para dominios `.lan` hace falta una CA propia
  (confianza manual en el navegador) o certificados DNS de Let's Encrypt con un
  dominio público. Es una pregunta que caerá seguro.

- **DNS local**: ver la sección 4; es lo que hace que `jellyfin.homelab.lan` resuelva
  dentro de casa antes de que el proxy reparta el tráfico.

- **Backups**: lo primero que se olvida y lo único que se echa de menos el día del
  desastre. `rsync`, `restic`, `borg`... una mención basta.

---

## 7. Para seguir explorando

Dos direcciones, cada una para una cosa:

**Awesome-Selfhosted** ([awesome-selfhosted.net](https://awesome-selfhosted.net)): el
catálogo de referencia del self-hosting. Lista mantenida por la comunidad con cientos
de servicios que puedes montar en casa, organizados por categoría (media,
productividad, redes, seguridad...), con su licencia y su estado de mantenimiento.
Para descubrir qué existe.

**Awesome-Stacks** ([github.com/ethibox/awesome-stacks](https://github.com/ethibox/awesome-stacks)):
plantillas de `compose.yml` listas para desplegar, un stack por carpeta. Para pasar
del "quiero montarlo" al "funcionando" sin escribir el fichero desde cero.

Es el cierre natural de la charla: la pregunta que quieres que les ruede por la cabeza
es "¿qué más puedo montar yo?". Respuesta: "el catálogo está aquí y las plantillas
aquí; el límite es lo que quieras sostener tú".
