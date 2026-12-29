*This project has been created as part of the 42 curriculum by lspiteri.*

# Inception

## Description

Inception sets up a small web infrastructure with Docker Compose, inside a virtual machine.
Three services each run in their own container, built from our own Dockerfiles on top of
`debian:bookworm` (the penultimate stable Debian release):

| Service | Role | Port (inside the network) |
|---|---|---|
| `nginx` | The only entry point. Serves HTTPS on port 443 with TLSv1.2/TLSv1.3 and forwards PHP requests to WordPress | 443 (published on the host) |
| `wordpress` | WordPress run by php-fpm, without a web server | 9000 |
| `mariadb` | The WordPress database | 3306 |

The website is reachable at `https://lspiteri.42.fr`.

### Project description

**How Docker is used.** Each service has a `Dockerfile` in `srcs/requirements/<service>/`, with a
`conf/` folder for its configuration and a `tools/` folder for its entrypoint script.
The `Makefile` calls `docker compose`, which builds the three images, creates the network
and the volumes, and starts the containers. Each image has the name of its service
(`nginx:inception`, `wordpress:inception`, `mariadb:inception`; the `latest` tag is not used).

**Main design choices.**
- **One process per container, as PID 1.** Each entrypoint script prepares the service on its
  first start (database creation, WordPress installation, TLS certificate) and then hands
  over with `exec "$@"`. The real daemon (`mysqld`, `php-fpm8.2 -F`, `nginx -g "daemon off;"`)
  becomes PID 1, runs in the foreground and receives the stop signals. No `tail -f`,
  `sleep infinity` or loop keeps a container alive.
- **Start order.** `wordpress` waits until `mariadb` passes its healthcheck, and `nginx` starts
  after `wordpress`.
- **Restart policy.** Every container has `restart: always`, so it comes back after a crash.
- **Configuration.** Non-secret settings (domain, database name, user names) are in `srcs/.env`.
  Passwords are Docker secrets, read from `/run/secrets/` by the entrypoint scripts.
- **TLS.** NGINX generates a self-signed certificate on its first start.

### Virtual Machines vs Docker
A virtual machine emulates a whole computer and runs its own kernel, so it is heavy and slow to
start but fully isolated. A Docker container shares the host's kernel and only isolates
processes, files and network with namespaces and cgroups: it starts in a second and uses very
little memory. This project uses both: the VM is the host, and the services run in containers inside it.

### Secrets vs Environment Variables
Environment variables are visible to anyone who can inspect the container (`docker inspect`)
and are often printed in logs, so they are fine for settings but not for passwords.
Docker secrets are files mounted read-only in `/run/secrets/` only in the containers that
declare them, and they never appear in the image or in `docker inspect`. Here, `.env` holds
the settings and contains no password, and `secrets/*.txt` hold the passwords and are ignored by git.

### Docker Network vs Host Network
With `network: host`, a container uses the host's network directly: every port it opens is
open on the host, and there is no isolation. A user-defined bridge network (`inception`)
gives the containers a private network where they reach each other by service name
(`mariadb:3306`, `wordpress:9000`). Only the ports listed in `ports:` are published, which is
why NGINX on port 443 is the only way in.

### Docker Volumes vs Bind Mounts
A bind mount maps any host path into a container; Docker does not manage it.
A named volume is created and managed by Docker (`docker volume ls`, `docker volume rm`) and
can be shared between containers by name. The two volumes of this project (`mariadb_data`,
`wordpress_data`) are named volumes; their `driver_opts` tell the local driver to store the
data in `/home/lspiteri/data/` on the host, as the subject requires.

## Instructions

Requirements: a Linux VM with Docker Engine, the Docker Compose plugin and `make`.

1. Point the domain to the VM by adding this line to `/etc/hosts`:
   ```
   127.0.0.1 lspiteri.42.fr
   ```
2. From the root of the repository:
   ```bash
   make
   ```
   On the first run, `make` generates a random password in each missing file of `secrets/`.
3. Open `https://lspiteri.42.fr` and accept the self-signed certificate.

Other rules: `make down`, `make stop`, `make start`, `make ps`, `make logs`, `make fclean`
(removes containers, images, volumes and the data in `/home/lspiteri/data`), `make re`.

More details: [USER_DOC.md](USER_DOC.md) for users, [DEV_DOC.md](DEV_DOC.md) for developers.

## Resources

- [Docker documentation](https://docs.docker.com/), especially the
  [Dockerfile best practices](https://docs.docker.com/build/building/best-practices/) and the
  [Compose file reference](https://docs.docker.com/reference/compose-file/)
- [Docker secrets in Compose](https://docs.docker.com/compose/how-tos/use-secrets/)
- [NGINX documentation](https://nginx.org/en/docs/), [ngx_http_ssl_module](https://nginx.org/en/docs/http/ngx_http_ssl_module.html)
- [MariaDB Knowledge Base](https://mariadb.com/kb/en/)
- [WP-CLI commands](https://developer.wordpress.org/cli/commands/)
- [PHP-FPM configuration](https://www.php.net/manual/en/install.fpm.configuration.php)

### Use of AI
An AI assistant (Claude) was used to write a first version of the Dockerfiles, the entrypoint
scripts, the Makefile and the documentation. Every file was then reviewed, tested and
explained, so that each choice can be justified during the evaluation.
