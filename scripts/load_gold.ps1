$ErrorActionPreference = 'Stop'
Set-Location (Resolve-Path (Join-Path $PSScriptRoot '..'))

$goldPath = Join-Path (Get-Location) 'dados\gold\censo-pns_gold.csv'
if (-not (Test-Path -LiteralPath $goldPath -PathType Leaf)) {
    throw "Arquivo Gold não encontrado: $goldPath"
}

$loadSql = @'
BEGIN;
TRUNCATE TABLE public.censo_pns_gold;
\copy public.censo_pns_gold (faixa_etaria, populacao_sao_caetano, prevalencia_dor_cronica_sp_pct, estimativa_pessoas_com_dor) FROM '/data/censo-pns_gold.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8')
COMMIT;
'@

$loadSql | docker compose exec -T postgres sh -c 'psql --set ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB"'
if ($LASTEXITCODE -ne 0) {
    throw 'Falha ao carregar o CSV Gold no PostgreSQL.'
}

Write-Output 'Gold carregado no PostgreSQL.'
