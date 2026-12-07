FROM alpine:3.24.4

RUN apk update && \
    apk add --no-cache \
        bash \
        openssl \
        nginx

COPY /conf/nginx.conf /etc/nginx/http.d/default.conf

COPY /tools/docker-entrypoint.sh /usr/local/bin
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

ENTRYPOINT ["docker-entrypoint.sh"]
