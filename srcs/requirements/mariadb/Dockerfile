FROM alpine:3.23.8

RUN apk update && \
    apk add --no-cache \
        bash \
        mariadb \
        mariadb-client

EXPOSE 3306

# NOTE: Keep the COPY instruction after the expensive RUN
# so building the image is faster
#COPY ["my.cnf", "/etc/mysql/"]
COPY ["tools/docker-entrypoint.sh", "/usr/local/bin/"]
RUN chmod +x /usr/local/bin/docker-entrypoint.sh


ENTRYPOINT ["docker-entrypoint.sh"]
