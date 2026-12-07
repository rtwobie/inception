#!/bin/bash

set -euo pipefail

DATADIR="/var/lib/mysql"
MARIADB_PASSWORD=$(< /run/secrets/db-password)
MARIADB_PID=

safe_shutdown() {
	mariadb-admin shutdown 2>/dev/null || kill "${MARIADB_PID}" 2>/dev/null || true
	wait "${MARIADB_PID}" 2>/dev/null || true
}
trap safe_shutdown EXIT

wait_for_mariadb() {
    echo "Waiting for MariaDB to accept connections..."
    for _ in $(seq 1 15); do
        if mariadb-admin ping --silent 2>/dev/null; then
            echo "MariaDB is up"
            return 0
        fi
	echo "Couldn't reach MariaDB. Trying again..."
        sleep 1
    done
    echo "MariaDB failed to start in time" >&2
    return 1
}

if [ -d "$DATADIR/mysql" ]; then
	echo "MariaDB is already initialized"
else
	echo "Initializing MariaDB..."
	mariadb-install-db \
	--user=mysql \
	--datadir="$DATADIR" \
	--auth-root-authentication-method=socket \
	--skip-test-db # This will skip creating the test database and the anonymous user
	echo "MariaDB initialization done"
fi

mariadbd --user=mysql --skip-networking &
MARIADB_PID=$!

wait_for_mariadb

echo "Setting up WordPress database..."
mariadb -u root <<EOF
CREATE DATABASE IF NOT EXISTS ${MARIADB_DATABASE};
CREATE USER IF NOT EXISTS '${MARIADB_USER}'@'%' IDENTIFIED BY '${MARIADB_PASSWORD}';
GRANT ALL PRIVILEGES ON ${MARIADB_DATABASE}.* TO '${MARIADB_USER}'@'%';
FLUSH PRIVILEGES;
EOF
echo "Database setup done"

safe_shutdown

echo "Starting MariaDB server..."
exec mariadbd --user=mysql --port=${MARIADB_PORT}
