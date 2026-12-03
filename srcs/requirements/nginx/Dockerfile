FROM debian:bookworm

RUN apt update && \
    apt install -y nginx openssl gettext-base && \
    rm -rf /var/lib/apt/lists/*

COPY conf/inception.conf /etc/nginx/templates/inception.conf.template
COPY tools/start-nginx.sh /start-nginx.sh
RUN chmod +x /start-nginx.sh

EXPOSE 443

CMD ["/start-nginx.sh"]