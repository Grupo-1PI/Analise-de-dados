
CREATE TABLE IF NOT EXISTS public.censo_pns_gold (
    faixa_etaria TEXT PRIMARY KEY,
    populacao_sao_caetano BIGINT NOT NULL CHECK (populacao_sao_caetano >= 0),
    prevalencia_dor_cronica_sp_pct NUMERIC(5, 2) NOT NULL
        CHECK (prevalencia_dor_cronica_sp_pct BETWEEN 0 AND 100),
    estimativa_pessoas_com_dor BIGINT NOT NULL
        CHECK (estimativa_pessoas_com_dor >= 0)
);

COPY public.censo_pns_gold (
    faixa_etaria,
    populacao_sao_caetano,
    prevalencia_dor_cronica_sp_pct,
    estimativa_pessoas_com_dor
)
FROM '/data/censo-pns_gold.csv'
WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8');
