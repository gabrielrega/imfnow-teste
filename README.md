# imfnow-teste

Teste do [IMFNow](https://github.com/HanomicsIMF/IMFNow) (FMI, WP/26/240) no exemplo do Brasil que acompanha o pacote, rodado no GitHub Actions.

- `rodar_bra.R`: roda `macroNowcast()` com a configuração padrão (9 modelos, `grid_levels = 25`) e `outputNowcast()`, com paralelismo via `future::plan(multisession)`.
- `instalar.R`: instala o IMFNow (GitHub), o mixOmics (Bioconductor, exigido pelo modelo PLS) e o restante do CRAN, em R 4.3.3.
- `.github/workflows/imfnow-bra.yml`: instala o R 4.3.3 e os pacotes já compilados (Posit Package Manager), guarda a biblioteca em cache e publica a pasta `saida/` como artefato.

O alvo do exemplo é o PIB real dessazonalizado em variação interanual (% a/a), com indicadores da OCDE e de mercado republicados no FRED. Não é comparável diretamente a um nowcast em % t/t dessazonalizado.

Para rodar de novo: aba **Actions** › *IMFNow – exemplo do Brasil* › **Run workflow**.
