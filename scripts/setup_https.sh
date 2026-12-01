#!/bin/bash
set -ex
source .env

# 1. Crear el certificado solo si no hay uno para nuestra IP
if ! openssl x509 -in /etc/ssl/certs/wordpress.crt -noout -ext subjectAltName | grep -qw "$SERVER_NAME"; then
  openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout /etc/ssl/private/wordpress.key \
    -out /etc/ssl/certs/wordpress.crt \
    -subj "/C=ES/O=$CERT_ORGANIZATION/CN=$SERVER_NAME" \
    -addext "subjectAltName=IP:$SERVER_NAME"
  chmod 600 /etc/ssl/private/wordpress.key
fi

# 2. Configuración del puerto 443 con nuestra IP
cp ../conf/default-ssl.conf /etc/apache2/sites-available/default-ssl.conf
sed -i "s/PUT_YOUR_SERVER_NAME_HERE/$SERVER_NAME/" /etc/apache2/sites-available/default-ssl.conf

# 3. Activar la redirección de HTTP a HTTPS
sed -i "s|#Redirect permanent / https://PUT_YOUR_SERVER_NAME_HERE/|Redirect permanent / https://$SERVER_NAME/|" \
  /etc/apache2/sites-available/000-default.conf

# 4. Activar SSL, comprobar la sintaxis y recargar Apache
a2enmod ssl
a2ensite default-ssl
apache2ctl configtest
systemctl reload apache2
