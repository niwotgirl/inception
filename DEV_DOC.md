# Developer Documentation

## Goal of the project

This repository builds a Docker-based stack with:

- NGINX as the only public entrypoint on port 443
- WordPress running with php-fpm
- MariaDB as the database backend
- persistent named volumes for the WordPress files and database

## Prerequisites

You need:

- Docker Engine installed
- Docker Compose available
- a Linux environment or VM, as required by the subject

The project is designed to be started from the repository root using the provided Makefile.

## Configuration files and secrets

Main configuration files:

- `Makefile`
    Provides simple commands (e.g., make up, make down, make clean) to build, start, stop, and manage the Docker application without typing long Docker commands.
- `srcs/docker-compose.yml`
    Defines the application's services (Nginx, WordPress, MariaDB), their networks, volumes, ports, environment variables, and how they communicate with each other. This is the blueprint for the entire multi-container application.
- `srcs/.env`
    Stores non-sensitive configuration values, such as the domain name and other runtime settings used by Docker Compose. Sensitive information is managed through Docker secrets.
- `srcs/requirements/nginx/Dockerfile`
    Builds the custom Nginx image by installing Nginx and supporting tools, copying the configuration template and startup script, and starting the web server over HTTPS.
- `srcs/requirements/wordpress/Dockerfile`
    Builds the custom WordPress image by installing PHP-FPM, the required PHP extensions, and WP-CLI, copying the PHP-FPM configuration and initialization script, and starting the PHP-FPM service.
- `srcs/requirements/mariadb/Dockerfile`
    Builds the custom MariaDB image by installing MariaDB, copying the database configuration and initialization script, preparing the runtime environment, and starting the MariaDB server.

Sensitive values are stored in Docker secret files under `secrets/`:

- `secrets/credentials.txt`
- `secrets/db_password.txt`
- `secrets/db_root_password.txt`

The containers read these secrets at runtime from `/run/secrets/`.

## Build and launch the project

The application is built and started through the Makefile, which automates Docker Compose operations. Docker Compose creates the containers, networks, and volumes required to run the complete WordPress stack.

Docker Compose:
1. Reads docker-compose.yml.
2. Finds the Nginx, WordPress, and MariaDB services.
3. Builds the images using their Dockerfiles.
4. Creates the containers.
5. Creates the Docker network.
6. Mounts your volumes.
7. Starts the services.

Following are the commands and what they do: 
Build the images: make build

Start the stack: make up

Stop the stack: make down

Rebuild and restart: make restart

Show logs: make logs

## Container management commands

Useful commands while developing:

```bash
docker compose -f srcs/docker-compose.yml ps
docker compose -f srcs/docker-compose.yml logs -f
docker compose -f srcs/docker-compose.yml down
docker compose -f srcs/docker-compose.yml down -v
```

The `down -v` form removes volumes if you need a clean reset.

## Where data is stored and how it persists

The project uses Docker named volumes for persistent storage:

- WordPress files: `wordpress_files`
- MariaDB data: `mariadb_data`

These named volumes are configured to store their data inside the host machine's `/home/aabelkis/data` directory:

- WordPress volume data: `/home/aabelkis/data/wordpress`
- MariaDB volume data: `/home/aabelkis/data/mariadb`

Since the data is stored outside the containers, it persists across container restarts, rebuilds, and recreations.

Removing containers does not delete the persistent data. To start from a clean state, the named volumes must be removed before rebuilding the project.
```bash
docker volume rm <volume_name>