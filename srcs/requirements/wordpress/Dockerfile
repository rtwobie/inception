FROM alpine:3.23.8


RUN apk update && \
    apk add --no-cache \
        bash \
        curl \
        php85 \
        php85-fpm \
        php85-iconv \
        php85-mysqli \
        php85-pdo_mysql \
        php85-phar \
        php85-tokenizer \
        wget

# We use wp-cli in `docker-entrypoint.sh` and it will look for a `php`
# executable. In Alpine, the executable are named with the php version in mind,
# so we create a symlink here.
RUN ln -sf /usr/bin/php85 /usr/bin/php

# Make php accept connections publicly (other Docker containers).
RUN sed -i 's|^listen = .*|listen = 9000|' /etc/php85/php-fpm.d/www.conf

COPY ["tools/docker-entrypoint.sh", "/usr/local/bin/"]
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

EXPOSE 9000

ENTRYPOINT ["docker-entrypoint.sh"]
