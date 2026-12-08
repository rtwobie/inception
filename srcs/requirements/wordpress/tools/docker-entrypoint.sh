#!/bin/bash

set -euo pipefail

WP_PATH=/var/www/html
MARIADB_PASSWORD=$(< /run/secrets/db-password)
WORDPRESS_ADMIN_PASSWORD=$(< /run/secrets/wp-admin-password)
WORDPRESS_USER_PASSWORD=$(< /run/secrets/wp-user-password)

# Make php accept connections publicly (other Docker containers).
sed -i "s|^listen = .*|listen = ${WORDPRESS_PORT}|" /etc/php85/php-fpm.d/www.conf

# Some how explicitly setting 443 could prevent accessing the site,
# due to redirecting problems
if [ "${NGINX_PORT}" == "443" ]; then
    TARGET_URL="https://${DOMAIN_NAME}"
else
    TARGET_URL="https://${DOMAIN_NAME}:${NGINX_PORT}"
fi

wait_for_mariadb() {
    timeout_sec=30
    start_time=$SECONDS

    until (echo > /dev/tcp/mariadb/${MARIADB_PORT}) >/dev/null 2>&1; do
    if [ $((SECONDS - start_time)) -ge "$timeout_sec" ]; then
        echo "Timed out after ${timeout_sec}s waiting for mariadb:${MARIADB_PORT}" >&2
        exit 1
    fi
    echo "Waiting for mariadb:${MARIADB_PORT}..."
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

if [ -z "$(ls -A "$WP_PATH")" ]; then
    echo "Downloading WordPress..."
    wget -q https://wordpress.org/latest.tar.gz -P /tmp
    tar -C /tmp -xzf /tmp/latest.tar.gz
    rm /tmp/latest.tar.gz
    mkdir -p "$WP_PATH"
    cp -a /tmp/wordpress/. "$WP_PATH/"
    rm -rf /tmp/wordpress
    echo Download done.
fi

wait_for_mariadb

if [ ! -f "$WP_PATH/wp-config.php" ]; then
    # NOTE: We configure wordpress via the CLI instead of the Dashboard in the browser
    echo "Creating WordPress config..."
    wp config create \
        --path="$WP_PATH" \
        --dbname="${MARIADB_DATABASE}" \
        --dbuser="${MARIADB_USER}" \
        --dbpass="${MARIADB_PASSWORD}" \
        --dbhost=mariadb:${MARIADB_PORT} \
        --allow-root
else
    echo "WordPress config already exists."

    echo "Checking if database host has changed..."
    current_host=$(wp config get DB_HOST --path="$WP_PATH" --allow-root 2>/dev/null || echo "")
    if [ "$current_host" != "mariadb:${MARIADB_PORT}" ]; then
        wp config update DB_HOST "mariadb:${MARIADB_PORT}" --path="$WP_PATH" --allow-root
    else
        echo "Nothing has changed. continuing..."
    fi

    echo "Checking if database name has changed..."
    current_db_name=$(wp config get DB_NAME --path="$WP_PATH" --allow-root 2>/dev/null || echo "")
    if [ "$current_db_name" != "${MARIADB_DATABASE}" ]; then
        wp config update DB_NAME "${MARIADB_DATABASE}" --path="$WP_PATH" --allow-root
    else
        echo "Nothing has changed. continuing..."
    fi

    echo "Checking if database user has changed..."
    current_db_user=$(wp config get DB_USER --path="$WP_PATH" --allow-root 2>/dev/null || echo "")
    if [ "$current_db_user" != "${MARIADB_USER}" ]; then
        wp config update DB_USER "${MARIADB_USER}" --path="$WP_PATH" --allow-root
    else
        echo "Nothing has changed. continuing..."
    fi

    echo "Checking if database password has changed..."
    current_db_password=$(wp config get DB_PASSWORD --path="$WP_PATH" --allow-root 2>/dev/null || echo "")
    if [ "$current_db_password" != "${MARIADB_PASSWORD}" ]; then
        wp config update DB_PASSWORD "${MARIADB_PASSWORD}" --path="$WP_PATH" --allow-root
    else
        echo "Nothing has changed. continuing..."
    fi
fi

if ! wp core is-installed --path="$WP_PATH" --allow-root; then
    echo "Installing Wordpress..."
    wp core install \
        --path="$WP_PATH" \
        --url="${TARGET_URL}" \
        --title="${WORDPRESS_TITLE}" \
        --admin_user="${WORDPRESS_ADMIN_USER}" \
        --admin_password="${WORDPRESS_ADMIN_PASSWORD}" \
        --admin_email="${WORDPRESS_ADMIN_EMAIL}" \
        --allow-root

    echo "Create editor user..."
    wp user create "${WORDPRESS_USER}" "${WORDPRESS_USER_EMAIL}" \
        --path="$WP_PATH" \
        --role=editor \
        --user_pass="${WORDPRESS_USER_PASSWORD}" \
        --allow-root
else
    echo "WordPress is already installed."

    echo "Checking if Site URL has changed..."
    current_url=$(wp option get siteurl --path="${WP_PATH}" --allow-root 2>/dev/null || echo "")
    if [ "$current_url" != "${TARGET_URL}" ]; then
        wp option update siteurl \
            "${TARGET_URL}" \
            --path="${WP_PATH}" --allow-root
        wp option update home \
            "${TARGET_URL}" \
            --path="${WP_PATH}" --allow-root
        echo "Updated URL successful."
    else
        echo "Nothing has changed. continuing..."
    fi

    echo "Checking if Blog Title has changed."
    current_url=$(wp option get blogname --path="${WP_PATH}" --allow-root 2>/dev/null || echo "")
    if [ "$current_url" != "${WORDPRESS_TITLE}" ]; then
        wp option update blogname \
            "${WORDPRESS_TITLE}" \
            --path="${WP_PATH}" --allow-root
        echo "Updated Blog Title successful."
    else
        echo "Nothing has changed. continuing..."
    fi

    echo "Checking if Admin Email has changed."
    current_admin_email=$(wp option get admin_email --path="${WP_PATH}" --allow-root 2>/dev/null || echo "")
    if [ "$current_admin_email" != "${WORDPRESS_ADMIN_EMAIL}" ]; then
        wp option update admin_email \
            "${WORDPRESS_ADMIN_EMAIL}" \
            --path="${WP_PATH}" --allow-root
        echo "Updated Adming Email successful."
    else
        echo "Nothing has changed. continuing..."
    fi
fi

# Start PHP-FPM
echo "Starting wordpress..."
exec php-fpm85 -F

# To test php to mariadb connectivity
# docker exec -it wordpress php -r "\$c = new mysqli('mariadb', '${MARIADB_USER}', '${MARIADB_PASSWORD}', '${MARIADB_DATABASE}'); echo \$c->connect_error ? 'FAILED: ' . \$c->connect_error . PHP_EOL : 'SUCCESS' . PHP_EOL;"
