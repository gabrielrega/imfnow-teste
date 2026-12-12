# Etapa 2: avaliação fora da amostra por meses de informação (m = 1, 2, 3).
# Para cada trimestre de teste t, o IMFNow é reestimado com o histórico até
# t-1 e prevê t com os indicadores completados até o mês m, reaproveitando os
# hiperparâmetros da etapa 1 (tuning = FALSE). As origens rodam em paralelo.
#
# Uso: Rscript rodar_oos_bridge.R <m>

suppressPackageStartupMessages({
  library(IMFNow)
  library(future)
  library(future.apply)
})

m <- as.integer(commandArgs(trailingOnly = TRUE)[1])
stopifnot(m %in% 1:3)

spec <- readRDS("saida_tuning/tuning_spec_bridge.rds")
d <- read.csv(sprintf("dados_bridge/pseudo_oos_m%d.csv", m))
d$date <- as.Date(d$date)
d$origem <- as.Date(d$origem)
origens <- sort(unique(d$origem))

n_workers <- max(1L, future::availableCores())
plan(multisession, workers = n_workers)
options(future.globals.maxSize = 4 * 1024^3)
cat("m =", m, "| origens:", length(origens), "| núcleos:", n_workers, "\n")

prever_origem <- function(o) {
  suppressPackageStartupMessages(library(IMFNow))
  dd <- d[d$origem == o, c("date", "gdp", "ibc", "pim", "pmc")]
  t0 <- Sys.time()
  tryCatch({
    fit <- IMFNow::macroNowcast(
      formula = gdp ~ ., data = dd, lags_y = 1,
      models_list = .default_models, metric_select = "rmse",
      conf_level = 0.9, seed = 1234, difference = "none",
      tuning = FALSE, grid_results = spec,
      conf_method = "split", compute_shap = FALSE, verbose = FALSE
    )
    a <- fit$nowcast_all_models
    if (!is.null(a) && nrow(a) > 0) {
      a <- as.data.frame(a)
      a <- a[a$date == o & abs(a$conf_level - 0.9) < 1e-9, c(".model_desc", ".pred")]
    } else {
      nw <- as.data.frame(fit$nowcast)
      a <- data.frame(.model_desc = fit$best_model_name, .pred = nw$.pred[nw$date == o])
    }
    data.frame(origem = o, meses_info = m, modelo = a$.model_desc, pred = a$.pred,
               melhor_modelo = fit$best_model_name, erro_msg = NA_character_,
               segundos = round(as.numeric(difftime(Sys.time(), t0, units = "secs"))))
  }, error = function(e) {
    data.frame(origem = o, meses_info = m, modelo = NA_character_, pred = NA_real_,
               melhor_modelo = NA_character_, erro_msg = conditionMessage(e),
               segundos = round(as.numeric(difftime(Sys.time(), t0, units = "secs"))))
  })
}

inicio <- Sys.time()
res <- do.call(rbind, future_lapply(origens, prever_origem, future.seed = TRUE))
cat("Tempo total:", round(as.numeric(difftime(Sys.time(), inicio, units = "mins")), 1), "min\n")
cat("Origens com erro:", sum(!is.na(res$erro_msg)), "\n")
if (any(!is.na(res$erro_msg))) print(unique(res$erro_msg))

dir.create("saida_oos", showWarnings = FALSE)
write.csv(res, sprintf("saida_oos/oos_imfnow_m%d.csv", m), row.names = FALSE)
plan(sequential)
cat("FIM\n")
