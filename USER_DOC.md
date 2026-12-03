# User Documentation

## What this stack provides

This project runs a small web stack made of three services:

- **NGINX**: the only public entrypoint, exposed on port **443** with TLS.
- **WordPress + php-fpm**: serves the website application.
- **MariaDB**: stores the WordPress database.

The stack uses Docker named volumes so your website files and database data persist across restarts.

## Start and stop the project

From the repository root, start the stack with:

```bash
make up
```

To stop the containers:

```bash
make down
```

If you want to rebuild the images and start again:

```bash
make build
make up
```

## Access the website and administration panel

Open the website in your browser at:

```text
https://localhost
```

Because the certificate is self-signed, your browser may show a warning. That is expected for this project.

To access the WordPress admin panel, open:

```text
https://localhost/wp-admin
```

Use the administrator credentials stored in the secret file created for the project.

## Locate and manage credentials

Credentials are stored as Docker secrets in the repository under:

- `secrets/credentials.txt`
- `secrets/db_password.txt`
- `secrets/db_root_password.txt`

These files are mounted into the containers at runtime. Do not place passwords directly in Dockerfiles.

If you need to change credentials, update the secret files and rebuild/restart the stack.

## Check that the services are running correctly

You can verify the stack with:

```bash
docker compose -f srcs/docker-compose.yml ps
```

You can also check the HTTPS endpoint:

```bash
curl -kI https://localhost
```

Expected result: `HTTP/1.1 200 OK`.

If something looks wrong, inspect the logs:

```bash
docker compose -f srcs/docker-compose.yml logs -f
```
