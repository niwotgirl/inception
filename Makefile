SHELL := /bin/bash
WP_DIR := ${HOME}/data/wordpress/
MDB_DIR := ${HOME}/data/mariadb/

all: build up

build: ${WP_DIR} ${MDB_DIR}
	docker compose -f srcs/docker-compose.yml build

up:
	docker compose -f srcs/docker-compose.yml up -d --remove-orphans

down:
	docker compose -f srcs/docker-compose.yml down

restart: down up

logs:
	docker compose -f srcs/docker-compose.yml logs -f

clean:
	docker compose -f srcs/docker-compose.yml down -v --rmi all --remove-orphans

fclean: clean
	sudo rm -rf ${WP_DIR} ${MDB_DIR}

${WP_DIR}:
	mkdir -p $@

${MDB_DIR}:
	mkdir -p $@

.PHONY: all build up down restart logs clean