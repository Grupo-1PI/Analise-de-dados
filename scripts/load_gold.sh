#!/usr/bin/env bash
set -Eeuo pipefail

PROJECT_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_ROOT"

GOLD_FILE="$PROJECT_ROOT/dados/gold/censo-pns_gold.csv"
if [[ ! -f "$GOLD_FILE" ]]; then
    printf 'Arquivo Gold não encontrado: %s\n' "$GOLD_FILE" >&2
    exit 1
fi

docker compose exec -T postgres sh -c \
    'psql --set ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB"' <<'SQL'
BEGIN;
TRUNCATE TABLE public.censo_pns_gold;
\copy public.censo_pns_gold (faixa_etaria, populacao_sao_caetano, prevalencia_dor_cronica_sp_pct, estimativa_pessoas_com_dor) FROM '/data/censo-pns_gold.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8')
COMMIT;
SQL

printf 'Gold carregado no PostgreSQL.\n'
