#!/bin/sh

set -e

prepare_certificate() {
  mkdir -p /etc/nginx/ssl

  if [ ! -f /etc/nginx/ssl/nginx.crt ]; then
    openssl req -x509 -nodes -days 365 -newkey rsa:2048 -sha256 \
      -out /etc/nginx/ssl/nginx.crt \
      -keyout /etc/nginx/ssl/nginx.key \
      -subj "/C=FR/ST=Paris/L=Paris/O=42 School/OU=aabelkis/CN=${DOMAIN_NAME}"
    chmod 600 /etc/nginx/ssl/nginx.key
  fi
}

install_nginx_config() {
  envsubst '${DOMAIN_NAME}' < /etc/nginx/templates/inception.conf.template > /etc/nginx/sites-enabled/default
}

prepare_certificate
install_nginx_config

exec nginx -g 'daemon off;'