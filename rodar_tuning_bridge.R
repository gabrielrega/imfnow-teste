# Etapa 1: calibra o IMFNow com os indicadores das bridge equations
# (IBC-Br, PIM, PMC; QoQ de médias trimestrais SA, ragged edge completado por
# AR mensal) e o PIB QoQ SA como alvo. Gera o nowcast do trimestre-alvo e
# guarda os hiperparâmetros para a avaliação fora da amostra.

suppressPackageStartupMessages({
  library(IMFNow)
  library(future)
})

n_workers <- max(1L, future::availableCores())
plan(multisession, workers = n_workers)
options(future.globals.maxSize = 4 * 1024^3)
cat("Núcleos em uso:", n_workers, "\n")

dir.create("saida_tuning", showWarnings = FALSE)

base <- read.csv("dados_bridge/base_atual.csv")
base$date <- as.Date(base$date)
alvo <- base$date[is.na(base$gdp)]
cat("Amostra:", format(min(base$date)), "a", format(max(base$date)),
    "| trimestre-alvo:", format(alvo), "\n")

inicio <- Sys.time()
fit <- IMFNow::macroNowcast(
  formula       = gdp ~ .,
  data          = base,
  lags_y        = 1,              # PIB defasado, como na bridge v2 e no AR(1)
  models_list   = .default_models,
  metric_select = "rmse",
  conf_level    = 0.9,            # banda de 90%, como na rotina
  grid_levels   = 25,
  seed          = 1234,
  difference    = "none",         # tudo em QoQ, sem diferenciar de novo
  verbose       = TRUE
)
tempo <- round(as.numeric(difftime(Sys.time(), inicio, units = "mins")), 1)
cat("Tempo do macroNowcast:", tempo, "min\n")

saveRDS(fit$tuning_spec, "saida_tuning/tuning_spec_bridge.rds")

diag <- IMFNow::outputNowcast(nowcast_fit = fit, country_iso3 = "BRA",
                              start_date = as.Date("2018-01-01"))

cat("\nMelhor modelo:", fit$best_model_name, "\n")
print(fit$nowcast[fit$nowcast$date == alvo, ])
print(diag$MCS_survivors)

write.csv(as.data.frame(fit$nowcast), "saida_tuning/nowcast.csv", row.names = FALSE)
write.csv(as.data.frame(fit$nowcast_all_models), "saida_tuning/nowcast_todos_modelos.csv", row.names = FALSE)
write.csv(as.data.frame(fit$nowcast_oos), "saida_tuning/previsoes_fora_amostra_imfnow.csv", row.names = FALSE)
capture.output(print(diag$MCS_survivors), file = "saida_tuning/mcs_sobreviventes.txt")
writeLines(c(paste("melhor_modelo:", fit$best_model_name),
             paste("tempo_min:", tempo), paste("nucleos:", n_workers)),
           "saida_tuning/resumo_execucao.txt")
ggplot2::ggsave("saida_tuning/previsao.png", diag$prediction_plot, width = 9, height = 5, dpi = 150)
ggplot2::ggsave("saida_tuning/perda_modelos.png", diag$loss_plot, width = 9, height = 5, dpi = 150)
ggplot2::ggsave("saida_tuning/shapley.png", diag$shapley_plot, width = 9, height = 6, dpi = 150)

plan(sequential)
cat("FIM\n")
