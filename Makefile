DB_NAME ?= r.agishev
DC = docker compose
PSQL = $(DC) exec -T db psql -X -U coursework -v ON_ERROR_STOP=1

.PHONY: db check dump restore evidence report stop
# Имя передаётся psql как quoted identifier, не интерполируется в SQL.
db:
	$(DC) up -d --wait
	printf 'CREATE DATABASE :"name" ENCODING '\''UTF8'\'' TEMPLATE template0;\n' | $(PSQL) -v name='$(DB_NAME)' -d postgres
	$(PSQL) -d '$(DB_NAME)' < db/schema.sql
	$(PSQL) -d '$(DB_NAME)' < db/seed.sql

check:
	$(PSQL) -d '$(DB_NAME)' < db/check.sql
	@for f in queries/*.sql; do echo "$$f"; $(PSQL) -d '$(DB_NAME)' < "$$f" || exit 1; done

dump:
	$(DC) exec -T db pg_dump -U coursework --no-owner --no-privileges --clean --if-exists --create -d '$(DB_NAME)' > '$(DB_NAME).sql'

# ВНИМАНИЕ: дамп удаляет одноимённую базу; использовать только учебный кластер.
restore:
	$(PSQL) -d postgres < '$(DB_NAME).sql'

evidence:
	python3 scripts/evidence.py --docker --database '$(DB_NAME)'

report:
	python3 scripts/report.py

stop:
	$(DC) down
