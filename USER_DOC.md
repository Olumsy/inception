# User documentation

## What the stack provides

| Service | What it does |
|---|---|
| NGINX | The web server. It is the only entry point, on `https://lspiteri.42.fr` (port 443, HTTPS only). |
| WordPress | The website and its administration panel. |
| MariaDB | The database where WordPress stores its content and users. It cannot be reached from outside. |

## Start and stop the project

From the root of the repository:

| Command | Effect |
|---|---|
| `make` | Builds the images if needed and starts everything |
| `make stop` | Stops the containers, keeps everything |
| `make start` | Starts the stopped containers again |
| `make down` | Removes the containers, keeps the data |
| `make fclean` | Removes containers, images, volumes **and all the data** |

## Access the website and the administration panel

- Website: `https://lspiteri.42.fr`
- Administration panel: `https://lspiteri.42.fr/wp-admin`

The certificate is self-signed, so the browser shows a warning the first time: accept it to continue.
If the domain does not open, check that `/etc/hosts` contains `127.0.0.1 lspiteri.42.fr`.

## Credentials

| Account | User name | Password |
|---|---|---|
| WordPress administrator | `WP_ADMIN_USER` in `srcs/.env` | `secrets/wp_admin_password.txt` |
| WordPress second user (author) | `WP_USER` in `srcs/.env` | `secrets/wp_user_password.txt` |
| Database user | `MYSQL_USER` in `srcs/.env` | `secrets/db_password.txt` |
| Database root | `root` | `secrets/db_root_password.txt` |

These files are created on the first `make` and are never committed to git.
To change a password, edit the file **before** the first start; after that, change it from
WordPress or MariaDB, or run `make fclean` and `make` to start over.

## Check that the services are running

```bash
make ps
```
All three containers should be `Up`, and `mariadb` should be `healthy`.

```bash
make logs
```
shows the logs of every service. Other checks:

```bash
curl -k https://lspiteri.42.fr
```
returns the HTML of the site.

```bash
curl -k --tlsv1.1 --tls-max 1.1 https://lspiteri.42.fr
```
fails, because only TLSv1.2 and TLSv1.3 are accepted.
