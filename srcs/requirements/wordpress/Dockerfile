# srcs/requirements/wordpress/Dockerfile
FROM debian:bookworm

# Install PHP-FPM and required extensions, wget for WordPress download
RUN apt-get update && apt-get install -y \
    php8.2-fpm \
    php8.2-mysql \
    php8.2-curl \
    php8.2-gd \
    php8.2-xml \
    php8.2-mbstring \
    php8.2-zip \
    php8.2-intl \
    wget \
    curl \
    mariadb-client \
    && rm -rf /var/lib/apt/lists/*

# Create wordpress directory
RUN mkdir -p /var/www/wordpress

# Download and install WP-CLI
RUN curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
    && chmod +x wp-cli.phar \
    && mv wp-cli.phar /usr/local/bin/wp

# Copy PHP-FPM configuration
COPY conf/www.conf /etc/php/8.2/fpm/pool.d/www.conf

# Copy initialization script
COPY tools/init_wp.sh /usr/local/bin/init_wp.sh
RUN chmod +x /usr/local/bin/init_wp.sh

# Create PHP-FPM run directory
RUN mkdir -p /run/php

# Set correct ownership
RUN chown -R www-data:www-data /var/www/wordpress

# Expose port 9000 for PHP-FPM
EXPOSE 9000

# Run initialization script and start PHP-FPM
CMD ["/usr/local/bin/init_wp.sh"]
