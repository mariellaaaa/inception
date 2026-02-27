#!/bin/bash
set -e

# Ensure directories have correct permissions
chown -R mysql:mysql /var/lib/mysql /var/log/mysql /run/mysqld

# Initialize DB if needed
if [ ! -d "/var/lib/mysql/mysql" ]; then
    echo "Initializing MariaDB data directory..."
    mysql_install_db --user=mysql --datadir=/var/lib/mysql > /dev/null
fi

echo "Starting MariaDB in background..."
mysqld --user=mysql --datadir=/var/lib/mysql --socket=/run/mysqld/mysqld.sock &
pid="$!"

echo "Waiting for MariaDB to be ready..."
for i in {1..30}; do
    if mysqladmin --socket=/run/mysqld/mysqld.sock ping --silent; then
        echo "MariaDB is up!"
        break
    fi
    sleep 1
done

# Setup DB only if it hasn't already been created
if ! mysql --socket=/run/mysqld/mysqld.sock -u root -e "USE ${MYSQL_DATABASE}" >/dev/null 2>&1; then
    echo "Setting up MariaDB..."
    mysql --socket=/run/mysqld/mysqld.sock -u root <<-EOSQL
        ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';
        DELETE FROM mysql.user WHERE User='';
        DELETE FROM mysql.user WHERE User='root' AND Host NOT IN ('localhost', '127.0.0.1', '::1');
        DROP DATABASE IF EXISTS test;
        CREATE DATABASE IF NOT EXISTS ${MYSQL_DATABASE};
        CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
        GRANT ALL PRIVILEGES ON ${MYSQL_DATABASE}.* TO '${MYSQL_USER}'@'%';
        FLUSH PRIVILEGES;
EOSQL
    echo "MariaDB setup completed!"
fi

echo "Shutting down background MariaDB..."
mysqladmin --socket=/run/mysqld/mysqld.sock -u root -p"${MYSQL_ROOT_PASSWORD}" shutdown

echo "Starting MariaDB in foreground..."
exec mysqld --user=mysql --datadir=/var/lib/mysql --socket=/run/mysqld/mysqld.sock

