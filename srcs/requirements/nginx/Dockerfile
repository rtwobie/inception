FROM alpine:3.24.4

RUN apk update && \
    apk add --no-cache \
        bash \
        gettext-envsubst \
        nginx \
        openssl

COPY /conf/nginx.conf.tmpl /tmp/nginx.conf.tmpl

COPY /tools/docker-entrypoint.sh /usr/local/bin
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

ENTRYPOINT ["docker-entrypoint.sh"]
