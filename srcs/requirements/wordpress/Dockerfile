FROM debian:bookworm

RUN apt update && \
    apt install -y \
    php-fpm \
    php-mysqli \
    php-zip \
    mariadb-client \
    curl && \
    rm -rf /var/lib/apt/lists/*

RUN curl -fsSL https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
        -o /usr/local/bin/wp && \
        chmod +x /usr/local/bin/wp

COPY conf/www.conf /etc/php/8.2/fpm/pool.d/www.conf
COPY tools/setup.sh /setup.sh
RUN chmod +x /setup.sh

CMD [ "./setup.sh" ]