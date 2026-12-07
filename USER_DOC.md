# User Documentation

## What the stack provides

The stack is a small web infrastructure made of three containers, orchestrated
with Docker Compose:

| Service  | Role                                                                 |
|----------|----------------------------------------------------------------------|
| nginx    | The only entry point. Serves the website over HTTPS (TLS 1.2/1.3) on port 443 |
| wordpress| WordPress + php-fpm. Runs the site and the administration dashboard  |
| mariadb  | Database server that stores all WordPress content                    |

Data is persistent: the database and the website files are kept in Docker named
volumes on the host, so nothing is lost when containers
are stopped or the VM is rebooted.

## First-time setup
See [Developer Documentation](./DEV_DOC.md)

## Starting and stopping the project

Run all commands from the repository root:

```bash
make          # build images (if needed) and start everything
make stop     # stop the containers (data is kept)
make down     # stop and remove the containers (data is kept)
make clean    # remove containers and images (data in /home/$USER/data survives)
```

## Accessing the website and the admin panel

- **Website:** open `https://example.42.fr` in a browser.
  The connection is HTTPS only — `http://` (port 80) is refused.
  The certificate is self-signed, so accept the browser warning.
- **Administration dashboard:** open `https://example.42.fr/wp-admin` and sign in
  with the WordPress admin account (username and password configured at setup
  time — see `srcs/.env` and `secrets/wp_admin_password.txt`).

## Locating and managing credentials

Credentials are **never** stored in the Git repository or in the images.
They live in the `secrets/` folder and are mounted into the containers at
runtime:

| File                            | What it is                        |
|---------------------------------|-----------------------------------|
| `secrets/db_password.txt`       | MariaDB user password             |
| `secrets/wp_admin_password.txt` | WordPress admin password          |
| `secrets/wp_user_password.txt`  | WordPress editor password         |

Non-sensitive configuration (domain name, usernames, emails) is in `srcs/.env`.

To change a password: edit the file in `secrets/`, then run `make clean &&
make` so the containers pick up the new value.

## Checking that the services are running correctly

```bash
docker compose -f srcs/docker-compose.yml ps   # all 3 services should be "running"
docker logs mariadb                            # DB started without errors
docker logs wordpress                          # WordPress installed & php-fpm started
docker logs nginx                              # nginx listening on 443
```

Useful checks:

```bash
# The website answers over HTTPS:
curl -k -I https://example.42.fr           # expect: HTTP/2 200

# The TLS version in use (1.2 or 1.3):
openssl s_client -connect example.42.fr:443 -tls1_2
openssl s_client -connect example.42.fr:443 -tls1_3

# Plain HTTP must NOT work:
curl -I http://example.42.fr               # expect: connection refused

# Connect to the database (from inside the container):
docker exec -it mariadb mariadb -u <MARIADB_USER> -p wordpress
```
