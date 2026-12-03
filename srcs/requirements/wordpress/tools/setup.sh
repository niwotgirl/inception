#!/bin/sh

set -e

cd /var/www/html

MYSQL_PASSWORD=$(cat /run/secrets/db_password)
. /run/secrets/credentials

wait_for_database() {
  until mysqladmin ping -h "$MYSQL_HOST" -u"$MYSQL_USER" -p"$MYSQL_PASSWORD" --silent; do
    sleep 2
  done
}

fetch_wordpress() {
  if [ ! -f wp-load.php ]; then
    wp core download --allow-root
  fi
}

write_wp_config() {
  if [ ! -f wp-config.php ]; then
    wp config create \
      --dbname="$MYSQL_DATABASE" \
      --dbuser="$MYSQL_USER" \
      --dbpass="$MYSQL_PASSWORD" \
      --dbhost="$MYSQL_HOST" \
      --allow-root
  fi
}

finish_installation() {
  if ! wp core is-installed --allow-root; then
    wp core install \
      --url="$DOMAIN_NAME" \
      --title="inception" \
      --admin_user="$WP_ADMIN" \
      --admin_password="$WP_ADMIN_PASSWORD" \
      --admin_email="$WP_ADMIN_EMAIL" \
      --allow-root
  fi

  if ! wp user get "$WP_USER" --allow-root >/dev/null 2>&1; then
    wp user create "$WP_USER" "$WP_USER_EMAIL" \
      --role=subscriber \
      --user_pass="$WP_USER_PASSWORD" \
      --allow-root
  fi
}

wait_for_database
fetch_wordpress
write_wp_config
finish_installation

exec php-fpm8.2 -F
