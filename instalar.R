# Instala o IMFNow e as dependências.
# - CRAN: binários do Posit Package Manager (configurado pelo setup-r)
# - mixOmics (modelo PLS): Bioconductor
# - rangerts: GitHub do autor, indicado no campo Remotes do IMFNow
options(Ncpus = max(1L, parallel::detectCores()))

if (!requireNamespace("BiocManager", quietly = TRUE)) install.packages("BiocManager")
install.packages(c("remotes", "future", "ggplot2", "Rcpp"))

# rangerts compila em C++11 (CXX_STD = CXX11), mas o RcppEigen atual exige
# C++14. A versão 0.3.4.0.0 ainda aceita C++11.
if (!requireNamespace("RcppEigen", quietly = TRUE) ||
    packageVersion("RcppEigen") != "0.3.4.0.0") {
  remotes::install_version("RcppEigen", version = "0.3.4.0.0",
                           repos = "https://cran.r-project.org", upgrade = "never")
}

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
