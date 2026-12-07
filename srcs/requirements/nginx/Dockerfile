FROM alpine:3.24.4

RUN apk update && \
    apk add --no-cache \
        bash \
        openssl \
        nginx

COPY /conf/nginx.conf /etc/nginx/http.d/default.conf

COPY /tools/docker-entrypoint.sh /usr/local/bin
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

# EXPOSE will only make the service accessible from within other Docker
# containers. To expose the service publicly use the -p flag when 
# manually running or alternatively, explicitly set the port in the compose
# file. Note that exposing the port publicly will implicitly do EXPOSE.
EXPOSE 443

ENTRYPOINT ["docker-entrypoint.sh"]
