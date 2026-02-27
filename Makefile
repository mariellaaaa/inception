# Makefile
.PHONY: all build up down restart clean fclean re logs

COMPOSE_FILE = srcs/docker-compose.yml
DATA_PATH = /home/nkhort/data

all: build

build:
	@echo "Creating data directories..."
	@sudo mkdir -p $(DATA_PATH)/wordpress $(DATA_PATH)/mariadb
	@sudo chown -R nkhort:nkhort $(DATA_PATH)
	@echo "Setting ownership for WordPress and MariaDB..."
	@sudo chown -R 33:33 $(DATA_PATH)/wordpress
	@sudo chown -R 100:101 $(DATA_PATH)/mariadb
	@echo "Building and starting containers..."
	@docker compose -f $(COMPOSE_FILE) up -d --build

up:
	@echo "Fixing ownership of data directories..."
	@sudo chown -R 33:33 $(DATA_PATH)/wordpress
	@sudo chown -R 100:101 $(DATA_PATH)/mariadb
	@echo "Starting containers..."
	@docker compose -f $(COMPOSE_FILE) up -d

down:
	@echo "Stopping containers..."
	@docker compose -f $(COMPOSE_FILE) down

restart: down up

logs:
	@docker compose -f $(COMPOSE_FILE) logs -f

clean:
	@echo "Stopping and removing containers..."
	@docker compose -f $(COMPOSE_FILE) down -v
	@echo "Removing images..."
	@docker image prune -f
	@docker volume prune -f

fclean: clean
	@echo "Removing all containers, images, volumes and networks..."
	@docker system prune -af --volumes
	@sudo rm -rf $(DATA_PATH)

re: fclean all
