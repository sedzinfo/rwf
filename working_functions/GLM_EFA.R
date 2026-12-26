##########################################################################################
# LOADINGS PLOT STACKED WITH CORRELATION
##########################################################################################
#' @title Plot loadings
#' @description Plots the loadings of a psych EFA model as bar charts, next to a heatmap of the correlation matrix.
#' @param model psych EFA model
#' @param matrix_type "pattern" or "structure"
#' @param title text added to the title of the bar charts
#' @param base_size base font size
#' @param color three colors: negative values, zero and positive values
#' @param sort when TRUE, sorts the items as \code{psych::fa.sort} does
#' @param print_plot when TRUE, prints the plots
#' @return list with \code{correlation_loadings}, the correlation heatmap beside the absolute loadings stacked across factors (their sum is neither a loading nor a communality), and \code{plot_barplot}, the loadings of each factor, returned invisibly
#' @importFrom ggplot2 ggplot aes geom_tile scale_fill_gradient2 geom_text labs theme_bw theme element_blank element_text geom_bar coord_flip facet_wrap lims xlim
#' @importFrom reshape2 melt
#' @importFrom ggpubr ggarrange
#' @importFrom grDevices colorRampPalette
#' @keywords EFA
#' @export
#' @examples
#' model <- psych::fa(
#'   mtcars,
#'   nfactors = 2,
#'   rotate = "oblimin",
#'   fm = "pa",
#'   oblique.scores = TRUE
#' )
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
#' df1 <- generate_correlation_matrix(correlation_matrix = cm, nrows = 10000)
#' model1 <- psych::fa(
#'   df1,
#'   nfactors = 2,
#'   rotate = "oblimin",
#'   fm = "pa",
#'   oblique.scores = TRUE
#' )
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
#' df1 <- generate_correlation_matrix(correlation_matrix = cm, nrows = 10000)
#' model2 <- psych::fa(
#'   df1,
#'   nfactors = 2,
#'   rotate = "oblimin",
#'   fm = "pa",
#'   oblique.scores = TRUE
#' )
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
#' df1 <- generate_correlation_matrix(correlation_matrix = cm, nrows = 10000)
#' model3 <- psych::fa(
#'   df1,
#'   nfactors = 2,
#'   rotate = "oblimin",
#'   fm = "pa",
#'   oblique.scores = TRUE
#' )
#' plot_loadings(model = model3, matrix_type = "pattern", base_size = 10)
plot_loadings <- function(model, matrix_type = NULL, title = "", base_size = 10, color = c("#5E912C", "white", "#5F2C91"), sort = TRUE, print_plot = TRUE) {
  ncolours <- 30
  colfunc <- grDevices::colorRampPalette(color[c(1, 3)])
  palette_color_complementary <- colfunc(ncolours)
  relation <- variable <- correlation <- loading <- factor_name <- NULL
  if (is.null(matrix_type)) {
    stop("specify matrix_type either pattern or structure")
  }
  load <- model_loadings(model = model, cut = 0, matrix_type = matrix_type, sort = sort)
  correlation_matrix <- data.frame(model$r, variable = row.names(model$r))
  correlation_matrix <- correlation_matrix[order(row.names(correlation_matrix)), order(names(correlation_matrix))]
  if (!sort) {
    load <- load[order(row.names(load)), order(names(load))]
  }
  factor_names <- setdiff(names(load), c("Matrix", "variable"))
  names_order <- row.names(model$r)
  load <- load[, c(c("Matrix", "variable"), factor_names)]
  loadings <- reshape2::melt(load, id = "variable", variable.name = "factor_name", value.name = "loading", measure = factor_names, factorsAsStrings = TRUE)
  # loadings<-reshape2::melt(load,id="variable",measure=factor_names,variable.name="Factor",value.name="Loading")
  correlations <- reshape2::melt(correlation_matrix, id = "variable", variable.name = "relation", value.name = "correlation")
  # levels(loadings$variable)<-levels(correlations$variable)<-levels(correlations$Relation)<-names_order
  if (is.null(xlim)) {
    xlim <- max(loadings$loading)
  }
  correlation_plot <- ggplot2::ggplot(correlations, ggplot2::aes(relation, variable, fill = correlation)) +
    ggplot2::geom_tile() +
    ggplot2::scale_fill_gradient2(low = color[1], mid = color[2], high = color[3], midpoint = 0) +
    ggplot2::geom_text(ggplot2::aes(label = round(correlation, 2)), size = base_size / 4) +
    ggplot2::labs(y = "Loading", title = "Correlation Matrix") +
    ggplot2::theme_bw(base_size = base_size) +
    ggplot2::theme(
      axis.title.x = ggplot2::element_blank(),
      axis.title.y = ggplot2::element_blank(),
      axis.text.x = ggplot2::element_text(color = "white"),
      legend.position = "none"
    )
  stacked_loadings <- ggplot2::ggplot(loadings, ggplot2::aes(variable, abs(loading), fill = factor_name)) +
    ggplot2::geom_bar(stat = "identity") +
    ggplot2::coord_flip() +
    ggplot2::labs(y = "Loading", fill = "Factor", title = paste(str_proper(x = matrix_type), "Matrix: absolute loadings, stacked across factors")) +
    # scale_fill_manual(values=sample(palette_color_complementary,ncolours/4))+
    ggplot2::theme_bw(base_size = base_size) +
    # lims(y=c(0,1))+
    ggplot2::theme(
      axis.title.y = ggplot2::element_blank(),
      axis.title.x = ggplot2::element_blank(),
      axis.ticks.y = ggplot2::element_blank(),
      axis.text.y = ggplot2::element_blank()
    )
  correlation_loadings <- ggpubr::ggarrange(plotlist = list(correlation_plot, stacked_loadings))
  # the colors of the heatmap: negative loadings color[1], positive loadings color[3]
  plot_barplot <- ggplot2::ggplot(loadings, ggplot2::aes(variable, abs(loading), fill = loading)) +
    ggplot2::facet_wrap(~factor_name, nrow = 1) +
    ggplot2::geom_bar(stat = "identity") +
    ggplot2::scale_fill_gradient2(name = "Loading", high = color[3], mid = color[2], low = color[1], midpoint = 0) +
    ggplot2::coord_flip() +
    ggplot2::labs(y = "Loading", x = "", title = paste(str_proper(x = matrix_type), "Matrix", title)) +
    ggplot2::theme_bw(base_size = base_size) +
    # loadings above 1 (Heywood cases) stretch the axis instead of being dropped
    ggplot2::lims(y = c(0, max(1, abs(loadings$loading))))
  plotlist <- list(correlation_loadings = correlation_loadings, plot_barplot = plot_barplot)
  if (print_plot) {
    invisible(lapply(plotlist, print))
  }
  return(invisible(plotlist))
}
##########################################################################################
# PLOT SCREE
##########################################################################################
#' @title Plot eigenvalues as a scree plot
#' @description Plots the eigenvalues of the correlation matrix, with lines at 1 (Kaiser criterion) and 0.7 (Jolliffe criterion).
#' @param df dataframe; not needed when \code{correlation} is given
#' @param base_size base font size
#' @param title text added to the plot title
#' @param color two colors: the eigenvalues and the Kaiser line, then the Jolliffe line
#' @param correlation correlation matrix to use instead of the Pearson correlations of \code{df}, such as \code{model$r} of a psych model
#' @return ggplot object
#' @details The number of factors each criterion suggests is the number of eigenvalues \eqn{\lambda_j} of the correlation matrix above its line:
#' \deqn{k_{Kaiser} = \sum_j [\lambda_j > 1], \quad k_{Jolliffe} = \sum_j [\lambda_j > 0.7]}
#' @importFrom ggplot2 ggplot aes geom_hline geom_line geom_point scale_x_continuous theme_bw labs annotate theme element_blank
#' @importFrom stats cor
#' @keywords EFA
#' @export
#' @examples
#' plot_scree(df = mtcars, title = "", base_size = 15)
#' plot_scree(
#'   correlation = stats::cor(mtcars, method = "spearman"),
#'   title = "(Spearman)"
#' )
plot_scree <- function(df, base_size = 15, title = "", color = c("#5F2C91", "#5E912C"), correlation = NULL) {
  x <- eigenvalue <- NULL
  if (is.null(correlation)) {
    correlation <- stats::cor(df, use = "pairwise.complete.obs")
  }
  values <- eigen(as.matrix(correlation), symmetric = TRUE, only.values = TRUE)$values
  scree <- data.frame(x = seq_along(values), eigenvalue = values)
  kaiser <- sum(scree$eigenvalue > 1)
  jolliffe <- sum(scree$eigenvalue > .7)
  scree_plot <- ggplot2::ggplot(scree, ggplot2::aes(x = x, y = eigenvalue)) +
    ggplot2::geom_hline(yintercept = 1, color = color[1]) +
    ggplot2::geom_hline(yintercept = 0.7, color = color[2]) +
    ggplot2::geom_line(color = color[1]) +
    ggplot2::geom_point(size = base_size / 4, color = color[1]) +
    ggplot2::scale_x_continuous(labels = scree$x, breaks = scree$x) +
    ggplot2::theme_bw(base_size = base_size) +
    ggplot2::labs(x = "index", y = "Eigenvalue", title = paste("Scree plot", title)) +
    ggplot2::annotate("text",
      x = nrow(scree), y = max(scree$eigenvalue),
      label = paste0(
        "Top line: Kaiser criterion:", kaiser,
        "\nBottom line: Jolliffe criterion:", jolliffe
      ),
      hjust = 1, vjust = 1, size = base_size / 4
    ) +
    ggplot2::theme(legend.title = ggplot2::element_blank(), legend.position = "bottom", axis.title.x = ggplot2::element_blank())
  return(scree_plot)
}
##########################################################################################
# CRITICAL LOADING
##########################################################################################
#' @title Compute the critical loading for a sample size
#' @description Computes the smallest factor loading that is significant for a sample size, from the table of Hair et al. (2010).
#' @param n sample size, one or more
#' @return critical loading for each sample size; NA when the sample size is NA
#' @details Hair et al. (2010) give the loading that is significant at \eqn{\alpha = .05} with power .80 for 10 sample sizes \eqn{N_j}, from .75 for 50 cases to .30 for 350 cases.
#' The function takes the row of the largest tabled sample size that \eqn{N} reaches:
#' \deqn{cut(N) = c_j, \quad j = \max(1, \max\{i : N_i \le N\})}
#' so fewer than 50 cases get .75 and more than 350 cases get .30.
#' @references Hair, J. F., Black, W. C., Babin, B. J., & Anderson, R. E. (2010). Multivariate data analysis (7th ed.). Pearson.
#' @keywords EFA
#' @export
#' @examples
#' compute_critical_loading(n = c(32, 96, 100, 349, 2800))
compute_critical_loading <- function(n) {
  critical <- data.frame(
    sample = c(50, 60, 70, 85, 100, 120, 150, 200, 250, 350),
    critical_loading = c(.75, .70, .65, .60, .55, .50, .45, .40, .35, .30)
  )
  row <- pmax(1, findInterval(n, critical$sample))
  result <- critical$critical_loading[row]
  return(result)
}
##########################################################################################
# FACTOR PATTERN STRUCTURE MATRIX
##########################################################################################
#' @title Tabulate pattern and structure loadings
#' @description Tabulates the pattern or structure loadings of a psych EFA model, leaving loadings below the cut point empty.
#' @param model psych EFA model
#' @param cut cut point for loadings; when NULL, the critical loading for the sample size (see \code{\link{compute_critical_loading}})
#' @param matrix_type "pattern", "structure" or "all"
#' @param sort when TRUE, sorts the items as \code{psych::fa.sort} does
#' @param ... arguments passed to psych::fa.sort
#' @return data frame with the matrix type, the variable and one column per factor; loadings below \code{cut} are NA, so the table stays numeric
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
#' model <- psych::fa(
#'   mtcars,
#'   nfactors = 2,
#'   rotate = "oblimin",
#'   fm = "pa",
#'   oblique.scores = TRUE
#' )
#' model_loadings(model = model, cut = NULL, matrix_type = "pattern")
#' model_loadings(model = model, cut = 0.4, matrix_type = "structure")
#' model_loadings(model = model, cut = 0.4, matrix_type = "all", sort = FALSE)
model_loadings <- function(model, cut = NULL, matrix_type = "pattern", sort = TRUE, ...) {
  if (is.null(cut)) {
    cut <- compute_critical_loading(n = model$n.obs)
    if (length(cut) == 0 || is.na(cut)) {
      stop("the model has no number of observations: give cut")
    }
  }
  if (length(model$values) > 0) {
    loading_matrix_pattern <- round(unclass(model$loadings), 2)
    loading_matrix_structure <- round(unclass(model$Structure), 2)
    if (sort) {
      loading_matrix_pattern <- psych::fa.sort(loading_matrix_pattern, ...)
      loading_matrix_structure <- psych::fa.sort(loading_matrix_structure, ...)
    }
    # loadings below the cut become NA rather than "", so the table stays numeric
    loading_matrix_pattern[abs(loading_matrix_pattern) < cut] <- NA
    loading_matrix_structure[abs(loading_matrix_structure) < cut] <- NA
    loading_matrix_pattern <- data.frame(
      Matrix = "Pattern",
      variable = row.names(loading_matrix_pattern),
      loading_matrix_pattern
    )
    loading_matrix_structure <- data.frame(
      Matrix = "Structure",
      variable = row.names(loading_matrix_structure),
      loading_matrix_structure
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
#' model <- psych::fa(
#'   mtcars,
#'   nfactors = 2,
#'   rotate = "oblimin",
#'   fm = "pa",
#'   oblique.scores = TRUE
#' )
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
#' When \code{cut} is NULL, it is the critical loading of Hair et al. (2010) for the largest sample size of their table that the data reach (.75 below 50 cases; see \code{\link{compute_critical_loading}}).
#' The Heywood threshold is .995 because psych keeps uniquenesses at or above .005 for some extraction methods (ml) and lets communalities pass 1 for others (minres, pa).
#' Absolute residual correlations above .10 suggest that a pair of items shares variance that the factors do not explain (Kline, 2016).
#' @keywords EFA
#' @export
#' @examples
#' model <- psych::fa(
#'   psych::bfi[, 1:25],
#'   nfactors = 5,
#'   rotate = "oblimin",
#'   fm = "minres"
#' )
#' compute_item_checks(model = model)
#' compute_item_checks(model = model, cut = 0.4, residual_cut = 0.1)
compute_item_checks <- function(model, cut = NULL, residual_cut = 0.05) {
  if (is.null(cut)) {
    if (is.null(model$n.obs) || is.na(model$n.obs)) {
      stop("the model has no number of observations: give cut")
    }
    cut <- compute_critical_loading(n = model$n.obs)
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
# FACTOR RELIABILITY
##########################################################################################
#' @title Compute the reliability of each factor
#' @description Computes the standardized alpha and the omega of the items that load saliently on each factor of a psych EFA model.
#' @param model psych EFA model
#' @param cut smallest absolute pattern loading that assigns an item to its factor; if NULL, the critical loading for the sample size (see \code{\link{compute_critical_loading}})
#' @return data frame with one row per factor: the number of items assigned to it (\code{items}), the standardized alpha (\code{alpha}), the omega (\code{omega}) and the items (\code{item_names})
#' @details Each item goes to the factor of its largest absolute pattern loading when that loading reaches \code{cut}, as in \code{\link{compute_item_checks}}, and items with negative loadings are reversed.
#' With \eqn{k} items, their correlation matrix \eqn{R} after reversal, taken from the matrix the model analyzed (polychoric when the model is), and their pattern loadings \eqn{\lambda_i} on the factor,
#' \deqn{\alpha = \frac{k}{k - 1}\left(1 - \frac{k}{\mathbf{1}'R\mathbf{1}}\right), \quad \omega = \frac{(\sum_i |\lambda_i|)^2}{\mathbf{1}'R\mathbf{1}}}
#' where \eqn{\mathbf{1}'R\mathbf{1}} is the variance of the sum of the standardized items.
#' Omega is the share of that variance due to this factor alone, from the pattern loadings of the whole model (after McDonald, 1999). It is not McDonald's omega total of the items: with correlated factors or cross-loadings, part of the variance the items share comes through the other factors, so omega can fall below alpha. \code{psych::omega(m = r, nfactors = 1)} on the correlations \code{r} of a factor's items gives their omega total.
#' Both are NA for factors with fewer than 2 items. Values of .70 or more are usually acceptable for research (Nunnally & Bernstein, 1994).
#' @references McDonald, R. P. (1999). Test theory: A unified treatment. Lawrence Erlbaum.
#'
#' Nunnally, J. C., & Bernstein, I. H. (1994). Psychometric theory (3rd ed.). McGraw-Hill.
#' @keywords EFA
#' @export
#' @examples
#' model <- psych::fa(
#'   psych::bfi[, 1:25],
#'   nfactors = 5,
#'   rotate = "oblimin",
#'   fm = "minres"
#' )
#' compute_factor_reliability(model = model)
#' compute_factor_reliability(model = model, cut = 0.4)
compute_factor_reliability <- function(model, cut = NULL) {
  checks <- compute_item_checks(model = model, cut = cut)$items
  loadings <- unclass(model$loadings)
  observed <- as.matrix(model$r)
  # the primary loading reaches the cut when the item has at least one salient loading
  assigned <- checks$salient_loadings > 0
  rows <- lapply(colnames(loadings), function(factor_name) {
    items <- rownames(checks)[assigned & checks$primary_factor == factor_name]
    k <- length(items)
    alpha <- omega <- NA_real_
    if (k > 1) {
      lambda <- loadings[items, factor_name]
      reflect <- sign(lambda)
      total <- sum(observed[items, items] * outer(reflect, reflect))
      alpha <- k / (k - 1) * (1 - k / total)
      omega <- sum(abs(lambda))^2 / total
    }
    data.frame(factor = factor_name, items = k, alpha = alpha, omega = omega, item_names = paste(items, collapse = ", "))
  })
  result <- do.call(rbind, rows)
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
#' @param cut cut point for loadings: smaller loadings are left blank in the loadings sheet and are not salient in the item checks; when 0, all loadings are shown, and when 0 or NULL the item checks use the critical loading for the sample size (Hair et al., 2010)
#' @param base_size base font size
#' @param scores if TRUE it will output factor scores in excel file
#' @return list of tables: \code{correlations}, \code{npobs}, \code{residual_stats}, \code{residual_pairs}, \code{determinant_test}, \code{bartlett_test}, \code{kmo_test}, \code{fit_index}, \code{item_checks}, \code{communalities}, \code{eigenvalues}, \code{sample_size}, \code{reliability}, \code{score_adequacy} (NULL when the model has no factor score R square), \code{call} with the model settings, and \code{plots} (the plots of the PDF file, which are not printed); also \code{loadings}, \code{factor_correlations} (oblique rotations), \code{parallel_analysis}, \code{instruction_loading_critical_values} and \code{weights} when the model has eigenvalues, and \code{scores} when \code{scores=TRUE}
#' @details Every sheet of the Excel file has help comments: on the column headers, or on the first cell when the columns are items or factors.
#' With \eqn{p} items, \eqn{k} factors, \eqn{N} cases, observed correlations \eqn{r_{ij}}, residual correlations \eqn{r^*_{ij}}, loadings \eqn{a_{ik}} and communalities \eqn{h^2_i}, the item statistics are
#' \deqn{complexity_i = \frac{(\sum_k a_{ik}^2)^2}{\sum_k a_{ik}^4}, \quad u_i = 1 - h^2_i}
#' Bartlett's test of sphericity and the Kaiser-Meyer-Olkin measure of sampling adequacy, with \eqn{R} the correlation matrix the model analyzed (\code{model$r}, polychoric when the model is), \eqn{N} the number of cases (with missing data, the harmonic mean of the pairwise numbers of cases) and \eqn{q_{ij}} the partial correlations, are
#' \deqn{\chi^2 = -\left(N - 1 - \frac{2p + 5}{6}\right) \log |R|, \quad df = \frac{p(p - 1)}{2}, \quad MSA = \frac{\sum_{i \ne j} r_{ij}^2}{\sum_{i \ne j} r_{ij}^2 + \sum_{i \ne j} q_{ij}^2}}
#' The model chi square uses the maximum likelihood fitting function \eqn{F} for any extraction method, with \eqn{\hat{R}} the reproduced correlation matrix with ones in its diagonal:
#' \deqn{\chi^2 = \left(N - 1 - \frac{2p + 5}{6} - \frac{2k}{3}\right) F, \quad F = \mathrm{tr}(\hat{R}^{-1} R) - \log |\hat{R}^{-1} R| - p, \quad df = \frac{p(p - 1)}{2} - pk + \frac{k(k - 1)}{2}}
#' psych computes the fit indices from the model chi square \eqn{\chi^2} with \eqn{df} degrees of freedom, the chi square \eqn{\chi^2_0} of the null model with \eqn{df_0 = p(p - 1) / 2}, and the empirical chi square \eqn{\chi^2_e = N \sum_{i < j} r^{*2}_{ij}}:
#' \deqn{RMSEA = \sqrt{\max\left(\frac{\chi^2}{df N} - \frac{1}{N - 1}, 0\right)}, \quad CFI = \frac{\max(\chi^2_0 - df_0, 0) - \max(\chi^2 - df, 0)}{\max(\chi^2_0 - df_0, 0)}}
#' \deqn{RMS = \sqrt{\frac{2 \sum_{i < j} r^{*2}_{ij}}{p(p - 1)}}, \quad CRMS = \sqrt{\frac{\sum_{i < j} r^{*2}_{ij}}{df}}}
#' \deqn{BIC = \chi^2 - df \log N, \quad SABIC = \chi^2 - df \log \frac{N + 2}{24}, \quad EBIC = \chi^2_e - df \log N, \quad ESABIC = \chi^2_e - df \log \frac{N + 2}{24}}
#' \deqn{fit = 1 - \frac{\sum_{i, j} r^{*2}_{ij}}{\sum_{i, j} r^2_{ij}}, \quad fit.off = 1 - \frac{\sum_{i \ne j} r^{*2}_{ij}}{\sum_{i \ne j} r^2_{ij}}}
#' With missing data, psych weights each squared residual by its number of pairwise observations in \eqn{\chi^2_e}, and uses the harmonic mean of the pairwise counts for \eqn{N} in RMS, CRMS, EBIC and ESABIC; the model chi square, RMSEA, TLI, CFI, BIC and SABIC use the number of rows.
#' The factor score adequacy uses the multiple R square of the factor scores with each factor, \eqn{R^2}, giving their correlation \eqn{\rho = \sqrt{R^2}} and the minimum correlation between two equally valid sets of scores, \eqn{\rho_{min} = 2R^2 - 1} (Guttman, 1955).
#' The sample size sheet gives \eqn{N / p}, the cases per item, and the mean communality, which says more about the sample a solution needs (MacCallum et al., 1999).
#' When the sample size is unknown, as for a correlation matrix without \code{n.obs}, the item checks use .40 as the salient loading cut unless \code{cut} is given.
#' The parallel analysis, the item checks and the reliability of each factor are explained on the help pages of \code{\link{compute_parallel_analysis}}, \code{\link{compute_item_checks}} and \code{\link{compute_factor_reliability}}.
#' @note Orthogonal=varimax, Oblique=oblimin \cr
#' Correlations above .8 between items suggest multicollinearity.
#' @importFrom psych cortest.bartlett KMO isCorrelation
#' @importFrom stats complete.cases
#' @importFrom stats cor
#' @importFrom plyr rbind.fill
#' @importFrom grDevices dev.cur pdf dev.off dev.set
#' @importFrom openxlsx createWorkbook saveWorkbook
#' @keywords EFA
#' @export
#' @examples
#' model <- psych::fa(
#'   mtcars,
#'   nfactors = 2,
#'   rotate = "oblimin",
#'   fm = "minres",
#'   oblique.scores = TRUE
#' )
#' efa <- report_efa(
#'   model = model,
#'   df = mtcars,
#'   file = file.path(tempdir(), "efa")
#' )
#' efa$item_checks
#' model <- psych::fa(mtcars, nfactors = 2, rotate = "varimax", fm = "ml")
#' efa <- report_efa(model = model, df = mtcars)
#' efa$plots$plot_loadings_pattern
report_efa <- function(model, df, file = NULL, w = 10, h = 5, cut = 0, base_size = 10, scores = FALSE) {
  # help comments of the Excel sheets: on the column headers (comment) or on the first cell (title)
  comment <- list(
    r = list(
      type = paste(
        "observed correlations: the correlation matrix the model analyzed (Pearson, unless the call in the call sheet sets cor)",
        "reproduced correlations: correlations implied by the factor model; the diagonal holds the communalities",
        "residual correlations: observed minus reproduced correlations; the diagonal holds the uniquenesses. Small residuals mean the model reproduces the data well",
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
      n = "number of cases (rows) the model was fitted to; the model chi square, RMSEA, TLI, CFI, BIC and SABIC use it. With missing data, the empirical chi square weights each residual by its number of pairwise observations, and RMS, CRMS, EBIC and ESABIC use the harmonic mean of the pairwise counts",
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
      fit = "how well the model reproduces the correlation matrix, diagonal included: 1 - SUM residual^2 / SUM r^2. The diagonal residuals are the uniquenesses, so fit stays below 1 even for a perfect model: fit.off is the better guide",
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
        "SS loadings: the variance the factor explains: the sum of its squared loadings with uncorrelated factors, the sum of pattern times structure loadings with correlated factors",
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
      critical_loading = "smallest loading that is significant at alpha = .05 with power .80 for this sample size (Hair et al., 2010). The table starts at 50 cases: for fewer, the reports use .75 as a floor, and the loading needed is higher"
    ),
    determinant = list(
      determinant = "determinant of the correlation matrix the model analyzed (observed in the r sheet). It should be above 0.00001: lower values indicate multicollinearity, and calculations on such a matrix are unstable",
      above_critical = "TRUE when the determinant is above 0.00001"
    ),
    bartlett_test = list(
      "x_squared[bartlett]" = "chi square of Bartlett's test of sphericity: -(N - 1 - (2p + 5) / 6) * log(determinant), with p items and N cases (with missing data, the harmonic mean of the pairwise numbers of cases)",
      "df[bartlett]" = "degrees of freedom of Bartlett's test: p(p - 1) / 2",
      "p[bartlett]" = "p value of Bartlett's test, which tests whether the correlation matrix is an identity matrix, that is, whether the items are uncorrelated. A significant result (p < .05) shows only that the correlations are not all zero; with large samples even trivial correlations are significant, so judge with the KMO too"
    ),
    msa = list(
      Overall_MSA = "Kaiser-Meyer-Olkin measure of sampling adequacy of all items: SUM r^2 / (SUM r^2 + SUM partial r^2). Below .5 unacceptable, .5 to .6 miserable, .6 to .7 mediocre, .7 to .8 middling, .8 to .9 meritorious, .9 and above marvelous (Kaiser, 1974)",
      MSA = "measure of sampling adequacy of each item, from its own correlations. Items below .5 are candidates for removal",
      Kaiser_1974 = "Kaiser's (1974) label for the MSA of each item: below .5 Unacceptable, .5 to .6 Miserable, .6 to .7 Mediocre, .7 to .8 Middling, .8 to .9 Meritorious, .9 and above Marvelous. A value on a boundary gets the higher label"
    ),
    communalities = list(
      complexity = "Hofmann's index of complexity for each item: (SUM a_i^2)^2 / SUM a_i^4, where a_i is the pattern loading on factor i. It is 1 when the item loads on one factor only and grows with the number of factors it loads on (Hofmann, 1978)",
      communality = "communality estimates for each item: the share of its variance explained by the common factors. With uncorrelated factors this is the sum of the item's squared loadings; with correlated factors it is the sum of pattern times structure loadings",
      communalities = "minimum rank factor analysis (fm = minrank) only: the total common variance of each item, which can exceed the communality. For other methods psych puts other numbers here (for pa, one value repeated): read communality",
      uniquenesses = "uniqueness of each item: the share of its variance that the common factors do not explain, 1 - communality"
    ),
    eigenvalues = list(
      number = "number of the component or factor",
      e.values = "eigenvalues of the correlation matrix the model analyzed (observed in the r sheet): the variance that each principal component explains. Kaiser's criterion keeps the components above 1, Jolliffe's those above 0.7",
      proportion = "share of the total variance that each principal component explains: e.values / SUM e.values, where SUM e.values is the number of items",
      cumulative = "share of the total variance that the first principal components explain together",
      values = "eigenvalues of the common factor solution: the eigenvalues of the correlation matrix with the communalities in its diagonal, so they describe only the variance the items share (not in principal component models)"
    ),
    sample_size = list(
      n = "number of cases (rows) the model was fitted to; empty when the model was fitted to a correlation matrix without n.obs",
      complete_cases = "cases with no missing value on any item; empty when df is a correlation matrix",
      harmonic_n = "harmonic mean of the pairwise numbers of cases (the n sheet); it equals n when no data are missing",
      items = "number of items, p",
      factors = "number of factors, k",
      n_per_item = "cases per item, n / p. Rules of thumb ask for 5 to 10 or more, but the sample a solution needs depends more on the communalities and on how many items load on each factor (MacCallum et al., 1999)",
      missing_percent = "percentage of missing values in the data",
      mean_communality = "mean communality of the items. With communalities all above .6, samples below 100 can be enough; around .5, 100 to 200 cases; lower communalities with few items per factor can need more than 500 cases (MacCallum et al., 1999)"
    ),
    reliability = list(
      factor = "factor",
      items = "number of items assigned to the factor: those whose largest absolute pattern loading is on it and reaches the salient loading cut of the item checks sheet",
      alpha = "standardized Cronbach's alpha of the items, with items that load negatively reversed: k / (k - 1) * (1 - k / SUM R), with R the correlations of the items. Empty with fewer than 2 items; .70 or more is usually acceptable for research (Nunnally & Bernstein, 1994). From polychoric correlations it is ordinal alpha",
      omega = "omega of the items: (SUM |loading|)^2 / SUM R, the share of the variance of their sum due to this factor alone, from the pattern loadings of the model. It is not McDonald's omega total: with correlated factors or cross-loadings, part of the shared variance comes through the other factors, so it can fall below alpha. Values below .70 are flagged red, as for alpha",
      item_names = "the items assigned to the factor"
    ),
    score_adequacy = list(
      factor = "factor",
      correlation = "correlation of the factor scores with the factor: the square root of r2. Scores substitute well for the factor when it is .90 or more (Gorsuch, 1983)",
      r2 = "multiple R square of the factor scores with the factor: the share of the factor's variance the scores capture",
      minimum_correlation = "minimum correlation between two sets of equally valid factor scores, 2 * r2 - 1. Below 0, two equally valid sets of scores could correlate negatively and rank people in opposite orders: the factor is poorly determined (Guttman, 1955)",
      adequate = "TRUE when the correlation is .90 or more"
    ),
    call = list(
      call = "the call that fitted the model",
      fm = "factoring method, such as minres, ml or pa (principal components for psych::principal)",
      rotation = "rotation of the factors: orthogonal ones, such as varimax, keep the factors uncorrelated; oblique ones, such as oblimin and promax, let them correlate",
      factors = "number of factors",
      scores = "method of the factor scores (psych's scores argument)",
      correlation = "correlation type: cor (Pearson), spearman, kendall, poly (polychoric), tet (tetrachoric) or mixed"
    )
  )
  title <- list(
    n = "number of pairwise complete observations for each pair of items",
    weights = paste0("factor score weights that turn the standardized items into factor score estimates (psych's ", if (is.null(model$method)) "principal components" else model$method, " method; with oblique.scores = TRUE they come from the pattern loadings instead of the structure loadings)"),
    scores = "factor score estimates of each case",
    residual_pairs = "item pairs whose absolute residual correlation is above 0.05 (counted in the sheet residual stats), largest first",
    factor_correlations = "correlations between the factors (Phi) after the oblique rotation. Read the pattern loadings with them: the higher the correlations, the more the pattern and structure loadings differ. Correlations below .32 (less than 10% shared variance) suggest that an orthogonal rotation would do (Tabachnick & Fidell, 2013); correlations above .85 suggest that two factors may not be distinct (Kline, 2016)"
  )
  instruction_kaiser <- "Eigenvalues: the variance that each principal component explains. Kaiser's criterion keeps the components above 1; it is accurate for fewer than 30 variables with communalities above .7, or when the sample size exceeds 250 and the average communality is above .6"
  instruction_residuals <- "The histogram of the residuals (plot_residual_histogram) may show outliers or a bad model fit, and items that may have to be removed"
  instruction_loadings <- "Pattern loadings: the unique effect of each factor on the item, with the other factors held constant (regression weights). Use them to assign items to factors.\nStructure loadings: the correlation between each item and each factor (pattern loadings multiplied by the factor correlations).\nBoth come after rotation. With uncorrelated factors (e.g. varimax) they are identical."
  instruction_communalities <- "h2: communality, the proportion of common variance within a variable: the share of its variance that the common factors explain"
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
  # a correlation matrix in df has no cases: then only the model's n.obs gives the sample size
  is_correlation <- psych::isCorrelation(df)
  n <- if (is.null(model$n.obs)) NA else model$n.obs
  if (is.na(n) && !is_correlation) {
    n <- nrow(df)
  }
  # the harmonic mean of the pairwise numbers of cases: the number of cases when no data are missing
  n_bartlett <- if (is.null(model$nh) || is.na(model$nh)) n else model$nh
  # the tests describe the matrix the model analyzed, such as a polychoric one
  correlationmatrix <- as.matrix(model$r)
  bartlett <- psych::cortest.bartlett(correlationmatrix, n = n_bartlett)
  determinant_test <- data.frame(determinant = det(correlationmatrix), above_critical = det(correlationmatrix) > 0.00001)
  kmo <- psych::KMO(correlationmatrix)
  kmo_test <- data.frame(Overall_MSA = kmo$MSA, MSA = kmo$MSAi)
  kmo_test$Kaiser_1974 <- as.character(cut(kmo_test$MSA,
    breaks = c(-Inf, .5, .6, .7, .8, .9, Inf),
    labels = c("Unacceptable", "Miserable", "Mediocre", "Middling", "Meritorious", "Marvelous"),
    right = FALSE
  ))

  bartlett_test <- data.frame("x_squared[bartlett]" = bartlett$chisq, "df[bartlett]" = bartlett$df, "p[bartlett]" = bartlett$p.value, check.names = FALSE)
  ##########################################################################################
  # principal() models and correlation matrices without n.obs lack some indices: they get NA
  replace_null <- function(x) if (is.null(x)) NA else x
  rmsea <- if (is.null(model$RMSEA)) c(RMSEA = NA, lower = NA, upper = NA, confidence = NA) else model$RMSEA
  fit_index <- data.frame(
    n = replace_null(model$n.obs),
    "x_squared[model]" = replace_null(model$STATISTIC),
    "df[model]" = replace_null(model$dof),
    "p[model]" = replace_null(model$PVAL),
    t(rmsea),
    RMS = replace_null(model$rms),
    CRMS = replace_null(model$crms),
    TLI = replace_null(model$TLI),
    CFI = replace_null(model$CFI),
    BIC = replace_null(model$BIC),
    SABIC = replace_null(model$SABIC),
    EBIC = replace_null(model$EBIC),
    ESABIC = replace_null(model$ESABIC),
    fit = replace_null(model$fit),
    fit.off = replace_null(model$fit.off),
    check.names = FALSE
  )
  user_cut <- !is.null(cut) && cut > 0
  salient_cut <- if (user_cut) cut else compute_critical_loading(n = n)
  if (is.na(salient_cut)) {
    # without a sample size there is no critical loading: a common rule of thumb instead
    salient_cut <- .4
  }
  checks <- compute_item_checks(model = model, cut = salient_cut)
  title$item_checks <- paste0(
    "checks of each item, from the pattern loadings; flagged cells are red. Salient loading cut: ", salient_cut,
    if (user_cut) {
      " (the cut argument)"
    } else if (is.na(n)) {
      " (the sample size is unknown, so a common rule of thumb)"
    } else if (n < 50) {
      paste0(" (N = ", n, " is below the 50 cases where the table of Hair et al., 2010, starts: their .75, as a floor; the loading needed is higher)")
    } else {
      paste0(" (the critical loading of Hair et al., 2010, for N = ", n, ")")
    }
  )
  reliability <- compute_factor_reliability(model = model, cut = salient_cut)
  score_adequacy <- NULL
  if (!is.null(model$R2)) {
    score_adequacy <- data.frame(
      factor = colnames(unclass(model$loadings)),
      correlation = sqrt(model$R2),
      r2 = model$R2,
      minimum_correlation = 2 * model$R2 - 1,
      adequate = sqrt(model$R2) >= .9,
      row.names = NULL
    )
  }
  sample_size <- data.frame(
    n = n,
    complete_cases = if (is_correlation) NA else sum(stats::complete.cases(df)),
    harmonic_n = n_bartlett,
    items = ncol(correlationmatrix),
    factors = model$factors,
    n_per_item = n / ncol(correlationmatrix),
    missing_percent = if (is_correlation) NA else 100 * mean(is.na(df)),
    mean_communality = mean(model$communality)
  )

  plot <- list()
  parallel_analysis <- NULL
  filename <- paste0(file, ".xlsx")
  if (length(model$values) > 0) {
    # parallel<-psych::fa.parallel(df,n.obs=NULL,fm="minres",fa="both",main="Parallel Analysis Scree Plots",n.iter=20,error.bars=TRUE,se.bars=TRUE,SMC=FALSE,ylabel=NULL,show.legend=TRUE,sim=TRUE,quant=.95,cor="cor",use="pairwise")
    if (is.na(n)) {
      warning("no parallel analysis: the sample size is unknown; fit the model with n.obs", call. = FALSE)
    } else {
      parallel_analysis <- tryCatch(
        compute_parallel_analysis(model = model, n_obs = n),
        error = function(e) {
          warning("parallel analysis failed: ", conditionMessage(e), call. = FALSE)
          return(NULL)
        }
      )
    }
    plot[["plot_scree"]] <- plot_scree(correlation = model$r, base_size = base_size, title = "")
    if (!is.null(parallel_analysis)) {
      title$parallel_analysis <- paste0(
        "parallel analysis (Horn, 1965) suggests ", parallel_analysis$factors, " factors and ", parallel_analysis$components,
        " components: keep those whose eigenvalue in the data is above the one in random data. ",
        "With large samples it tends to suggest more factors, so read it with the scree plot, the fit indices and how interpretable the factors are. ",
        "The random data change from run to run: call set.seed() before report_efa() to repeat the results"
      )
      plot[["plot_parallel_analysis"]] <- plot_parallel_analysis(parallel_analysis = parallel_analysis, base_size = base_size)
    }
    loadings_structure <- plot_loadings(model = model, matrix_type = "structure", base_size = base_size, print_plot = FALSE)
    loadings_pattern <- plot_loadings(model = model, matrix_type = "pattern", base_size = base_size, print_plot = FALSE)
    plot[["plot_loadings_structure"]] <- loadings_structure$correlation_loadings
    plot[["plot_barplot_structure"]] <- loadings_structure$plot_barplot
    plot[["plot_loadings_pattern"]] <- loadings_pattern$correlation_loadings
    plot[["plot_barplot_pattern"]] <- loadings_pattern$plot_barplot
  }
  # plot_histogram prints its plot: let it print on a null device, then go back to the device in use
  device <- grDevices::dev.cur()
  grDevices::pdf(NULL)
  plot[["plot_residual_histogram"]] <- plot_histogram(df = data.frame(data = model$residual[upper.tri(model$residual)])$data, bins = 30, title = "Histogram of residuals", base_size = base_size)[[1]]
  grDevices::dev.off()
  if (device > 1) {
    grDevices::dev.set(device)
  }
  # the plots go to the pdf file only; they are returned in plots
  report_pdf(plotlist = plot, file = file, w = w, h = h, print_plot = FALSE)

  residual_stats <- compute_residual_stats(model = model)

  model_communality <- data.frame(complexity = model$complexity, communality = model$communality)
  if (identical(model$fm, "minrank")) {
    # psych's communalities are the total common variance only for minimum rank factor analysis
    model_communality$communalities <- model$communalities
  }
  model_communality$uniquenesses <- model$uniquenesses
  # principal() keeps the eigenvalues of the correlation matrix in values and has no e.values
  e_values <- if (is.null(model$e.values)) model$values else model$e.values
  eigenvalues <- data.frame(
    number = seq_along(e_values),
    e.values = e_values,
    proportion = e_values / sum(e_values),
    cumulative = cumsum(e_values) / sum(e_values)
  )
  if (!is.null(model$e.values)) {
    eigenvalues$values <- model$values
  }

  correlations <- rbind(
    # principal() keeps no reproduced matrix: it is the observed minus the residual correlations
    data.frame(type = "reproduced correlations", if (is.null(model$model)) model$r - model$residual else model$model),
    data.frame(type = "observed correlations", model$r),
    data.frame(type = "residual correlations", model$residual)
  )
  loadings <- plyr::rbind.fill(
    model_loadings(model = model, cut = cut, matrix_type = "all"),
    # data.frame(type="Phi",model$Phi),
    data.frame(type = "variance accounted", row.names(model$Vaccounted), model$Vaccounted)
  )
  model_call <- data.frame(
    call = call_to_string(model = model),
    fm = if (is.null(model$fm)) "principal components" else model$fm,
    rotation = if (is.null(model$rotation)) "none" else model$rotation,
    factors = model$factors,
    scores = if (is.null(model$method)) NA else model$method,
    correlation = if (is.null(model$Call$cor)) "cor" else as.character(model$Call$cor)
  )

  result <- list(
    correlations = correlations, npobs = model$np.obs, residual_stats = residual_stats, residual_pairs = checks$residual_pairs,
    determinant_test = determinant_test, bartlett_test = bartlett_test, kmo_test = kmo_test, fit_index = fit_index, item_checks = checks$items,
    communalities = model_communality, eigenvalues = eigenvalues, sample_size = sample_size, reliability = reliability,
    score_adequacy = score_adequacy, call = model_call, plots = plot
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
    # values from -1 to 1 run from green (-1) through white (0) to purple (1), so strong negative
    # correlations and loadings stand out as much as strong positive ones; rows and cols are Excel's
    color_diverging <- function(sheet, rows, cols) {
      openxlsx::conditionalFormatting(wb, sheet = sheet, cols = cols, rows = rows, style = c("#AEC895", "#FFFFFF", "#AF95C8"), rule = c(-1, 0, 1), type = "colourScale")
    }
    excel_matrix(df = correlations, workbook = wb, sheet = "r", comment = comment$r, conditional_formatting = FALSE, numFmt = "#0.00")
    color_diverging(sheet = "r", rows = seq_len(nrow(correlations)) + 1, cols = which(names(correlations) != "type") + 1)
    # principal() models and correlation matrices have no pairwise numbers of cases
    if (!is.null(model$np.obs)) {
      excel_matrix(df = model$np.obs, workbook = wb, sheet = "n", title = title$n, conditional_formatting = TRUE, numFmt = "#0.00")
    }
    excel_matrix(df = sample_size, workbook = wb, sheet = "sample size", comment = comment$sample_size, conditional_formatting = FALSE)
    excel_matrix(df = residual_stats, workbook = wb, sheet = "residual stats", title = instruction_residuals, comment = comment$residual_stats, conditional_formatting = FALSE)
    excel_critical_value(df = checks$residual_pairs, workbook = wb, sheet = "residual pairs", title = title$residual_pairs, comment = comment$residual_pairs, critical = list(residual = c(">0.1", "<-0.1")))
    excel_critical_value(df = fit_index, workbook = wb, sheet = "fit_index", comment = comment$fit_index)

    if (length(model$values) > 0) {
      if (!is.null(parallel_analysis)) {
        excel_matrix(df = parallel_analysis$eigenvalues, workbook = wb, sheet = "parallel analysis", title = title$parallel_analysis, comment = comment$parallel_analysis)
      }
      excel_matrix(df = loadings, workbook = wb, sheet = "loadings", title = instruction_loadings, comment = comment$loadings, conditional_formatting = FALSE)
      # the loadings rows only: the variance accounted rows below them are not loadings
      color_diverging(sheet = "loadings", rows = which(!is.na(loadings$Matrix)) + 1, cols = which(names(loadings) %in% colnames(model$loadings)) + 1)
      if (!is.null(model$Phi)) {
        excel_matrix(df = model$Phi, workbook = wb, sheet = "factor correlations", title = title$factor_correlations)
        color_diverging(sheet = "factor correlations", rows = seq_len(nrow(model$Phi)) + 1, cols = seq_len(ncol(model$Phi)) + 1)
      }
      # "<>FALSE" rather than "=TRUE": openxlsx puts the cell before a rule only when the rule starts without a capital letter
      excel_critical_value(df = checks$items, workbook = wb, sheet = "item checks", title = title$item_checks, comment = comment$item_checks, critical = list(cross_loading = "<>FALSE", no_salient_loading = "<>FALSE", heywood = "<>FALSE"))
      excel_critical_value(df = reliability, workbook = wb, sheet = "reliability", comment = comment$reliability, critical = list(alpha = "<0.7", omega = "<0.7"))
      if (!is.null(score_adequacy)) {
        excel_critical_value(df = score_adequacy, workbook = wb, sheet = "score adequacy", comment = comment$score_adequacy, critical = list(minimum_correlation = "<0", adequate = "<>TRUE"))
      }
      excel_matrix(df = instruction_loading_critical_values, workbook = wb, sheet = "loading critical values", comment = comment$loading_critical_values, conditional_formatting = FALSE)
      excel_matrix(df = model$weights, workbook = wb, sheet = "weights", title = title$weights, conditional_formatting = FALSE)
    }

    excel_critical_value(df = determinant_test, workbook = wb, sheet = "determinant", comment = comment$determinant)
    excel_critical_value(df = bartlett_test, workbook = wb, sheet = "bartlett test", comment = comment$bartlett_test)
    excel_critical_value(df = kmo_test, workbook = wb, sheet = "msa", comment = comment$msa)

    excel_matrix(df = model_communality, workbook = wb, sheet = "communalities", title = instruction_communalities, comment = comment$communalities, conditional_formatting = FALSE)
    excel_matrix(df = eigenvalues, workbook = wb, sheet = "eigenvalues", title = instruction_kaiser, comment = comment$eigenvalues, conditional_formatting = FALSE)
    if (scores && !is.null(model$scores)) {
      excel_matrix(df = model$scores, workbook = wb, sheet = "scores", title = title$scores, conditional_formatting = FALSE)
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
