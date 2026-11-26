#!/bin/bash
set -ex
source .env

# esto es para que al hacer apt no haga preguntas
export DEBIAN_FRONTEND=noninteractive
export NEEDRESTART_MODE=a

# Actualizar
apt update

# instalar Apache
apt install -y apache2

# instalar PHP y sus extensiones
apt install -y php libapache2-mod-php php-mysql php-xml php-mbstring php-curl php-zip php-gd php-intl

#instalar MySQL
apt install -y mysql-server

# Configuración del puerto 80
cp ../conf/000-default.conf /etc/apache2/sites-available/000-default.conf

# Activar mod_rewrite
a2enmod rewrite

# Borrar la página por defecto de Apache
rm -f /var/www/html/index.html

# Reiniciar Apache
systemctl restart apache2
