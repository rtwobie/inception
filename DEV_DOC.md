# Developer Documentation

## Repository layout

```
.
├── Makefile                     # entry point: builds & runs the whole stack
├── secrets/                     # Docker secret files
├── srcs/
│   ├── docker-compose.yml       # services, network, volumes, secrets
│   ├── .env.example             # template for .env
│   └── requirements/
│       ├── mariadb/             # Dockerfile + conf/my.cnf + tools/entrypoint
│       ├── wordpress/           # Dockerfile + tools/entrypoint
│       └── nginx/               # Dockerfile + conf/nginx.conf + tools/entrypoint
```

## Setting up the environment from scratch

### Prerequisites

- A virtual machine with **Docker** and **Docker Compose** installed.
- All images are built from the **penultimate stable Alpine** release,
  no pre-built images are pulled.

### Configuration files

1. Copy the environment template and adapt it:
   ```bash
   cp srcs/.env.example srcs/.env
   ```
   `.env` holds non-sensitive variables (`DOMAIN_NAME`, database name,
   usernames, emails). Passwords must NOT go here.
2. Create the secret files (mounted into containers as Docker secrets):
   ```bash
   mkdir -p secrets/ # The secrets directory must at root of the project
   echo "<mariadb password>"    > secrets/db_password.txt
   echo "<wordpress admin password>" > secrets/wp_admin_password.txt
   echo "<wordpress editor password>" > secrets/wp_user_password.txt
   ```
   These are referenced in `docker-compose.yml` under `secrets:` and read by the
   entrypoint scripts at `/run/secrets/`.
3. Create a `hosts` entry for the domain in the VM.
   Note: the domain name **must** match the `DOMAIN_NAME` set in `.env`
   ```
   echo "127.0.0.1 example.42.fr" | sudo tee -a /etc/hosts
   ```
4. Create the data directories used by the named volumes (the host machine paths
   required by the subject):
   ```bash
   mkdir -p ~/data/mariadb ~/data/wordpress
   ```

## Building and launching

The root `Makefile` wraps `docker-compose -f srcs/docker-compose.yml`:

| Command        | Effect                                              |
|----------------|-----------------------------------------------------|
| `make` / `make up` | build images if needed, start all services (detached) |
| `make down`    | stop and remove containers                          |
| `make start`   | start existing containers                           |
| `make stop`    | stop containers                                     |
| `make clean`   | `down -v --rmi all` (containers + images; volume definitions are removed but the host data under `/home/$USER/data` is NOT) |
| `make rebuild` | `clean` then `up` — full rebuild from scratch       |

Build order is handled by `depends_on`: **mariadb → wordpress → nginx**.
Each service has `restart: always`, so containers come back after a crash or a
VM reboot.

The entrypoints do the heavy lifting on first boot:
- **mariadb**: initializes the datadir (if empty), starts the server, creates
  the database/user, shuts down cleanly, then `exec mariadbd`.
- **wordpress**: downloads wp-cli + WordPress, waits for MariaDB,
  creates `wp-config.php`, runs `wp core install`, then `exec php-fpm85 -F`.
- **nginx**: generates a self-signed TLS certificate on first boot, then
  `exec nginx -g "daemon off;"`.

## Managing containers and volumes

```bash
docker compose -f srcs/docker-compose.yml ps          # service status
docker logs -f wordpress                              # follow logs
docker exec -it mariadb mariadb -u "$MARIADB_USER" -p wordpress   # DB shell
docker exec -it wordpress wp db check --allow-root    # WordPress ↔ DB check

docker volume ls                                      # list named volumes
docker volume inspect inception_mariadb-data          # see where data lives
docker volume inspect inception_wordpress-data
docker volume rm inception_mariadb-data               # removes the volume definition; host data survives
```

## Where the data is stored and how it persists

Two **named volumes** (bind mounts are forbidden for these) hold all persistent
data, and their host location is forced to `/home/$USER/data` via the `local`
driver options in `docker-compose.yml`:

| Volume                 | Container path        | Host path                    |
|------------------------|-----------------------|------------------------------|
| `mariadb-data`         | `/var/lib/mysql`      | `/home/$USER/data/mariadb` |
| `wordpress-data`       | `/var/www/html`       | `/home/$USER/data/wordpress` |

Because the data lives outside the container filesystem, it survives container
removal, volume removal and VM reboots: after a reboot (or even `make clean`),
`make` recreates the volumes on the same host paths and both the WordPress site
and the MariaDB database are intact. The `wordpress-data` volume
is shared with nginx (mounted read-only) so nginx serves the same files that
WordPress writes.

## Modifying a service configuration

1. Edit the relevant file (`srcs/requirements/<service>/conf/...`,
   `docker-compose.yml`, or `.env`).
2. Rebuild: `make rebuild` (or `make clean && make`).
3. Verify: `docker compose -f srcs/docker-compose.yml ps` and re-check the
   service (e.g. `curl -k -I https://example.42.fr`).

## Additional Checks
Check TLSv1.2/v1.3 works (refuse other versions):
```
openssl s_client -connect example.42.fr:443 -tls1_2 </dev/null
openssl s_client -connect example.42.fr:443 -tls1_3 </dev/null
openssl s_client -connect example.42.fr:443 -tls1_1 -provider legacy -provider default -cipher "DEFAULT@SECLEVEL=0" </dev/null 2>&1
```
