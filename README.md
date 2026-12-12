# imfnow-teste

Teste do [IMFNow](https://github.com/HanomicsIMF/IMFNow) (FMI, WP/26/240) no exemplo do Brasil que acompanha o pacote, rodado no GitHub Actions.

- `rodar_bra.R`: roda `macroNowcast()` com a configuração padrão (9 modelos, `grid_levels = 25`) e `outputNowcast()`, com paralelismo via `future::plan(multisession)`.
- `instalar.R`: instala o IMFNow (GitHub), o mixOmics (Bioconductor, exigido pelo modelo PLS) e o restante do CRAN, em R 4.3.3.
- `.github/workflows/imfnow-bra.yml`: instala o R 4.3.3 e os pacotes já compilados (Posit Package Manager), guarda a biblioteca em cache e publica a pasta `saida/` como artefato.

O alvo do exemplo é o PIB real dessazonalizado em variação interanual (% a/a), com indicadores da OCDE e de mercado republicados no FRED. Não é comparável diretamente a um nowcast em % t/t dessazonalizado.

Para rodar de novo: aba **Actions** › *IMFNow – exemplo do Brasil* › **Run workflow**.

## Rodada com os indicadores das bridge equations

- `dados_bridge/`: tabelas trimestrais montadas com a rotina de nowcast por bridge equations — PIB QoQ SA (SGS 22109) como alvo; IBC-Br (24364), PIM (28503) e PMC (28473), todos SA, em QoQ de médias trimestrais, com os meses faltantes completados por AR(p) mensal (p ≤ 4 por AIC, sem mar–dez/2020). `pseudo_oos_m{1,2,3}.csv` traz, para cada trimestre de teste (2009T2–2026T3), o histórico até t−1 e a linha t com m meses de informação.
- `rodar_tuning_bridge.R`: calibra o IMFNow na base completa (`lags_y = 1`, `difference = "none"`, banda de 90%) e gera o nowcast do trimestre-alvo.
- `rodar_oos_bridge.R`: reestima cada origem com os hiperparâmetros da calibração (`tuning = FALSE`), para m = 1, 2, 3.
- `.github/workflows/imfnow-bridge.yml`: as três etapas, com a avaliação dos três m em paralelo; os resultados vão para o ramo `resultados`.

Ressalva: os hiperparâmetros são calibrados uma vez na amostra completa e reaproveitados em todas as origens, o que favorece um pouco o IMFNow na avaliação fora da amostra.
