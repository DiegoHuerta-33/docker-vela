# ─── docker-vela ─────────────────────────────────────────────────────────────
# Contenedor de desarrollo de Central VELA. Se corre desde esta carpeta.
# Lo de la app (instalar, api, web, esquema, test) va en ../central-vela.

COMPOSE = docker compose

.DEFAULT_GOAL := ayuda
.PHONY: ayuda build up down ps logs shell db reconstruir borrar-base

build:
	$(COMPOSE) build

up:
	$(COMPOSE) up -d
	$(COMPOSE) ps

down:
	$(COMPOSE) down

ps:
	$(COMPOSE) ps

logs:
	$(COMPOSE) logs -f --tail=100

shell:
	$(COMPOSE) exec vela bash

# Consola de MariaDB como root, en la base vela.
db:
	$(COMPOSE) exec mariadb mariadb -u root -pvela_root_dev vela

reconstruir:
	$(COMPOSE) build --no-cache
	$(COMPOSE) up -d

# BORRA la base de desarrollo (el volumen). Despues: make up, y en central-vela make esquema.
borrar-base:
	$(COMPOSE) down -v

ayuda:
	@echo ""
	@echo "  make build        construye la imagen (Ubuntu 24.04, Python 3.12, Node 22, mdbtools)"
	@echo "  make up           levanta vela + mariadb"
	@echo "  make down         los detiene (la base se conserva)"
	@echo "  make ps / logs    estado y registro"
	@echo "  make shell        bash dentro del contenedor, en /workspace"
	@echo "  make db           consola de MariaDB (root)"
	@echo "  make reconstruir  imagen desde cero"
	@echo "  make borrar-base  BORRA la base de desarrollo"
	@echo ""
