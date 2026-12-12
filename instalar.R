# Instala o IMFNow e as dependências.
# - CRAN: binários do Posit Package Manager (configurado pelo setup-r)
# - mixOmics (modelo PLS): Bioconductor
# - rangerts: GitHub do autor, indicado no campo Remotes do IMFNow
options(Ncpus = max(1L, parallel::detectCores()))

if (!requireNamespace("BiocManager", quietly = TRUE)) install.packages("BiocManager")
install.packages(c("remotes", "future", "ggplot2"))

BiocManager::install("mixOmics", update = FALSE, ask = FALSE)

options(repos = BiocManager::repositories())
remotes::install_github(
  "HanomicsIMF/IMFNow",
  dependencies = c("Depends", "Imports", "LinkingTo"),
  upgrade = "never"
)

stopifnot(requireNamespace("IMFNow"), requireNamespace("mixOmics"),
          requireNamespace("rangerts"))
cat("IMFNow", as.character(packageVersion("IMFNow")), "instalado\n")
