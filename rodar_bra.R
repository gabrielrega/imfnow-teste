# Roda o exemplo do Brasil do IMFNow (FMI, WP/26/240) com a configuração
# padrão do pacote, em paralelo via future, e salva os resultados em ./saida.
#
# Alvo do exemplo: PIB real dessazonalizado, variação interanual (% a/a).
# Indicadores: séries da OCDE e de mercado republicadas no FRED, em médias
# trimestrais (retrato de outubro de 2026, amostra 2013T1–2026T3).

suppressPackageStartupMessages({
  library(IMFNow)
  library(future)
})

# Paralelismo: o IMFNow usa o plano do future na calibração (tune, com
# parallel_over = "everything") e nas janelas de calibração conformal.
# Ele nunca cria o plano sozinho: sem a linha abaixo, tudo roda serial.
n_workers <- max(1L, future::availableCores())
plan(multisession, workers = n_workers)
options(future.globals.maxSize = 4 * 1024^3)
cat("Núcleos em uso:", n_workers, "\n")

dir.create("saida", showWarnings = FALSE)

data("data_example", package = "IMFNow")
bra <- data_example[["BRA"]]
cat("Amostra:", format(min(bra$date)), "a", format(max(bra$date)),
    "| trimestre a estimar:", format(bra$date[is.na(bra$gdp)]), "\n")

inicio <- Sys.time()
fit <- IMFNow::macroNowcast(
  formula       = gdp ~ .,
  data          = bra,
  models_list   = .default_models,
  metric_select = "rmse",
  conf_level    = 0.95,
  grid_levels   = 25,
  seed          = 1234,
  verbose       = TRUE
)
tempo <- round(as.numeric(difftime(Sys.time(), inicio, units = "mins")), 1)
cat("Tempo do macroNowcast:", tempo, "min\n")

# Hiperparâmetros calibrados (objeto pequeno), para reaproveitar com
# tuning = FALSE nas próximas rodadas
saveRDS(fit$tuning_spec, "saida/tuning_spec_bra.rds")

diag <- IMFNow::outputNowcast(
  nowcast_fit  = fit,
  country_iso3 = "BRA",
  start_date   = as.Date("2018-01-01")
)

cat("\nMelhor modelo:", fit$best_model_name, "\n")
print(fit$nowcast)
print(diag$MCS_survivors)

write.csv(as.data.frame(fit$nowcast), "saida/nowcast_bra.csv", row.names = FALSE)
write.csv(as.data.frame(fit$nowcast_all_models), "saida/nowcast_todos_modelos_bra.csv", row.names = FALSE)
write.csv(as.data.frame(fit$nowcast_oos), "saida/previsoes_fora_amostra_bra.csv", row.names = FALSE)
write.csv(as.data.frame(diag$nowcast_results), "saida/observado_vs_previsto_bra.csv", row.names = FALSE)
capture.output(print(diag$MCS_survivors), file = "saida/mcs_sobreviventes_bra.txt")
writeLines(c(paste("melhor_modelo:", fit$best_model_name),
             paste("tempo_min:", tempo),
             paste("nucleos:", n_workers)),
           "saida/resumo_execucao.txt")

ggplot2::ggsave("saida/previsao_bra.png", diag$prediction_plot, width = 9, height = 5, dpi = 150)
ggplot2::ggsave("saida/perda_modelos_bra.png", diag$loss_plot, width = 9, height = 5, dpi = 150)
ggplot2::ggsave("saida/shapley_bra.png", diag$shapley_plot, width = 9, height = 6, dpi = 150)

plan(sequential)
cat("FIM\n")
