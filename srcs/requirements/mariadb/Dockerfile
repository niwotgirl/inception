FROM debian:bookworm

RUN apt update && \
    apt install -y mariadb-server mariadb-client && \
    rm -rf /var/lib/apt/lists/*

COPY conf/mariadb.cnf /etc/mysql/mariadb.conf.d/50-server.cnf
COPY tools/setup.sh /setup.sh
RUN chmod +x /setup.sh

RUN mkdir -p /run/mysqld

CMD ["/setup.sh"]