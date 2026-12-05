# Análise de dados — São Caetano do Sul

## Objetivo

O projeto estima a quantidade de pessoas com dor crônica em São Caetano do Sul por faixa etária. Para isso, aplica à população municipal a prevalência de dor crônica observada para São Paulo na Pesquisa Nacional de Saúde (PNS). Portanto, a estimativa é uma projeção de referência, não uma medição direta da prevalência no município.

## ETL: Bronze, Silver e Gold

- **Bronze:** coleta os dados brutos de população do Censo 2022 para São Caetano do Sul e os microdados da PNS 2019. Os arquivos são salvos em `dados/bronze/`.
- **Silver:** seleciona e padroniza os campos necessários, normaliza as idades, identifica respostas de dor crônica e preserva os pesos amostrais da PNS. Os arquivos tratados ficam em `dados/silver/`.
- **Gold:** calcula, por faixa etária, a prevalência ponderada de dor crônica de São Paulo e a combina com a população de São Caetano do Sul. Exclui as faixas `0-9` e `10-14` e gera `dados/gold/censo-pns_gold.csv`, com os campos `faixa_etaria`, `populacao_sao_caetano`, `prevalencia_dor_cronica_sp_pct` e `estimativa_pessoas_com_dor`.

## Execução

Execute os comandos na ordem, a partir da raiz do projeto. O Docker Desktop deve estar em execução. Gere a Gold antes de iniciar os containers para que o PostgreSQL encontre o CSV na primeira inicialização.

```powershell
Copy-Item .env.example .env

.\.venv\Scripts\python.exe scripts\bronze.py
.\.venv\Scripts\python.exe scripts\silver.py
.\.venv\Scripts\python.exe scripts\gold.py

docker compose up -d
docker compose ps
```

O comando `Copy-Item` cria o `.env`; configure as senhas nesse arquivo antes de executar `docker compose up -d`.

## Arquivo `.env`

O `.env` guarda as configurações e credenciais usadas pelo Docker Compose, incluindo usuário e senha de administrador do Grafana, além das credenciais do PostgreSQL e das portas. Substitua os valores de exemplo por senhas seguras e não compartilhe nem versione esse arquivo.

## Recarregar os dados Gold

O SQL de inicialização importa o CSV quando o PostgreSQL é criado com um volume de dados vazio. Se a Gold for gerada novamente e o banco já estiver inicializado, use o carregador adequado ao sistema operacional para atualizar a tabela:

```powershell
.\scripts\load_gold.ps1
```

```bash
bash scripts/load_gold.sh
```

Os dois scripts verificam se o CSV existe e, usando o Docker Compose, substituem os dados da tabela Gold pelos dados do arquivo. Execute-os com os containers em execução; não é necessário recarregar os dados a cada reinício.
