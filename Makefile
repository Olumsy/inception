NAME		:= inception
COMPOSE		:= docker compose -f srcs/docker-compose.yml -p $(NAME)
ENV_FILE	:= srcs/.env
SECRETS		:= secrets/db_password.txt \
				secrets/db_root_password.txt \
				secrets/wp_admin_password.txt \
				secrets/wp_user_password.txt

include $(ENV_FILE)
DATA_DIR	:= /home/$(LOGIN)/data

all: $(NAME)

$(NAME): $(SECRETS)
	@mkdir -p $(DATA_DIR)/mariadb $(DATA_DIR)/wordpress
	$(COMPOSE) up -d --build

secrets/%.txt:
	@mkdir -p secrets
	@head -c 32 /dev/urandom | base64 | tr -d '/+=\n' | head -c 24 > $@
	@chmod 600 $@
	@echo "Generated $@"

up: $(NAME)

down:
	$(COMPOSE) down

stop:
	$(COMPOSE) stop

start:
	$(COMPOSE) start

ps:
	$(COMPOSE) ps

logs:
	$(COMPOSE) logs -f

clean: down

fclean:
	$(COMPOSE) down -v --rmi all --remove-orphans
	sudo rm -rf $(DATA_DIR)

re: fclean all

.PHONY: all up down stop start ps logs clean fclean re
