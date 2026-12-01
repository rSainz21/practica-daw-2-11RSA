#!/bin/bash
set -ex
source .env

# 1. Bajar WordPress y copiarlo a la web
wget https://wordpress.org/latest.tar.gz -P /tmp
tar -xzf /tmp/latest.tar.gz -C /tmp
cp -a /tmp/wordpress/. /var/www/html/

# 2. Crear la base de datos y el usuario
mysql -u root <<< "CREATE DATABASE IF NOT EXISTS $WORDPRESS_DB_NAME"
mysql -u root <<< "CREATE USER IF NOT EXISTS '$WORDPRESS_DB_USER'@'$IP_CLIENTE_MYSQL' IDENTIFIED BY '$WORDPRESS_DB_PASSWORD'"
mysql -u root <<< "GRANT ALL PRIVILEGES ON $WORDPRESS_DB_NAME.* TO '$WORDPRESS_DB_USER'@'$IP_CLIENTE_MYSQL'"

# 3. Crear wp-config.php con tus datos
cp /var/www/html/wp-config-sample.php /var/www/html/wp-config.php
sed -i "s/database_name_here/$WORDPRESS_DB_NAME/" /var/www/html/wp-config.php
sed -i "s/username_here/$WORDPRESS_DB_USER/" /var/www/html/wp-config.php
sed -i "s/password_here/$WORDPRESS_DB_PASSWORD/" /var/www/html/wp-config.php
sed -i "s/localhost/$WORDPRESS_DB_HOST/" /var/www/html/wp-config.php

# 4. Cambiar las claves de seguridad
sed -i "/AUTH_KEY/d" /var/www/html/wp-config.php
sed -i "/LOGGED_IN_KEY/d" /var/www/html/wp-config.php
sed -i "/NONCE_KEY/d" /var/www/html/wp-config.php
sed -i "/AUTH_SALT/d" /var/www/html/wp-config.php
sed -i "/LOGGED_IN_SALT/d" /var/www/html/wp-config.php
sed -i "/NONCE_SALT/d" /var/www/html/wp-config.php
SECURITY_KEYS=$(curl -s https://api.wordpress.org/secret-key/1.1/salt/)
SECURITY_KEYS=$(echo "$SECURITY_KEYS" | tr '\n' ' ' | tr / _)
sed -i "/@-/a $SECURITY_KEYS" /var/www/html/wp-config.php

# 5. Seguridad: .htaccess, dueño y permisos
cp ../htaccess/.htaccess /var/www/html/.htaccess
cp ../htaccess/wp-admin.htaccess /var/www/html/wp-admin/.htaccess
sed -i "s/IP_ADMIN_HERE/$IP_ADMIN/" /var/www/html/.htaccess
sed -i "s/IP_ADMIN_HERE/$IP_ADMIN/" /var/www/html/wp-admin/.htaccess
chown -R www-data:www-data /var/www/html
find /var/www/html -type d -exec chmod 755 {} \;
find /var/www/html -type f -exec chmod 644 {} \;
chmod 640 /var/www/html/wp-config.php

# 6. Reiniciar Apache
systemctl restart apache2
