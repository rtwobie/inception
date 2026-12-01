#!/bin/bash

set -euo pipefail

DATADIR="/var/lib/mysql"
mariadbd_pid=

signal_terminate_trap() {
    echo "Caught SIGTERM, shutting down MariaDB..."
    mariadb-admin shutdown || true
    [ -n "$mariadbd_pid" ] && wait "$mariadbd_pid" 2>/dev/null || true
    echo "MariaDB shut down successfully"
    exit 0
}
trap signal_terminate_trap SIGTERM

initialize_mariadb_database() {
    if [ -d "$DATADIR/mysql" ]; then
        echo "MariaDB is already initialized"
        return
    fi
    echo "Initializing MariaDB..."
    mariadb-install-db \
        --user=mysql \
        --datadir="$DATADIR" \
        --auth-root-authentication-method=socket \
        --skip-test-db # This will skip creating the test database and the anonymous user
    echo "MariaDB initialization done"
}

wait_for_mariadb() {
    echo "Waiting for MariaDB to accept connections..."
    for _ in $(seq 1 60); do
        if mariadb-admin ping --silent 2>/dev/null; then
            echo "MariaDB is up"
            return 0
        fi
        sleep 1
    done
    echo "MariaDB failed to start in time" >&2
    return 1
}

setup_database() {
    if ! mariadb -u root -e "USE ${MARIADB_DATABASE};" 2>/dev/null; then
            echo "Setting up WordPress database..."
            mariadb -u root <<EOF
CREATE DATABASE IF NOT EXISTS ${MARIADB_DATABASE};
CREATE USER IF NOT EXISTS '${MARIADB_USER}'@'%' IDENTIFIED BY '${MARIADB_PASSWORD}';
GRANT ALL PRIVILEGES ON ${MARIADB_DATABASE}.* TO '${MARIADB_USER}'@'%';
FLUSH PRIVILEGES;
EOF
            echo "Database setup done"
    fi
}

initialize_mariadb_database

echo "Starting MariaDB ..."
# TODO: flags should be set in my.cnf file
exec mariadbd-safe --bind-address=0.0.0.0 --skip-networking=0 &
mariadbd_pid=$!
wait_for_mariadb
setup_database

echo "MariaDB running; waiting for shutdown..."
wait "$mariadbd_pid"