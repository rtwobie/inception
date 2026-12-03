#!/bin/bash

set -e

if [ ! -f "/etc/nginx/ssl/key.pem" ] || [ ! -f "/etc/nginx/ssl/cert.pem" ]; then
echo "Creating TLS certificate/key..."
mkdir -p /etc/nginx/ssl
openssl req -x509 -noenc -days 365 -newkey rsa:2048 \
    -keyout /etc/nginx/ssl/key.pem \
    -out /etc/nginx/ssl/cert.pem \
    -subj "/CN=${DOMAIN_NAME}" \
    -addext "subjectAltName=DNS:${DOMAIN_NAME},DNS:localhost"
echo "Done."
fi

echo "Starting nginx..."
exec nginx -g "daemon off;"
