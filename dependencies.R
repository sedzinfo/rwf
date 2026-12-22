##########################################################################################
# INSTALL THE PACKAGES RWF AND ITS TESTS NEED
##########################################################################################
# Run it from the root of the rwf repository: Rscript dependencies.R
# It reads Depends, Imports and Suggests from rwf/DESCRIPTION, adds devtools and testthat,
# and installs every package that is missing or that is installed but does not load,
# such as pdftools without qpdf. Packages that load are not updated.
# rJava, openNLP and openNLPdata need Java. On Ubuntu, bash_install_dependencies.sh
# installs Java and the system libraries first.
# On Windows, close other R sessions first: a package whose DLL is in use cannot be replaced.
##########################################################################################
# PACKAGES
##########################################################################################
options(repos = c(CRAN = "https://cloud.r-project.org"))
description <- read.dcf("rwf/DESCRIPTION", fields = c("Depends", "Imports", "Suggests"))
packages <- unlist(strsplit(description[!is.na(description)], ","))
packages <- trimws(sub("\\(.*", "", packages))
packages <- setdiff(packages[nzchar(packages)], c("R", rownames(installed.packages(priority = "base"))))
packages <- unique(c(packages, "devtools", "testthat"))
##########################################################################################
# INSTALL
##########################################################################################
check_loads <- function(package) {
  result <- suppressWarnings(suppressMessages(requireNamespace(package, quietly = TRUE)))
  return(result)
}
broken <- packages[!vapply(packages, check_loads, logical(1))]
if (length(broken) > 0) {
  cat("installing:", broken, "\n")
  install.packages(broken)
}
##########################################################################################
# CHECK
##########################################################################################
broken <- packages[!vapply(packages, check_loads, logical(1))]
if (length(broken) > 0) {
  stop("these packages still do not load: ", paste(broken, collapse = ", "))
}
cat("all", length(packages), "packages load\n")
