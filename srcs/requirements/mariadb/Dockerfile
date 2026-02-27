# srcs/requirements/mariadb/Dockerfile
FROM debian:bookworm

# Install MariaDB server
RUN apt-get update && apt-get install -y \
    mariadb-server \
    mariadb-client \
    && rm -rf /var/lib/apt/lists/*

# Copy MariaDB configuration
COPY conf/50-server.cnf /etc/mysql/mariadb.conf.d/50-server.cnf

# Copy initialization script
COPY tools/init_db.sh /usr/local/bin/init_db.sh
RUN chmod +x /usr/local/bin/init_db.sh

# Create directory for MariaDB logs and set permissions
RUN mkdir -p /var/log/mysql \
    && chown -R mysql:mysql /var/log/mysql

# Create directory for MariaDB socket and set permissions
RUN mkdir -p /run/mysqld \
    && chown mysql:mysql /run/mysqld

# Set correct ownership for MySQL data directory
RUN chown -R mysql:mysql /var/lib/mysql

# Expose port 3306
EXPOSE 3306

# Run initialization and start MariaDB
CMD ["/usr/local/bin/init_db.sh"]
