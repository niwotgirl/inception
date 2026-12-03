#!/bin/sh

set -e

ROOT_PASSWORD=$(cat /run/secrets/db_root_password)
DB_PASSWORD=$(cat /run/secrets/db_password)
unset MYSQL_HOST

mkdir -p /run/mysqld
chown -R mysql:mysql /run/mysqld /var/lib/mysql

bootstrap_database() {
  mariadbd --user=mysql --datadir=/var/lib/mysql --skip-networking=0 --socket=/run/mysqld/mysqld.sock &
  mysql_pid=$!

  until mysqladmin --protocol=socket --socket=/run/mysqld/mysqld.sock ping -u root --silent; do
    sleep 2
  done

  mysql --protocol=socket --socket=/run/mysqld/mysqld.sock -uroot <<EOF
ALTER USER 'root'@'localhost' IDENTIFIED BY '${ROOT_PASSWORD}';
CREATE DATABASE IF NOT EXISTS ${MYSQL_DATABASE};
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON ${MYSQL_DATABASE}.* TO '${MYSQL_USER}'@'%';
FLUSH PRIVILEGES;
EOF

  mysqladmin --protocol=socket --socket=/run/mysqld/mysqld.sock -uroot -p"${ROOT_PASSWORD}" shutdown
  wait "${mysql_pid}"
  touch /var/lib/mysql/.init
}

if [ ! -f /var/lib/mysql/.init ]; then
  bootstrap_database
fi

exec mariadbd --user=mysql --datadir=/var/lib/mysql --bind-address=0.0.0.0 --socket=/run/mysqld/mysqld.sock
