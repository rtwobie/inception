#!/bin/bash

set -euo pipefail

WP_PATH=/var/www/html

: "${WP_PATH:?WP_PATH must be set}"

wait_for_mariadb() {
    timeout_sec=30
    start_time=$SECONDS

    until (echo > /dev/tcp/mariadb/3306) >/dev/null 2>&1; do
    if [ $((SECONDS - start_time)) -ge "$timeout_sec" ]; then
        echo "Timed out after ${timeout_sec}s waiting for mariadb:3306" >&2
        exit 1
    fi
    echo "Waiting for mariadb:3306..."
    sleep 3
    done
}

echo "Installing WordPress CLI..."
if [ ! -f "/usr/local/bin/wp" ]; then
    # Install WordPress CLI so we can change the configs via commands
    curl -sSLO https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar
    chmod +x wp-cli.phar
    mv wp-cli.phar /usr/local/bin/wp
    echo "WordPress CLI installed."
else
    echo "WordPress CLI already installed. Skipping..."
fi

# To test if the the cli works
#wp --info

if [ ! -f "$WP_PATH/wp-config.php" ]; then 
    echo "Downloading WordPress..."
    wget -q https://wordpress.org/latest.tar.gz -P /tmp
    tar -C /tmp -xzf /tmp/latest.tar.gz
    rm /tmp/latest.tar.gz
    mkdir -p "$WP_PATH"
    cp -a /tmp/wordpress/. "$WP_PATH/"
    rm -rf /tmp/wordpress
    echo Download done.

    wait_for_mariadb

    # NOTE: We configure wordpress via the CLI instead of the Dashboard in the browser
    # Create wp-config.php
    wp config create \
        --path="$WP_PATH" \
        --dbname=wordpress \
        --dbuser=wpuser \
        --dbpass=wppassword \
        --dbhost=mariadb \
        --allow-root
fi

if ! wp core is-installed --path="$WP_PATH" --allow-root; then
    # Install WordPress
    wp core install \
        --path="$WP_PATH" \
        --url=localhost \
        --title="Inception" \
        --admin_user=myadmin \
        --admin_password=adminpass \
        --admin_email=admin@example.com \
        --allow-root

    # Create editor user
    wp user create editor editor@example.com \
        --path="$WP_PATH" \
        --role=editor \
        --user_pass=editorpass \
        --allow-root
fi

# Start PHP-FPM
echo "Starting wordpress..."
exec php-fpm85 -F

# To test php to mariadb connectivity
# docker exec -it wordpress php -r "\$c = new mysqli('mariadb', 'wpuser', 'wppassword', 'wordpress'); echo \$c->connect_error ? 'FAILED: ' . \$c->connect_error . PHP_EOL : 'SUCCESS' . PHP_EOL;"