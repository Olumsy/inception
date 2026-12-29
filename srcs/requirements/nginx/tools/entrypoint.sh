#!/bin/sh
set -e

if [ ! -f /etc/nginx/ssl/inception.crt ]; then
	openssl req -x509 -nodes -newkey rsa:2048 -days 365 \
		-keyout /etc/nginx/ssl/inception.key \
		-out /etc/nginx/ssl/inception.crt \
		-subj "/C=BE/L=Brussels/O=42/CN=${DOMAIN_NAME}"
fi

envsubst '${DOMAIN_NAME}' < /etc/nginx/templates/inception.conf.template \
	> /etc/nginx/conf.d/inception.conf

exec "$@"
