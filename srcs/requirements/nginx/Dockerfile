FROM alpine:3.23.8

RUN apk update && \
    apk add --no-cache \
        bash \
        openssl \
        nginx

COPY /conf/nginx.conf /etc/nginx/http.d/default.conf

RUN mkdir -p /etc/nginx/ssl
RUN openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout /etc/nginx/ssl/key.pem \
    -out /etc/nginx/ssl/cert.pem \
    -subj "/CN=localhost"

COPY /tools/docker-entrypoint.sh /usr/local/bin
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

# EXPOSE will only make the service accessible from within other Docker
# containers. To expose the service publicly use the -p flag when 
# manually running or alternatively, explicitly set the port in the compose
# file. Note that exposing the port publicly will implicitly do EXPOSE.
EXPOSE 443

ENTRYPOINT ["docker-entrypoint.sh"]