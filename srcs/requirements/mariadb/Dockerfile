FROM alpine:3.23.8

RUN apk update && \
    apk add --no-cache \
        bash \
        mariadb \
        mariadb-client

RUN ["mkdir", "-p", "/var/run/mysql/", "/var/lib/mysql/", "/var/log/mysql/"]
RUN ["chown", "-R", "mysql:mysql", "/var/run/mysql/", "/var/lib/mysql/", "/var/log/mysql/"]

EXPOSE 3306

# NOTE: Keep the COPY instruction after the expensive RUN
# so building the image is faster
COPY ["conf/my.cnf", "/etc/mysql/"]
COPY ["tools/docker-entrypoint.sh", "/usr/local/bin/"]
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

ENTRYPOINT ["docker-entrypoint.sh"]
