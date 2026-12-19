##########################################################################################
# LOADINGS PLOT STACKED WITH CORRELATION
##########################################################################################
#' @title Plot loadings
#' @description Plots the loadings of a psych EFA model as bar charts, next to a heatmap of the correlation matrix.
#' @param model psych EFA model
#' @param matrix_type "pattern" "structure"
#' @param title plot title
#' @param base_size base font size
#' @param color color ranges for heatmap
#' @param sort TRUE or FALSE sort loadings
#' @return list with \code{correlation_loadings}, the correlation heatmap beside the stacked loadings, and \code{plot_barplot}, the loadings of each factor; the plots are printed and the list is returned invisibly
#' @import ggplot2
#' @import grid
#' @importFrom reshape2 melt
#' @importFrom ggpubr ggarrange
#' @importFrom grDevices colorRampPalette
#' @keywords EFA
#' @export
#' @examples
#' model <- psych::fa(mtcars, nfactors = 2, rotate = "oblimin", fm = "pa", oblique.scores = TRUE)
#' plot_loadings(model = model, matrix_type = "structure")
#' plot_loadings(model = model, matrix_type = "pattern")
#' cm <- matrix(
#'   c(
#'     1, .8, .8, .1, .1, .1,
#'     .8, 1, .8, .1, .1, .1,
#'     .8, .8, 1, .1, .1, .1,
#'     .1, .1, .1, 1, .8, .8,
#'     .1, .1, .1, .8, 1, .8,
#'     .1, .1, .1, .8, .8, 1
#'   ),
#'   ncol = 6, nrow = 6
#' )
#' df1 <- generate_correlation_matrix(cm, nrows = 10000)
#' model1 <- psych::fa(df1, nfactors = 2, rotate = "oblimin", fm = "pa", oblique.scores = TRUE)
#' plot_loadings(model = model1, matrix_type = "pattern", base_size = 30)
#' cm <- matrix(
#'   c(
#'     1, .1, .1, .1, .1, .1,
#'     .1, 1, .1, .1, .1, .1,
#'     .1, .1, 1, .1, .1, .1,
#'     .1, .1, .1, 1, .8, .8,
#'     .1, .1, .1, .8, 1, .8,
#'     .1, .1, .1, .8, .8, 1
#'   ),
#'   ncol = 6, nrow = 6
#' )
#' df1 <- generate_correlation_matrix(cm, nrows = 10000)
#' model2 <- psych::fa(df1, nfactors = 2, rotate = "oblimin", fm = "pa", oblique.scores = TRUE)
#' plot_loadings(model = model2, matrix_type = "pattern", base_size = 30)
#' cm <- matrix(
#'   c(
#'     1, .01, .01, .01, .01, .01,
#'     .01, 1, .01, .01, .01, .01,
#'     .01, .01, 1, .01, .01, .01,
#'     .01, .01, .01, 1, .01, .01,
#'     .01, .01, .01, .01, 1, .01,
#'     .01, .01, .01, .01, .01, 1
#'   ),
#'   ncol = 6, nrow = 6
#' )
#' df1 <- generate_correlation_matrix(cm, nrows = 10000)
#' model3 <- psych::fa(df1, nfactors = 2, rotate = "oblimin", fm = "pa", oblique.scores = TRUE)
#' plot_loadings(model = model3, matrix_type = "pattern", base_size = 10)
plot_loadings <- function(model, matrix_type = NULL, title = "", base_size = 10, color = c("#5E912C", "white", "#5F2C91"), sort = TRUE) {
  ncolours <- 30
  colfunc <- colorRampPalette(color[c(1, 3)])
  palette_color_complementary <- colfunc(ncolours)
  Relation <- variable <- Correlation <- Loading <- Factor <- NULL
  if (is.null(matrix_type)) {
    stop("specify matrix_type either pattern or structure")
  }
  load <- model_loadings(model, cut = 0, matrix_type = matrix_type, sort = sort)
  correlation_matrix <- data.frame(model$r, variable = row.names(model$r))
  correlation_matrix <- correlation_matrix[order(row.names(correlation_matrix)), order(names(correlation_matrix))]
  if (!sort) {
    load <- load[order(row.names(load)), order(names(load))]
  }
  factor_names <- setdiff(names(load), c("Matrix", "variable"))
  names_order <- row.names(model$r)
  load <- load[, c(c("Matrix", "variable"), factor_names)]
  loadings <- reshape2::melt(load, id = "variable", variable.name = "Factor", value.name = "Loading", measure = factor_names, factorsAsStrings = TRUE)
  # loadings<-reshape2::melt(load,id="variable",measure=factor_names,variable.name="Factor",value.name="Loading")
  correlations <- reshape2::melt(correlation_matrix, id = "variable", variable.name = "Relation", value.name = "Correlation")
  # levels(loadings$variable)<-levels(correlations$variable)<-levels(correlations$Relation)<-names_order
  if (is.null(xlim)) {
    xlim <- max(loadings$Loading)
  }
  correlation_plot <- ggplot(correlations, aes(Relation, variable, fill = Correlation)) +
    geom_tile() +
    scale_fill_gradient2(low = color[1], mid = color[2], high = color[3], midpoint = 0) +
    geom_text(aes(label = round(Correlation, 2)), size = base_size / 4) +
    labs(y = "Loading", title = "Correlation Matrix") +
    theme_bw(base_size = base_size) +
    theme(
      axis.title.x = element_blank(),
      axis.title.y = element_blank(),
      axis.text.x = element_text(color = "white"),
      legend.position = "none"
    )
  stacked_loadings <- ggplot(loadings, aes(variable, abs(Loading), fill = Factor)) +
    geom_bar(stat = "identity") +
    coord_flip() +
    labs(y = "Loading", title = paste(str_proper(matrix_type), "Matrix Loadings")) +
    # scale_fill_manual(values=sample(palette_color_complementary,ncolours/4))+
    theme_bw(base_size = base_size) +
    # lims(y=c(0,1))+
    theme(
      axis.title.y = element_blank(),
      axis.title.x = element_blank(),
      axis.ticks.y = element_blank(),
      axis.text.y = element_blank()
    )
  correlation_loadings <- ggpubr::ggarrange(plotlist = list(correlation_plot, stacked_loadings))
  plot_barplot <- ggplot(loadings, aes(variable, abs(Loading), fill = Loading)) +
    facet_wrap(~Factor, nrow = 1) +
    geom_bar(stat = "identity") +
    scale_fill_gradient2(name = "Loading", high = color[1], mid = color[2], low = color[3], midpoint = 0) +
    coord_flip() +
    labs(y = "Loading", x = "", title = paste(str_proper(matrix_type), "Matrix", title)) +
    theme_bw(base_size = base_size) +
    lims(y = c(0, 1))
  plotlist <- list(correlation_loadings = correlation_loadings, plot_barplot = plot_barplot)
  invisible(lapply(plotlist, print))
  return(invisible(plotlist))
}
##########################################################################################
# PLOT SCREE
##########################################################################################
#' @title Scree plot displaying the Kaiser and Jolliffe criteria for factor extraction
#' @description Plots the eigenvalues of the correlation matrix, with lines at 1 (Kaiser criterion) and 0.7 (Jolliffe criterion).
#' @param df dataframe
#' @param title plot title
#' @param base_size base font size
#' @param color color of line and point outline
#' @return ggplot object
#' @import ggplot2
#' @importFrom reshape2 melt
#' @keywords EFA
#' @export
#' @examples
#' plot_scree(df = mtcars, title = "", base_size = 15)
plot_scree <- function(df, base_size = 15, title = "", color = c("#5F2C91", "#5E912C")) {
  x <- NULL
  eigenvalues <- data.frame(eigenvalues = eigen(cor(df, use = "pairwise.complete.obs"))$values)
  eigenvalues$x <- as.numeric(row.names(eigenvalues))
  kaiser <- length(eigenvalues$eigenvalues[eigenvalues$eigenvalues > 1])
  jolliffe <- length(eigenvalues$eigenvalues[eigenvalues$eigenvalues > .7])
  scree_plot <- ggplot(eigenvalues, aes(x = x, y = eigenvalues)) +
    geom_hline(yintercept = 1, colour = color[1]) +
    geom_hline(yintercept = 0.7, colour = color[2]) +
    geom_line(color = color[1]) +
    geom_point(aes(y = eigenvalues), size = base_size / 4, color = color[1]) +
    scale_x_continuous(labels = eigenvalues$x, breaks = eigenvalues$x) +
    theme_bw(base_size = base_size) +
    labs(x = "index", y = "Eigenvalue", title = paste("Scree plot", title)) +
    annotate("text",
      x = nrow(eigenvalues), y = max(eigenvalues$eigenvalues),
      label = paste0(
        "Top line: Kaiser criterion:", kaiser,
        "\nBottom line: Jolliffe criterion:", jolliffe
      ),
      hjust = 1, vjust = 1, size = base_size / 4
    ) +
    theme(legend.title = element_blank(), legend.position = "bottom", axis.title.x = element_blank())
  return(scree_plot)
}
##########################################################################################
# FACTOR PATTERN STRUCTURE MATRIX
##########################################################################################
#' @title Pattern and structure matrix
#' @description Returns the pattern or structure loadings of a psych EFA model as a table, leaving loadings below the cut point blank.
#' @param model psych EFA model
#' @param cut cut point for loadings
#' @param matrix_type "pattern" "structure" "all"
#' @param sort if TRUE it will sort loadings
#' @param ... arguments passed to psych::fa.sort
#' @return data frame with the matrix type, the variable and one column per factor; loadings below \code{cut} are empty strings
#' @note Pattern matrix: the unique effect of each factor on the item, with the
#'   other factors held constant (regression weights). Use it to decide which
#'   factor an item belongs to. Values can exceed 1 when factors are strongly
#'   correlated. \cr
#'   Structure matrix: the correlation of each item with each factor (the
#'   pattern matrix multiplied by the factor correlations, \code{model$Phi}). \cr
#'   Both are computed after rotation. With an orthogonal rotation (e.g.
#'   varimax) the factors are uncorrelated and the two matrices are identical.
#' @importFrom psych fa.sort
#' @keywords EFA
#' @export
#' @examples
#' model <- psych::fa(mtcars, nfactors = 2, rotate = "oblimin", fm = "pa", oblique.scores = TRUE)
#' model_loadings(model = model, cut = NULL, matrix_type = "pattern")
#' model_loadings(model = model, cut = 0.4, matrix_type = "structure")
#' model_loadings(model = model, cut = 0.4, matrix_type = "all", sort = FALSE)
model_loadings <- function(model, cut = NULL, matrix_type = "pattern", sort = TRUE, ...) {
  loading_critical <- data.frame(
    sample = c(50, 60, 70, 85, 100, 120, 150, 200, 250, 350),
    critical_loading = c(.75, .70, .65, .60, .55, .50, .45, .40, .35, .30)
  )
  n <- model$n.obs
  if (is.null(cut)) {
    cut <- loading_critical[which(abs(loading_critical$sample - n) == min(abs(loading_critical$sample - n))), 2]
  }
  if (length(model$values) > 0) {
    loading_matrix_pattern <- round(model$loadings, 2)
    loading_matrix_structure <- round(model$Structure, 2)
    if (sort) {
      loading_matrix_pattern <- psych::fa.sort(round(model$loadings, 2), ...)
      loading_matrix_structure <- psych::fa.sort(round(model$Structure, 2), ...)
    }
    loading_matrix_pattern <- data.frame(
      Matrix = "Pattern",
      variable = row.names(loading_matrix_pattern),
      ifelse(abs(loading_matrix_pattern) < cut, "", loading_matrix_pattern)
    )
    loading_matrix_structure <- data.frame(
      Matrix = "Structure",
      variable = row.names(loading_matrix_structure),
      ifelse(abs(loading_matrix_structure) < cut, "", loading_matrix_structure)
    )
    switch(matrix_type,
      pattern = {
        loading_matrix <- loading_matrix_pattern
      },
      structure = {
        loading_matrix <- loading_matrix_structure
      },
      all = {
        loading_matrix <- rbind(loading_matrix_pattern, loading_matrix_structure, make.row.names = FALSE)
      }
    )
  }
  # loading_matrix[,3:length(loading_matrix)]<-change_data_type(loading_matrix[,3:length(loading_matrix)],type="numeric")
  return(loading_matrix)
}
##########################################################################################
# EFA OBSERVED AND EXPECTED CORRELATION MATRIX RESIDUALS
##########################################################################################
#' @title Residuals for matrices
#' @description Computes the root mean squared residual and the number and proportion of absolute residuals greater than 0.05. It accepts either a psych EFA model or two correlation or covariance matrices to compare.
#' @param model psych EFA model. It has to be a correlation or covariance matrix if data is not NULL
#' @param data correlation or covariance matrix
#' @return data frame with the root mean squared residual and the number and proportion of absolute residuals above 0.05, with their formulas
#' @keywords EFA
#' @export
#' @examples
#' model <- psych::fa(mtcars, nfactors = 2, rotate = "oblimin", fm = "pa", oblique.scores = TRUE)
#' compute_residual_stats(model)
compute_residual_stats <- function(model, data = NULL) {
  if (!is.null(data)) {
    residuals <- model - data
  } else {
    residuals <- as.matrix(model$residual[upper.tri(model$residual)])
  }
  large_residuals <- abs(residuals) > 0.05
  n_large_residuals <- sum(large_residuals)
  propLargeResid <- n_large_residuals / nrow(residuals)
  rmsr <- sqrt(mean(residuals^2))
  result <- data.frame(
    residual_statistics = c(
      "Root Mean Squared Residual",
      "Number of absolute residuals > 0.05",
      "Proportion of absolute residuals > 0.05"
    ),
    value = c(rmsr, n_large_residuals, propLargeResid),
    critical = c(NA, NA, .5),
    formula = c(
      "sqrt(mean(residuals^2))",
      "abs(residuals)>0.05",
      "numberLargeResiduals/nrow(residuals)"
    )
  )
  return(result)
}
##########################################################################################
# PARALLEL ANALYSIS
##########################################################################################
#' @title Compute parallel analysis
#' @description Compares the eigenvalues of the correlation matrix of a psych EFA model with those of random data of the same size, to suggest how many factors and components to keep.
#' @param model psych EFA model
#' @param n_obs number of cases the correlations come from
#' @param n_iter number of random data sets
#' @return list of the eigenvalues of the data and of the random data (\code{eigenvalues}), the suggested number of factors (\code{factors}) and components (\code{components}), and the extraction method of the factor eigenvalues (\code{fm})
#' @details Horn's (1965) parallel analysis, computed by \code{psych::fa.parallel()} on the correlation matrix \eqn{R} of the model, so that it uses the same correlations as the model (Pearson, polychoric or other).
#' For components, \eqn{\lambda_j} is the \eqn{j}th eigenvalue of \eqn{R}; for factors, it is the \eqn{j}th eigenvalue of \eqn{R} with the communalities of a one-factor solution in its diagonal, extracted with the method of the model (minres when psych cannot use it).
#' The same eigenvalues are computed for \code{n_iter} matrices of random normal data with \eqn{N} rows and \eqn{p} columns, and \eqn{\lambda^{random}_j} is their 95th percentile.
#' The suggested number of factors (or components) \eqn{k} is the number of leading ones for which
#' \deqn{\lambda_j > \lambda^{random}_j, \quad j = 1, \ldots, k}
#' The random data change from run to run: call \code{set.seed()} first to repeat the results (on Linux and macOS, where psych simulates on several cores, also \code{RNGkind("L'Ecuyer-CMRG")}).
#' With large samples, the random eigenvalues come close to their limits, and parallel analysis tends to suggest more factors.
#' @importFrom psych fa.parallel
#' @importFrom stats quantile
#' @importFrom utils capture.output
#' @keywords EFA
#' @export
#' @examples
#' model <- psych::fa(mtcars, nfactors = 2, rotate = "oblimin", fm = "minres")
#' compute_parallel_analysis(model = model)
compute_parallel_analysis <- function(model, n_obs = model$n.obs, n_iter = 20) {
  if (is.null(n_obs) || is.na(n_obs)) {
    stop("the model has no number of observations: give n_obs")
  }
  fm <- if (isTRUE(model$fm %in% c("minres", "uls", "ols", "wls", "gls", "pa", "ml", "minchi", "minrank", "old.min"))) model$fm else "minres"
  utils::capture.output(parallel <- suppressWarnings(psych::fa.parallel(as.matrix(model$r), n.obs = n_obs, fm = fm, fa = "both", n.iter = n_iter, plot = FALSE)))
  values <- parallel$values
  eigenvalues <- data.frame(
    number = seq_along(parallel$fa.values),
    fa_observed = parallel$fa.values,
    fa_random = unname(apply(values[, grep("^F", colnames(values)), drop = FALSE], 2, stats::quantile, probs = .95)),
    pc_observed = parallel$pc.values,
    pc_random = unname(apply(values[, grep("^C", colnames(values)), drop = FALSE], 2, stats::quantile, probs = .95))
  )
  result <- list(eigenvalues = eigenvalues, factors = parallel$nfact, components = parallel$ncomp, fm = fm)
  return(result)
}
#' @title Plot parallel analysis
#' @description Plots the eigenvalues of the data and of random data from a parallel analysis, for factors and components.
#' @param parallel_analysis result of \code{\link{compute_parallel_analysis}}
#' @param base_size base font size
#' @param title plot title
#' @param color colors of the factors and the components
#' @return ggplot object
#' @importFrom ggplot2 ggplot aes geom_line geom_point scale_x_continuous scale_color_manual labs theme_bw theme element_blank
#' @keywords EFA
#' @export
#' @examples
#' model <- psych::fa(mtcars, nfactors = 2, rotate = "oblimin", fm = "minres")
#' parallel_analysis <- compute_parallel_analysis(model = model)
#' plot_parallel_analysis(parallel_analysis = parallel_analysis)
plot_parallel_analysis <- function(parallel_analysis, base_size = 10, title = "", color = c("#5F2C91", "#5E912C")) {
  number <- eigenvalue <- solution <- series <- NULL
  eigenvalues <- parallel_analysis$eigenvalues
  rows <- nrow(eigenvalues)
  long <- data.frame(
    number = rep(eigenvalues$number, times = 4),
    eigenvalue = c(eigenvalues$fa_observed, eigenvalues$fa_random, eigenvalues$pc_observed, eigenvalues$pc_random),
    solution = rep(c("factors", "components"), each = 2 * rows),
    series = rep(rep(c("data", "random data (95th percentile)"), each = rows), times = 2)
  )
  parallel_plot <- ggplot2::ggplot(long, ggplot2::aes(x = number, y = eigenvalue, color = solution, linetype = series)) +
    ggplot2::geom_line() +
    ggplot2::geom_point(size = base_size / 8) +
    ggplot2::scale_x_continuous(breaks = eigenvalues$number) +
    ggplot2::scale_color_manual(values = c(factors = color[1], components = color[2])) +
    ggplot2::labs(
      x = "factor or component", y = "eigenvalue", title = paste("Parallel analysis", title),
      subtitle = paste("suggests", parallel_analysis$factors, "factors and", parallel_analysis$components, "components")
    ) +
    ggplot2::theme_bw(base_size = base_size) +
    ggplot2::theme(legend.position = "bottom", legend.title = ggplot2::element_blank())
  return(parallel_plot)
}
##########################################################################################
# ITEM CHECKS
##########################################################################################
#' @title Compute item checks
#' @description Flags the items of a psych EFA model that are Heywood cases or that load on several factors or on none, and lists the item pairs with large residual correlations.
#' @param model psych EFA model
#' @param cut smallest absolute pattern loading that counts as salient; if NULL, the critical loading of Hair et al. (2010) for the sample size
#' @param residual_cut smallest absolute residual correlation of the pairs listed
#' @return list of the checks of each item (\code{items}), the item pairs whose absolute residual correlation is above \code{residual_cut}, largest first (\code{residual_pairs}), and the salient loading cut used (\code{cut})
#' @details With pattern loadings \eqn{a_{ik}} of item \eqn{i} on factor \eqn{k}, communalities \eqn{h^2_i}, observed correlations \eqn{r_{ij}} and reproduced correlations \eqn{\hat{r}_{ij}}, the checks are
#' \deqn{salient_{ik} = |a_{ik}| \ge cut, \quad heywood_i = h^2_i \ge .995, \quad r^*_{ij} = r_{ij} - \hat{r}_{ij}}
#' An item cross-loads when it has two or more salient loadings, and has no salient loading when none reaches the cut.
#' The Heywood threshold is .995 because psych keeps uniquenesses at or above .005 for some extraction methods (ml) and lets communalities pass 1 for others (minres, pa).
#' Absolute residual correlations above .10 suggest that a pair of items shares variance that the factors do not explain (Kline, 2016).
#' @keywords EFA
#' @export
#' @examples
#' model <- psych::fa(psych::bfi[, 1:25], nfactors = 5, rotate = "oblimin", fm = "minres")
#' compute_item_checks(model = model)
#' compute_item_checks(model = model, cut = 0.4, residual_cut = 0.1)
compute_item_checks <- function(model, cut = NULL, residual_cut = 0.05) {
  if (is.null(cut)) {
    if (is.null(model$n.obs) || is.na(model$n.obs)) {
      stop("the model has no number of observations: give cut")
    }
    loading_critical <- data.frame(
      sample = c(50, 60, 70, 85, 100, 120, 150, 200, 250, 350),
      critical_loading = c(.75, .70, .65, .60, .55, .50, .45, .40, .35, .30)
    )
    cut <- loading_critical$critical_loading[which.min(abs(loading_critical$sample - model$n.obs))]
  }
  loadings <- unclass(model$loadings)
  observed <- as.matrix(model$r)
  residual <- unclass(model$residual)
  diag(residual) <- NA
  primary <- secondary <- largest <- integer(nrow(loadings))
  for (i in seq_len(nrow(loadings))) {
    ranked <- order(abs(loadings[i, ]), decreasing = TRUE)
    primary[i] <- ranked[1]
    secondary[i] <- ranked[2]
    largest[i] <- which.max(abs(residual[i, ]))
  }
  rows <- seq_len(nrow(loadings))
  salient_loadings <- rowSums(abs(loadings) >= cut)
  items <- data.frame(
    primary_factor = colnames(loadings)[primary],
    primary_loading = loadings[cbind(rows, primary)],
    secondary_factor = colnames(loadings)[secondary],
    secondary_loading = loadings[cbind(rows, secondary)],
    salient_loadings = salient_loadings,
    cross_loading = salient_loadings > 1,
    no_salient_loading = salient_loadings == 0,
    communality = model$communality,
    heywood = model$communality >= .995,
    largest_residual = residual[cbind(rows, largest)],
    largest_residual_with = colnames(residual)[largest],
    row.names = rownames(loadings)
  )
  upper <- which(upper.tri(residual), arr.ind = TRUE)
  residual_pairs <- data.frame(
    item_1 = rownames(residual)[upper[, 1]],
    item_2 = colnames(residual)[upper[, 2]],
    observed = observed[upper],
    reproduced = observed[upper] - residual[upper],
    residual = residual[upper]
  )
  residual_pairs <- residual_pairs[abs(residual_pairs$residual) > residual_cut, ]
  residual_pairs <- residual_pairs[order(abs(residual_pairs$residual), decreasing = TRUE), ]
  row.names(residual_pairs) <- NULL
  result <- list(items = items, residual_pairs = residual_pairs, cut = cut)
  return(result)
}
##########################################################################################
# REPORT EFA
##########################################################################################
#' @title Report EFA model
#' @description Reports a psych EFA model with its plots, loadings, residuals, Bartlett's test, determinant and KMO, and writes them to PDF and Excel files when \code{file} is given.
#' @param model psych EFA model
#' @param df dataframe
#' @param file output filename
#' @param w width of pdf file
#' @param h height of pdf file
#' @param cut cut point for loadings: smaller loadings are left blank in the loadings sheet and are not salient in the item checks; when 0, all loadings are shown and the item checks use the critical loading for the sample size (Hair et al., 2010)
#' @param base_size base font size
#' @param scores if TRUE it will output factor scores in excel file
#' @return list of tables: \code{correlations}, \code{npobs}, \code{residual_stats}, \code{residual_pairs}, \code{determinant_test}, \code{bartlett_test}, \code{kmo_test}, \code{fit_index} and \code{item_checks}; also \code{loadings}, \code{factor_correlations} (oblique rotations), \code{parallel_analysis}, \code{instruction_loading_critical_values} and \code{weights} when the model has eigenvalues, and \code{scores} when \code{scores=TRUE}
#' @details Every sheet of the Excel file has help comments: on the column headers, or on the first cell when the columns are items or factors.
#' With \eqn{p} items, \eqn{k} factors, \eqn{N} cases, observed correlations \eqn{r_{ij}}, residual correlations \eqn{r^*_{ij}}, loadings \eqn{a_{ik}} and communalities \eqn{h^2_i}, the item statistics are
#' \deqn{complexity_i = \frac{(\sum_k a_{ik}^2)^2}{\sum_k a_{ik}^4}, \quad u_i = 1 - h^2_i}
#' Bartlett's test of sphericity and the Kaiser-Meyer-Olkin measure of sampling adequacy, with \eqn{R} the correlation matrix and \eqn{q_{ij}} the partial correlations, are
#' \deqn{\chi^2 = -\left(N - 1 - \frac{2p + 5}{6}\right) \log |R|, \quad df = \frac{p(p - 1)}{2}, \quad MSA = \frac{\sum_{i \ne j} r_{ij}^2}{\sum_{i \ne j} r_{ij}^2 + \sum_{i \ne j} q_{ij}^2}}
#' The model chi square uses the maximum likelihood fitting function \eqn{F} for any extraction method, with \eqn{\hat{R}} the reproduced correlation matrix with ones in its diagonal:
#' \deqn{\chi^2 = \left(N - 1 - \frac{2p + 5}{6} - \frac{2k}{3}\right) F, \quad F = \mathrm{tr}(\hat{R}^{-1} R) - \log |\hat{R}^{-1} R| - p, \quad df = \frac{p(p - 1)}{2} - pk + \frac{k(k - 1)}{2}}
#' psych computes the fit indices from the model chi square \eqn{\chi^2} with \eqn{df} degrees of freedom, the chi square \eqn{\chi^2_0} of the null model with \eqn{df_0 = p(p - 1) / 2}, and the empirical chi square \eqn{\chi^2_e = N \sum_{i < j} r^{*2}_{ij}}:
#' \deqn{RMSEA = \sqrt{\max\left(\frac{\chi^2}{df N} - \frac{1}{N - 1}, 0\right)}, \quad CFI = \frac{\max(\chi^2_0 - df_0, 0) - \max(\chi^2 - df, 0)}{\max(\chi^2_0 - df_0, 0)}}
#' \deqn{RMS = \sqrt{\frac{2 \sum_{i < j} r^{*2}_{ij}}{p(p - 1)}}, \quad CRMS = \sqrt{\frac{\sum_{i < j} r^{*2}_{ij}}{df}}}
#' \deqn{BIC = \chi^2 - df \log N, \quad SABIC = \chi^2 - df \log \frac{N + 2}{24}, \quad EBIC = \chi^2_e - df \log N, \quad ESABIC = \chi^2_e - df \log \frac{N + 2}{24}}
#' \deqn{fit = 1 - \frac{\sum_{i, j} r^{*2}_{ij}}{\sum_{i, j} r^2_{ij}}, \quad fit.off = 1 - \frac{\sum_{i \ne j} r^{*2}_{ij}}{\sum_{i \ne j} r^2_{ij}}}
#' With missing data, psych weights each squared correlation by its number of pairwise observations and uses their harmonic mean for \eqn{N}.
#' The parallel analysis and the item checks are explained on the help pages of \code{\link{compute_parallel_analysis}} and \code{\link{compute_item_checks}}.
#' @note Orthogonal=varimax, Oblique=oblimin \cr
#' Correlations above .8 between items suggest multicollinearity.
#' @importFrom psych cortest.bartlett KMO
#' @importFrom stats cor
#' @importFrom plyr rbind.fill
#' @importFrom openxlsx createWorkbook saveWorkbook
#' @keywords EFA
#' @export
#' @examples
#' model <- psych::fa(mtcars, nfactors = 2, rotate = "oblimin", fm = "minres", oblique.scores = TRUE)
#' report_efa(model = model, df = mtcars, file = file.path(tempdir(), "efa"))
#' model <- psych::fa(mtcars, nfactors = 2, rotate = "oblimin", fm = "uls", oblique.scores = TRUE)
#' report_efa(model = model, df = mtcars)
#' model <- psych::fa(mtcars, nfactors = 2, rotate = "oblimin", fm = "ols", oblique.scores = TRUE)
#' report_efa(model = model, df = mtcars)
#' model <- psych::fa(mtcars, nfactors = 2, rotate = "oblimin", fm = "wls", oblique.scores = TRUE)
#' report_efa(model = model, df = mtcars)
#' model <- psych::fa(mtcars, nfactors = 2, rotate = "oblimin", fm = "gls", oblique.scores = TRUE)
#' report_efa(model = model, df = mtcars)
#' model <- psych::fa(mtcars, nfactors = 2, rotate = "oblimin", fm = "pa", oblique.scores = TRUE)
#' report_efa(model = model, df = mtcars)
#' model <- psych::fa(mtcars, nfactors = 2, rotate = "oblimin", fm = "ml", oblique.scores = TRUE)
#' report_efa(model = model, df = mtcars)
#' model <- psych::fa(mtcars, nfactors = 2, rotate = "oblimin", fm = "minchi", oblique.scores = TRUE)
#' report_efa(model = model, df = mtcars)
#' model <- psych::fa(mtcars, nfactors = 2, rotate = "oblimin", fm = "minrank", oblique.scores = TRUE)
#' report_efa(model = model, df = mtcars)
#' model <- psych::fa(mtcars, nfactors = 2, rotate = "oblimin", fm = "old.min", oblique.scores = TRUE)
#' report_efa(model = model, df = mtcars)
#' model <- psych::fa(mtcars, nfactors = 2, rotate = "oblimin", fm = "alpha", oblique.scores = TRUE)
#' # report_efa(model=model,df=mtcars)
report_efa <- function(model, df, file = NULL, w = 10, h = 5, cut = 0, base_size = 10, scores = FALSE) {
  # help comments of the Excel sheets: on the column headers (comment) or on the first cell (title)
  comment <- list(
    r = list(
      type = paste(
        "observed correlations: correlations of the data, pairwise",
        "reproduced correlations: correlations implied by the factor model",
        "residual correlations: observed minus reproduced correlations; small residuals mean the model reproduces the data well",
        sep = "\n"
      )
    ),
    residual_stats = list(
      residual_statistics = "summaries of the residual correlations above the diagonal (observed minus reproduced correlations)",
      value = "value of the statistic",
      critical = "critical value: if more than half of the absolute residuals are above 0.05, the model may not fit well",
      formula = "how the statistic is computed"
    ),
    residual_pairs = list(
      item_1 = "first item of the pair",
      item_2 = "second item of the pair",
      observed = "observed correlation of the pair",
      reproduced = "correlation of the pair reproduced by the factor model",
      residual = "residual correlation: observed minus reproduced. Absolute values above .10 are highlighted, red when positive and purple when negative: the pair shares variance that the factors do not explain, for example through similar wording or content (Kline, 2016). A positive residual means the two items correlate more than the model implies"
    ),
    fit_index = list(
      n = "number of cases the model was fitted to. With missing data, psych counts all rows here, and uses the harmonic mean of the pairwise counts for the empirical chi square",
      "x_squared[model]" = "chi square test of the model: (N - 1 - (2p + 5) / 6 - 2k / 3) * F, where F is the maximum likelihood fitting function, p the number of items and k the number of factors. It tests whether the model reproduces the correlations exactly",
      "df[model]" = "degrees of freedom of the model: p(p - 1) / 2 - pk + k(k - 1) / 2",
      "p[model]" = "p value of the chi square test of the model: p < .05 means that the model does not reproduce the correlations exactly. With large samples even trivial misfit is significant, so read it with RMSEA, TLI and CFI",
      RMSEA = "root mean square error of approximation, from the model chi square. Below .05 suggests a close fit, below .08 an acceptable fit (Browne & Cudeck, 1993)",
      lower = "lower bound of the RMSEA confidence interval",
      upper = "upper bound of the RMSEA confidence interval",
      confidence = "confidence level of the RMSEA interval",
      RMS = "root mean square residual: the square root of the mean squared residual correlation above the diagonal. Unlike RMSEA, it assumes no normality",
      CRMS = "RMS corrected for degrees of freedom: the sum of squared residuals is divided by the degrees of freedom instead of the number of correlations, which penalizes models with more factors",
      TLI = "Tucker-Lewis index, also called the non-normed fit index. Above .95 suggests a good fit (Hu & Bentler, 1999)",
      CFI = "comparative fit index: how much better the model fits than a model of uncorrelated items. Above .95 suggests a good fit (Hu & Bentler, 1999)",
      BIC = "Bayesian information criterion: chi square - df * log(N), from the model chi square. Lower is better; compare models fitted to the same data",
      SABIC = "sample size adjusted BIC: chi square - df * log((N + 2) / 24). Lower is better",
      EBIC = "empirical BIC: chi square - df * log(N), from the empirical chi square (N times the sum of squared residual correlations), which assumes no normality. Lower is better",
      ESABIC = "empirical sample size adjusted BIC: empirical chi square - df * log((N + 2) / 24). Lower is better",
      fit = "how well the model reproduces the correlation matrix, diagonal included: 1 - SUM residual^2 / SUM r^2. Closer to 1 is better",
      fit.off = "how well the model reproduces the correlations off the diagonal: 1 - SUM residual^2 / SUM r^2, without the diagonal. Closer to 1 is better"
    ),
    parallel_analysis = list(
      number = "number of the factor or component",
      fa_observed = "eigenvalue of the factor in the data: an eigenvalue of the correlation matrix with the communalities of a one-factor solution in its diagonal",
      fa_random = "95th percentile of the same eigenvalue in random normal data of the same size (N cases, p items). Keep the factors whose eigenvalue in the data is above it",
      pc_observed = "eigenvalue of the component in the data: an eigenvalue of the correlation matrix",
      pc_random = "95th percentile of the same eigenvalue in random normal data of the same size. Keep the components whose eigenvalue in the data is above it"
    ),
    loadings = list(
      Matrix = "Pattern: the unique effect of each factor on the item\nStructure: the correlation between the item and each factor",
      variable = "item",
      type = "variance accounted: the variance that each factor explains",
      row.names.model.Vaccounted. = paste(
        "SS loadings: sum of squared loadings of the factor",
        "Proportion Var: share of the total variance that the factor explains",
        "Cumulative Var: cumulative share of the total variance",
        "Proportion Explained: share of the explained variance that the factor explains",
        "Cumulative Proportion: cumulative share of the explained variance",
        sep = "\n"
      )
    ),
    item_checks = list(
      primary_factor = "factor with the largest absolute pattern loading: the factor the item belongs to",
      primary_loading = "pattern loading of the item on its primary factor",
      secondary_factor = "factor with the second largest absolute pattern loading",
      secondary_loading = "pattern loading of the item on its secondary factor. The closer it is to the primary loading, the less clearly the item belongs to one factor",
      salient_loadings = "number of factors on which the absolute pattern loading of the item reaches the salient loading cut (in the first cell of the sheet)",
      cross_loading = "TRUE when the item has salient loadings on two or more factors: it does not measure one factor clearly. Consider rewording or removing it",
      no_salient_loading = "TRUE when no loading of the item reaches the cut: it measures none of the factors well. Consider removing it",
      communality = "share of the variance of the item that the common factors explain",
      heywood = "TRUE when the communality is .995 or more: a Heywood case, an improper solution in which the factors explain all the variance of the item, or more. Consider fewer factors, another extraction method or removing the item",
      largest_residual = "the largest residual correlation of the item in absolute value, with the item in largest_residual_with. Above .10 in absolute value, the pair shares variance that the factors do not explain (Kline, 2016)",
      largest_residual_with = "item with which the item has its largest absolute residual correlation"
    ),
    loading_critical_values = list(
      sample = "sample size",
      critical_loading = "smallest loading that is significant at alpha = .05 with power .80 for this sample size (Hair et al., 2010)"
    ),
    determinant = list(
      determinant = "determinant of the correlation matrix. It should be above 0.00001: lower values indicate multicollinearity, and calculations on such a matrix are unstable",
      above_critical = "TRUE when the determinant is above 0.00001"
    ),
    bartlett_test = list(
      "x_squared[bartlett]" = "chi square of Bartlett's test of sphericity: -(N - 1 - (2p + 5) / 6) * log(determinant), with N cases and p items",
      "df[bartlett]" = "degrees of freedom of Bartlett's test: p(p - 1) / 2",
      "p[bartlett]" = "p value of Bartlett's test, which tests whether the correlation matrix is an identity matrix, that is, whether the items are uncorrelated. A significant result (p < .05) means the items correlate enough for factor analysis"
    ),
    msa = list(
      Overall_MSA = "Kaiser-Meyer-Olkin measure of sampling adequacy of all items: SUM r^2 / (SUM r^2 + SUM partial r^2). Below .5 unacceptable, .5 to .6 miserable, .6 to .7 mediocre, .7 to .8 middling, .8 to .9 meritorious, .9 and above marvelous (Kaiser, 1974)",
      MSA = "measure of sampling adequacy of each item, from its own correlations. Items below .5 are candidates for removal",
      Kaiser_1974 = "Kaiser's (1974) label for the MSA of each item: below .5 Unacceptable, .5 to .6 Miserable, .6 to .7 Mediocre, .7 to .8 Middling, .8 to .9 Meritorious, .9 and above Marvelous. A value on a boundary gets the higher label"
    ),
    communalities = list(
      complexity = "Hofmann's index of complexity for each item: (SUM a_i^2)^2 / SUM a_i^4, where a_i is the loading on factor i. It is 1 when the item loads on one factor only and grows with the number of factors it loads on (Hofmann, 1978)",
      communality = "communality estimates for each item: the share of its variance explained by the common factors. With uncorrelated factors this is the sum of the item's squared loadings; with correlated factors it is the sum of pattern times structure loadings",
      communalities = "for minrank factor analysis, the total common variance of each item, which can exceed the communality. For other methods use communality",
      uniquenesses = "uniqueness of each item: the share of its variance that the common factors do not explain, 1 - communality",
      values = "eigenvalues of the common factor solution",
      e.values = "eigenvalues of the original correlation matrix"
    ),
    call = list(
      call = "the call that fitted the model"
    )
  )
  title <- list(
    n = "number of pairwise complete observations for each pair of items",
    weights = "factor score weights: regression weights that turn the standardized items into factor score estimates",
    scores = "factor score estimates of each case",
    residual_pairs = "item pairs whose absolute residual correlation is above 0.05 (counted in the sheet residual stats), largest first",
    factor_correlations = "correlations between the factors (Phi) after the oblique rotation. Read the pattern loadings with them: the higher the correlations, the more the pattern and structure loadings differ. Correlations below .32 (less than 10% shared variance) suggest that an orthogonal rotation would do (Tabachnick & Fidell, 2013); correlations above .85 suggest that two factors may not be distinct (Kline, 2016)"
  )
  instruction_kaiser <- "Kaiser's criterion is accurate for fewer than 30 variables and communalities greater than .7 or when the sample size exceeds 250 and average communality is greater than .6\n The eigenvalues associated with each factor represent the variance explained by that particular linear component\n Histogram of residuals may show outliers or a bad model fit it may also indicate that we may have to remove items\n"
  instruction_loadings <- "Pattern loadings: the unique effect of each factor on the item, with the other factors held constant (regression weights). Use them to assign items to factors.\nStructure loadings: the correlation between each item and each factor (pattern loadings multiplied by the factor correlations).\nBoth come after rotation. With uncorrelated factors (e.g. varimax) they are identical."
  instruction_communalities <- "h2: Communality, Communality is the proportion of common variance within a variable"
  instruction_loading_critical_values <- data.frame(
    sample = c(50, 60, 70, 85, 100, 120, 150, 200, 250, 350),
    critical_loading = c(.75, .70, .65, .60, .55, .50, .45, .40, .35, .30)
  )
  ##########################################################################################
  instruction_kmo <- data.frame(
    value = c("between .0 and .5", "between .5 and .6", "between .6 and .7", "between .7 and .8", "between .8 and .9", "between .9 and  1"),
    "Kaiser (1974)" = c("Unacceptable", "Miserable", "Mediocre", "Middling", "Meritorious", "Marvelous"),
    Source = "Kaiser (1974)",
    check.names = FALSE
  )
  correlationmatrix <- stats::cor(df, use = "pairwise.complete.obs")
  bartlett <- psych::cortest.bartlett(correlationmatrix, nrow(df))
  determinant_test <- data.frame(determinant = det(correlationmatrix), above_critical = det(correlationmatrix) > 0.00001)
  kmo <- psych::KMO(df)
  kmo_test <- data.frame(Overall_MSA = kmo$MSA, MSA = kmo$MSAi)
  kmo_test$Kaiser_1974 <- as.character(cut(kmo_test$MSA,
    breaks = c(-Inf, .5, .6, .7, .8, .9, Inf),
    labels = c("Unacceptable", "Miserable", "Mediocre", "Middling", "Meritorious", "Marvelous"),
    right = FALSE
  ))

  bartlett_test <- data.frame("x_squared[bartlett]" = bartlett$chisq, "df[bartlett]" = bartlett$df, "p[bartlett]" = bartlett$p.value, check.names = FALSE)
  ##########################################################################################
  fit_index <- data.frame(
    n = model$n.obs,
    "x_squared[model]" = model$STATISTIC,
    "df[model]" = model$dof,
    "p[model]" = model$PVAL,
    t(model$RMSEA),
    RMS = model$rms,
    CRMS = model$crms,
    TLI = model$TLI,
    CFI = model$CFI,
    BIC = model$BIC,
    SABIC = model$SABIC,
    EBIC = model$EBIC,
    ESABIC = model$ESABIC,
    fit = model$fit,
    fit.off = model$fit.off,
    check.names = FALSE
  )
  n <- model$n.obs
  if (is.null(n) || is.na(n)) {
    n <- nrow(df)
  }
  salient_cut <- if (cut > 0) cut else instruction_loading_critical_values$critical_loading[which.min(abs(instruction_loading_critical_values$sample - n))]
  checks <- compute_item_checks(model = model, cut = salient_cut)
  title$item_checks <- paste0(
    "checks of each item, from the pattern loadings; flagged cells are red. Salient loading cut: ", salient_cut,
    if (cut > 0) " (the cut argument)" else paste0(" (the critical loading of Hair et al., 2010, for N = ", n, ")")
  )

  plot <- list()
  parallel_analysis <- NULL
  filename <- paste0(file, ".xlsx")
  if (length(model$values) > 0) {
    # parallel<-psych::fa.parallel(df,n.obs=NULL,fm="minres",fa="both",main="Parallel Analysis Scree Plots",n.iter=20,error.bars=TRUE,se.bars=TRUE,SMC=FALSE,ylabel=NULL,show.legend=TRUE,sim=TRUE,quant=.95,cor="cor",use="pairwise")
    parallel_analysis <- tryCatch(
      compute_parallel_analysis(model = model, n_obs = n),
      error = function(e) {
        warning("parallel analysis failed: ", conditionMessage(e), call. = FALSE)
        return(NULL)
      }
    )
    plot[["plot_scree"]] <- plot_scree(df = df, base_size = base_size, title = "")
    if (!is.null(parallel_analysis)) {
      title$parallel_analysis <- paste0(
        "parallel analysis (Horn, 1965) suggests ", parallel_analysis$factors, " factors and ", parallel_analysis$components,
        " components: keep those whose eigenvalue in the data is above the one in random data. ",
        "With large samples it tends to suggest more factors, so read it with the scree plot, the fit indices and how interpretable the factors are. ",
        "The random data change from run to run: call set.seed() before report_efa() to repeat the results"
      )
      plot[["plot_parallel_analysis"]] <- plot_parallel_analysis(parallel_analysis = parallel_analysis, base_size = base_size)
    }
    plot[["plot_loadings_structure"]] <- plot_loadings(model = model, matrix_type = "structure", base_size = base_size)
    plot[["plot_loadings_pattern"]] <- plot_loadings(model = model, matrix_type = "pattern", base_size = base_size)
  }
  plot[["plot_residual_histogram"]] <- plot_histogram(df = data.frame(data = model$residual[upper.tri(model$residual)])$data, bins = 30, title = "Histogram of residuals", base_size = base_size)
  report_pdf(plotlist = plot, file = file, w = w, h = h, print_plot = TRUE)

  residual_stats <- compute_residual_stats(model = model)

  model_communality <- data.frame(
    complexity = model$complexity,
    communality = model$communality,
    communalities = model$communalities,
    uniquenesses = model$uniquenesses,
    values = model$values,
    e.values = model$e.values
  )

  correlations <- rbind(
    data.frame(type = "reproduced correlations", model$model),
    data.frame(type = "observed correlations", model$r),
    data.frame(type = "residual correlations", model$residual)
  )
  loadings <- plyr::rbind.fill(
    model_loadings(model = model, cut = cut, matrix_type = "all"),
    # data.frame(type="Phi",model$Phi),
    data.frame(type = "variance accounted", row.names(model$Vaccounted), model$Vaccounted)
  )
  model_call <- data.frame(call = call_to_string(model = model))

  result <- list(
    correlations = correlations, npobs = model$np.obs, residual_stats = residual_stats, residual_pairs = checks$residual_pairs,
    determinant_test = determinant_test, bartlett_test = bartlett_test, kmo_test = kmo_test, fit_index = fit_index, item_checks = checks$items
  )
  if (length(model$values) > 0) {
    result[["loadings"]] <- loadings
    result[["factor_correlations"]] <- model$Phi
    result[["parallel_analysis"]] <- parallel_analysis
    result[["instruction_loading_critical_values"]] <- instruction_loading_critical_values
    result[["weights"]] <- model$weights
  }
  if (scores) {
    result[["scores"]] <- model$scores
  }
  if (!is.null(file)) {
    if (file.exists(filename)) file.remove(filename)
    wb <- openxlsx::createWorkbook()
    excel_matrix(df = correlations, workbook = wb, sheet = "r", comment = comment$r, conditional_formatting = TRUE, numFmt = "#0.00")
    excel_matrix(df = model$np.obs, workbook = wb, sheet = "n", title = title$n, conditional_formatting = TRUE, numFmt = "#0.00")
    excel_matrix(df = residual_stats, workbook = wb, sheet = "residual stats", comment = comment$residual_stats, conditional_formatting = FALSE)
    excel_critical_value(df = checks$residual_pairs, workbook = wb, sheet = "residual pairs", title = title$residual_pairs, comment = comment$residual_pairs, critical = list(residual = c(">0.1", "<-0.1")))
    excel_critical_value(df = fit_index, workbook = wb, sheet = "fit_index", comment = comment$fit_index)

    if (length(model$values) > 0) {
      if (!is.null(parallel_analysis)) {
        excel_matrix(df = parallel_analysis$eigenvalues, workbook = wb, sheet = "parallel analysis", title = title$parallel_analysis, comment = comment$parallel_analysis)
      }
      excel_matrix(df = loadings, workbook = wb, sheet = "loadings", title = instruction_loadings, comment = comment$loadings, conditional_formatting = TRUE)
      if (!is.null(model$Phi)) {
        excel_matrix(df = model$Phi, workbook = wb, sheet = "factor correlations", title = title$factor_correlations)
      }
      # "<>FALSE" rather than "=TRUE": openxlsx puts the cell before a rule only when the rule starts without a capital letter
      excel_critical_value(df = checks$items, workbook = wb, sheet = "item checks", title = title$item_checks, comment = comment$item_checks, critical = list(cross_loading = "<>FALSE", no_salient_loading = "<>FALSE", heywood = "<>FALSE"))
      excel_matrix(df = instruction_loading_critical_values, workbook = wb, sheet = "loading critical values", comment = comment$loading_critical_values, conditional_formatting = TRUE)
      excel_matrix(df = model$weights, workbook = wb, sheet = "weights", title = title$weights, conditional_formatting = FALSE)
    }

    excel_critical_value(df = determinant_test, workbook = wb, sheet = "determinant", comment = comment$determinant)
    excel_critical_value(df = bartlett_test, workbook = wb, sheet = "bartlett test", comment = comment$bartlett_test)
    excel_critical_value(df = kmo_test, workbook = wb, sheet = "msa", comment = comment$msa)

    excel_matrix(df = model_communality, workbook = wb, sheet = "communalities", title = instruction_kaiser, comment = comment$communalities, conditional_formatting = FALSE)
    if (scores) {
      excel_matrix(df = model$scores, workbook = wb, sheet = "scores", title = title$scores, conditional_formatting = TRUE)
    }
    excel_matrix(df = model_call, workbook = wb, sheet = "call", comment = comment$call)
    openxlsx::saveWorkbook(wb, filename)
  }
  return(result)
}
##########################################################################################
# LOADINGS PLOT STACKED WRAPPED
##########################################################################################
# plot_loadings<-function(model) {
#   sorted.model<-psych::fa.sort(model,polar=FALSE)
#   pattern_matrix<-data.frame(sorted.model$loadings[,1:model$factors],stringsAsFactors=FALSE)
#   loadings<-data.frame(pattern_matrix,variable=row.names(pattern_matrix),stringsAsFactors=FALSE)
#   loadings<-reshape2::melt(loadings,id="variable",measure=names(data.frame(model$Structure[])),variable.name="Factor",value.name="Loading",factorsAsStrings=TRUE)
#   loadings$variable<-factor(loadings$variable,levels=loadings$variable)
#   wrapped_loadings<-ggplot(loadings,aes(variable,abs(Loading),fill=Loading))+facet_wrap(~Factor,nrow=1)+geom_bar(stat="identity")+scale_fill_gradient2(name="Loading",high="blue",mid="white",low="red",midpoint=0)+
#     coord_flip()+labs(y="Loading Strength",x="")+theme_bw()
#   stacked_loadings<-ggplot(loadings,aes(variable,abs(Loading),fill=Factor))+geom_bar(stat="identity")+coord_flip()+labs(y="Loading Strength")+theme_bw(base_size=10)+theme(axis.title.y=element_blank())
#   print(wrapped_loadings)
#   print(stacked_loadings)
# }
# plot_loadings(model)
##########################################################################################
# NOTES
##########################################################################################
# model$complexity
# model$communality
# model$communalities
# model$uniquenesses
# model$values
# model$e.values
# model$residual
# model$model
# model$r
# model$np.obs
# model$scores
# model$RMSEA
# model$rms
# model$crms
# model$TLI
# model$BIC
# model$SABIC
# model$EBIC
# model$ESABIC
# model$fit
# model$fit.off
# model$weights
# model$Call
# model$Phi
# model$loadings
# model$Structure
# model$r.scores
# model$score.cor
# model$rot.mat
# model$Vaccounted
# model$communality.iterations
# model$R2
# model$valid
# model$criteria
# model$R2.scores
# model$dof
# model$chi
# model$null.model
# model$null.dof
# model$null.chisq
# model$nh
# model$EPVAL
# model$sd
# model$factors
# model$n.obs
# model$objective
# model$STATISTIC
# model$PVAL
# model$rotation
# model$fm
# model$method
# model$fn
##########################################################################################
#
##########################################################################################
# This function for obtaining reproduced correlations and residuals, suggested in the literature, is not right at the moment but they may fix it in future.
# reproducedcorrelations<-factor.model(model$loadings)
# residuals<-factor.residuals(correlationmatrix,model$loadings)
# Factor loading = The pearson correlation between a factor and a variable
# If we square a factor loading we obtain a measure of substantive importance of a particular variable to a factor
# Communality = The proportion of common variance of a variable
# A communality of 1 has 0 random variance and 0 unique variance
##########################################################################################
#
##########################################################################################
# parallel<-psych::fa.parallel(personality,n.obs=NULL,fm="minres",fa="both",main="Parallel Analysis Scree Plots",n.iter=20,error.bars=TRUE,se.bars=TRUE,SMC=TRUE,ylabel=NULL,show.legend=TRUE,sim=TRUE,quant=.95,cor="cor",use="pairwise")
# psych::vss(personality,n=20,rotate="varimax",diagonal=FALSE,fm="minres",n.obs=NULL,plot=TRUE,title="Very Simple Structure",use="pairwise",cor="cor")
