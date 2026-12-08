*This project has been created as part of the 42 curriculum by rha-le.*

# Inception

## Description
The goal of this project is to set up a small infrastructure composed of
different services under specific constraints using **Docker** and **Docker
Compose**. The infrastructure consists of three services, each running in its
own dedicated container, built from images created by the learner (no
pre-built images are pulled except the base Alpine/Debian images):

- **nginx** — the only entry point of the infrastructure, serving the site over
  HTTPS (TLS 1.2/1.3) on port 443.
- **wordpress** — WordPress together with php-fpm, without nginx.
- **mariadb** — the database server that stores the WordPress data.

The two persistent storages — the WordPress database and the WordPress website
files — are kept in Docker named volumes, so the data survives container
recreation. Everything is configured from a `.env` file and Docker secrets, and
the whole stack is built and launched with a single `make` command via the
root `Makefile` and `srcs/docker-compose.yml`.

### Virtual Machines vs Docker
A VM simulates a whole computer: it has to boot its own kernel and operating
system, and carry all the libraries and dependencies of the services it runs.
Containers, on the other hand, share the host kernel and are nothing more than
isolated processes. This makes containers much smaller, faster to start, and
cheaper in resources — but they are isolated from each other, which is exactly
the model this project uses: one container per service, connected through a
Docker network.

### Secrets vs Environment Variables
Environment variables (stored in `.env`) are convenient for non-sensitive
configuration like domain names, usernames and database names — but they are
visible in `docker inspect`, process listings, and logs. Docker secrets, used
for passwords in this project, are files mounted into the container at runtime
(`in /run/secrets/`), never baked into images or written to disk in plain text
beyond that mount, and never committed to the repository. The rule of thumb:
**environment variables for configuration, secrets for credentials**.

### Docker Network vs Host Network
A Docker bridge network (used here) gives each container its own IP inside an
isolated virtual network, with automatic DNS resolution by service name — the
WordPress container reaches MariaDB simply as `mariadb:3306`. A host network
instead shares the host's network stack with the container: no isolation,
ports collide, and service names don't resolve. The bridge network keeps the
infrastructure self-contained and lets nginx be the only container exposing a
port to the host.

### Docker Volumes vs Bind Mounts
A named volume is managed by Docker itself (stored under `/var/lib/docker/volumes`
by default), which makes it portable and independent of the host directory
layout. A bind mount maps a specific host path directly into the container,
which is fragile because the container depends on that exact path existing.
This project uses **named volumes** for the database and website files
(bind mounts are forbidden for these), configured with a driver option so their
data lives in `/home/$USER/data` on the host as required.

## Technical Notes

### What is SSL/TLS?
TLS (Transport Layer Security) is the protocol that encrypts traffic between
client and server. It uses certificates (X.509) with public-key cryptography:
the server presents a certificate containing its public key, the client
verifies it, and both sides then derive session keys so that all subsequent
traffic is confidential and tamper-proof. This project restricts nginx to
**TLS 1.2 and 1.3 only** — older versions (SSL, TLS 1.0/1.1) have known
vulnerabilities and are disabled.

### How HTTP and TLS work together
HTTP sends data in plain text: anyone who can intercept the traffic can read or
modify it. HTTPS is simply HTTP wrapped in a TLS layer. When a browser connects,
a TLS handshake first negotiates encryption (verifying the certificate, agreeing
on keys), and only then does the HTTP request/response flow inside the encrypted
tunnel. So HTTPS = HTTP + TLS, on the default port 443 — which is the only port
this infrastructure exposes.

### WordPress + php-fpm without nginx
WordPress is normally served by a web server, but here nginx only terminates TLS
and proxies PHP requests to php-fpm, which runs WordPress itself. The two
containers talk over the Docker network, so nginx is the single entry point
while WordPress logic lives in its own isolated container.

## Instructions

### Prerequisites

- A virtual machine with **Docker** and **Docker Compose** installed.
- Configured credientials in `secrets/` and `srcs/.env`
- A `hosts` entry on the VM so the domain resolves to the specified domain name
  set in `.env`.
- Configured data directories for docker named volumes.

For a more detailed setup see [Developer Documentation](./DEV_DOC.md)

### Build & Run

All commands are run from the repository root; the `Makefile` drives
`srcs/docker-compose.yml`:

```bash
make          # build the images and start all containers (detached)
make down     # stop and remove the containers
make start    # start already-created containers
make stop     # stop the containers without removing them
make clean    # stop, remove containers AND images and volumes
make rebuild  # clean + rebuild from scratch
```

The first `make` builds the three images (mariadb, wordpress, nginx) from their
Dockerfiles, then starts them in dependency order: MariaDB → WordPress → nginx.
Each service restarts automatically on crash (`restart: always`).

### Verify

- Check the containers: `docker-compose -f srcs/docker-compose.yml ps`
- Visit `https://example.42.fr` in a browser from the VM (accept the self-signed
  TLS certificate) — the WordPress site should load.
- Check the logs if something is off: `docker logs <mariadb|wordpress|nginx>`

## Resources

### AI usage
AI has helped:
    - in the creation of `README.md`, `USER_DOC.md` and `DEV_DOC.md`
    - in understanding and fixing the syntax of bash scripts
    - explaining/demonstrate various commands of docker, wp-cli,
    - finding resources
    - in debugging

- https://docs.docker.com/learn/content/what-is-a-container/?path=get-started-with-docker-containers#containers-versus-virtual-machines
- https://howhttpworks.com/guides/https-and-tls - How HTTP and TSL work together
- https://nginx.org/en/docs/http/configuring_https_servers.html - SSL in nginx
- https://oneuptime.com/blog/post/2026-01-16-docker-mysql-mariadb/view
- https://habib-mote.gitbook.io/learn-docker-fast
- https://mariadb.com/docs/server/server-management/automated-mariadb-deployment-and-administration/docker-and-mariadb/mariadb-server-docker-official-image-environment-variables
- https://www.youtube.com/watch?v=QkapYCIa8-c
- https://community.hetzner.com/tutorials/dockerizing-mariadb-with-alpine-linux/
- https://oneuptime.com/blog/post/2026-03-31-mysql-configure-my-cnf/view
- https://mariadb.com/docs/server/mariadb-quickstart-guides/installing-mariadb-server-guide
- https://wiki.alpinelinux.org/wiki/MariaDB?__goaway_challenge=cookie&__goaway_id=ebe325d2707c4aab39a8da489e350d99
- https://medium.com/@shrikeh/setting-up-nginx-and-php-fpm-in-docker-with-unix-sockets-6fdfbdc19f91
- https://www.inanzzz.com/index.php/post/q31r/using-unix-socket-for-php-fpm-and-nginx-docker-setup
- https://stackoverflow.com/questions/47056062/how-to-connect-nginx-to-php-fpm-using-unix-socket-in-docker
- https://stackoverflow.com/questions/22111060/what-is-the-difference-between-expose-and-publish-in-docker
- https://docs.docker.com/compose/how-tos/startup-order/
- https://docs.docker.com/build/building/best-practices/#entrypoint
- https://docs.docker.com/engine/swarm/secrets/ - Docker secrets
