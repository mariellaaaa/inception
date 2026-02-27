# srcs/requirements/nginx/Dockerfile
FROM debian:bookworm

# Install nginx and curl for healthcheck
RUN apt-get update && apt-get install -y \
    nginx \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Copy nginx configuration
COPY conf/nginx.conf /etc/nginx/nginx.conf

# Copy SSL certificates
COPY certs/server.crt /etc/ssl/certs/server.crt
COPY certs/server.key /etc/ssl/private/server.key

# Set proper permissions for SSL key
RUN chmod 600 /etc/ssl/private/server.key \
    && chmod 644 /etc/ssl/certs/server.crt

# Create nginx user and set permissions
RUN chown -R www-data:www-data /var/www \
    && chown -R www-data:www-data /var/log/nginx

# Create directory for nginx PID file
RUN mkdir -p /run/nginx

# Expose port 443
EXPOSE 443

# Start nginx in foreground mode
CMD ["nginx", "-g", "daemon off;"]