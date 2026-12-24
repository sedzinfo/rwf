##########################################################################################
# ETHEN LIU ACKNOWLEDGMENT
##########################################################################################
# plot_roc_info and compute_cm_info in this file are adapted from ROCInfo and
# ConfusionMatrixInfo by Ethen Liu, in unbalanced/unbalanced_code/unbalanced_functions.R of
# https://github.com/ethen8181/machine-learning
# that code is licensed under the MIT license below, whose notice this file keeps, and this
# file is distributed under GPL (>= 3) like rwf
# modified by Dimitrios Zacharatos 2023-2026 renamed restyled and documented
#
# MIT License
#
# Copyright (c) 2018 Ethen Liu
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in all
# copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
# SOFTWARE.
##########################################################################################
# ROC CURVE AND CONFUSION MATRIX
##########################################################################################
#' @title Plot ROC curve with cost-optimal cutoff
#' @description Plots the ROC curve and the total cost at each cutoff of a binary classifier, and finds the cutoff with the lowest total cost.
#' @param data data frame or data.table with the predicted scores and the observed outcomes
#' @param predict name of the column of predicted probabilities or scores, usually 0 to 1
#' @param actual name of the column of observed outcomes, 0 for negative and 1 for positive
#' @param cost.fp cost of each false positive
#' @param cost.fn cost of each false negative
#' @param base_size base font size of the plots
#' @param title text added after "ROC" and "Cost" in the titles of the plots
#' @return list of the ROC and cost plots side by side (\code{plot}), the cutoff with the lowest total cost (\code{cutoff}), the total cost at that cutoff (\code{totalcost}), the area under the ROC curve (\code{auc}), and the true positive rate (\code{sensitivity}) and true negative rate (\code{specificity}) at that cutoff
#' @importFrom ROCR prediction performance
#' @importFrom ggplot2 ggplot aes geom_line geom_point geom_abline geom_hline geom_vline
#' @importFrom ggplot2 scale_color_gradientn scale_x_reverse scale_y_continuous labs theme_bw
#' @importFrom ggplot2 theme coord_fixed
#' @importFrom ggpubr ggarrange
#' @importFrom scales comma
#' @importFrom stats complete.cases
#' @keywords functions
#' @export
#' @details
#' A threshold \eqn{t} classifies the scores \eqn{\ge t} as positive. With \eqn{TP}, \eqn{FN},
#' \eqn{FP} and \eqn{TN} the true positives, false negatives, false positives and true negatives
#' at \eqn{t}:
#' \deqn{TPR = \frac{TP}{TP + FN}, \quad FPR = \frac{FP}{FP + TN}, \quad FNR = 1 - TPR}
#' \code{sensitivity} is the \eqn{TPR} and \code{specificity} is
#' \eqn{1 - FPR = \frac{TN}{FP + TN}} at the cutoff.
#'
#' Total cost at each threshold is computed as:
#' \deqn{cost = FPR \times N_{neg} \times cost_{fp} + FNR \times N_{pos} \times cost_{fn}}
#' where \eqn{N_{neg}} and \eqn{N_{pos}} are the number of negative and positive
#' instances respectively.  The threshold that minimizes this expression is
#' returned as \code{cutoff}.
#'
#' The area under the ROC curve (AUC) is the probability that a positive gets a higher score
#' than a negative, ties counting half. With the scores \eqn{s_i} of the \eqn{n_1} positives
#' and \eqn{s_j} of the \eqn{n_0} negatives:
#' \deqn{AUC = \frac{1}{n_1 n_0} \sum_{i=1}^{n_1} \sum_{j=1}^{n_0} \psi(s_i, s_j)}
#' where \eqn{\psi(a, b)} is 1 when \eqn{a > b}, 1/2 when \eqn{a = b} and 0 when \eqn{a < b}.
#'
#' Points on both curves are colored on a green → orange → red → black gradient
#' according to their normalized cost, making high-cost regions immediately
#' visible.
#'
#' The ROC plot shows sensitivity against specificity, with specificity running from 1 to 0, as
#' in \code{plot_roc()}. The dashed lines mark the cutoff on both plots. The cost plot leaves out
#' the cutoff \code{Inf}, at which every score is classified negative; it can still be the
#' returned \code{cutoff}. Rows where \code{predict} is missing or infinite, or \code{actual} is
#' missing, are left out, and Observations in the caption counts the others.
#'
#' Adapted from \code{ROCInfo()} by Ethen Liu,
#' \url{https://github.com/ethen8181/machine-learning}, MIT license.
#' @examples
#' # Fit a logistic regression on the built-in admission dataset,
#' # then evaluate the classifier with equal fp/fn costs.
#' data(df_admission, package = "rwf")
#' model <- glm(formula = admit ~ gre + gpa + rank, family = binomial, data = df_admission)
#' df_admission$score <- predict(object = model, type = "response")
#'
#' result <- plot_roc_info(
#'   data = df_admission,
#'   predict = "score",
#'   actual = "admit",
#'   cost.fp = 1,
#'   cost.fn = 1
#' )
#'
#' result$plot
#' cat("Optimal cutoff :", round(x = result$cutoff, digits = 3), "\n")
#' cat("AUC            :", round(x = result$auc, digits = 3), "\n")
#' cat("Sensitivity    :", round(x = result$sensitivity, digits = 3), "\n")
#' cat("Specificity    :", round(x = result$specificity, digits = 3), "\n")
#'
#' # False negatives cost twice as much as false positives
#' result2 <- plot_roc_info(
#'   data = df_admission,
#'   predict = "score",
#'   actual = "admit",
#'   cost.fp = 1,
#'   cost.fn = 2
#' )
#' cat(
#'   "Cutoff shifts to:", round(x = result2$cutoff, digits = 3),
#'   "(lower threshold catches more positives)\n"
#' )
plot_roc_info <- function(data, predict, actual, cost.fp, cost.fn, base_size = 10, title = "") {
  fpr <- tpr <- cutoff <- cost <- NULL
  predicted <- data[[predict]]
  observed <- data[[actual]]
  complete <- stats::complete.cases(predicted, observed) & !is.infinite(predicted)
  predicted <- predicted[complete]
  observed <- observed[complete]
  classes <- unique(observed)
  if (length(classes) != 2) {
    stop("actual needs two classes in the rows with a score and an outcome, not ", length(classes))
  }
  roc_prediction <- ROCR::prediction(predicted, observed)
  roc_performance <- ROCR::performance(roc_prediction, "tpr", "fpr")
  roc_data <- data.frame(
    cutoff = roc_prediction@cutoffs[[1]],
    fpr = roc_performance@x.values[[1]],
    tpr = roc_performance@y.values[[1]]
  )
  roc_data$cost <- roc_data$fpr * cost.fp * sum(observed == 0) +
    (1 - roc_data$tpr) * cost.fn * sum(observed == 1)
  best <- roc_data[which.min(roc_data$cost), ]
  auc <- ROCR::performance(roc_prediction, "auc")@y.values[[1]]
  cost_colors <- c("green", "orange", "red", "black")
  cost_limits <- range(roc_data$cost)
  cost_data <- roc_data[is.finite(roc_data$cutoff), ]
  roc_plot <- ggplot2::ggplot(roc_data, ggplot2::aes(x = 1 - fpr, y = tpr)) +
    ggplot2::geom_line(alpha = 0.5) +
    ggplot2::geom_point(ggplot2::aes(color = cost), size = 1) +
    ggplot2::geom_abline(intercept = 1, slope = 1) +
    ggplot2::geom_hline(yintercept = best$tpr, linetype = "dashed", color = "gray25") +
    ggplot2::geom_vline(xintercept = 1 - best$fpr, linetype = "dashed", color = "gray25") +
    ggplot2::scale_x_reverse() +
    ggplot2::scale_color_gradientn(colors = cost_colors, limits = cost_limits, guide = "none") +
    ggplot2::labs(
      title = paste("ROC", title),
      x = "Specificity",
      y = "Sensitivity",
      caption = paste0(
        "Observations:", length(observed),
        "\nAUC:", round(auc * 100, 2), "%",
        "\nSensitivity:", round(best$tpr * 100, 2), "%",
        "\nSpecificity:", round((1 - best$fpr) * 100, 2), "%"
      )
    ) +
    ggplot2::theme_bw(base_size = base_size) +
    ggplot2::coord_fixed()
  cost_plot <- ggplot2::ggplot(cost_data, ggplot2::aes(x = cutoff, y = cost)) +
    ggplot2::geom_line(alpha = 0.5) +
    ggplot2::geom_point(ggplot2::aes(color = cost), size = 4, alpha = 0.5) +
    ggplot2::geom_vline(xintercept = best$cutoff, linetype = "dashed", color = "gray25") +
    ggplot2::scale_color_gradientn(colors = cost_colors, limits = cost_limits, guide = "none") +
    ggplot2::scale_y_continuous(labels = scales::comma) +
    ggplot2::labs(
      title = paste("Cost", title),
      x = "Cutoff",
      y = "Total Cost",
      caption = paste0(
        "Cutoff:", round(best$cutoff, 2),
        "\nTotal cost:", round(best$cost, 2),
        "\nFalse positive cost:", cost.fp,
        "\nFalse negative cost:", cost.fn
      )
    ) +
    ggplot2::theme_bw(base_size = base_size) +
    ggplot2::theme(aspect.ratio = 1)
  plot <- ggpubr::ggarrange(plotlist = list(roc_plot, cost_plot), ncol = 2)
  result <- list(
    plot = plot,
    cutoff = best$cutoff,
    totalcost = best$cost,
    auc = auc,
    sensitivity = best$tpr,
    specificity = 1 - best$fpr
  )
  return(result)
}

##########################################################################################
# CONFUSION MATRIX
##########################################################################################
#' @title Classify and plot predictions at a cutoff
#' @description Classifies the observations as true or false positives or negatives at a cutoff, and plots their scores by observed class.
#' @param data data frame or data.table with the predicted scores and the observed outcomes
#' @param predict name of the column of predicted probabilities or scores
#' @param actual name of the column of observed outcomes, 0 for negative and 1 for positive
#' @param cutoff decision threshold: scores at or above it are classified as positive, usually the \code{cutoff} of \code{\link{plot_roc_info}}
#' @param base_size base font size of the plot
#' @param title text added after "Confusion Matrix" in the title of the plot
#' @return list of the classified observations (\code{data}), a data.table with the columns \code{actual}, \code{predict} and \code{type} (TP, FP, TN or FN), and the plot (\code{plot})
#' @importFrom data.table data.table
#' @importFrom ggplot2 ggplot aes geom_violin geom_point position_jitter geom_hline
#' @importFrom ggplot2 scale_color_discrete guides guide_legend labs theme_bw
#' @importFrom stats complete.cases relevel
#' @keywords functions
#' @export
#' @details
#' With the cutoff \eqn{t}, an observation with score \eqn{s_i} and actual outcome \eqn{y_i} is
#' a true positive when \eqn{s_i \ge t} and \eqn{y_i = 1}, a false positive when
#' \eqn{s_i \ge t} and \eqn{y_i = 0}, a false negative when \eqn{s_i < t} and \eqn{y_i = 1},
#' and a true negative when \eqn{s_i < t} and \eqn{y_i = 0}.
#'
#' The \code{actual} column is releveled so that \code{1} (positive class)
#' appears first — matching the conventional top-left position of a two-by-two
#' confusion matrix.
#'
#' The horizontal dashed line marks the decision threshold.  Points above the
#' line are predicted positive; points below are predicted negative.  Color
#' shows the type of each point, and each type keeps its color at any cutoff.
#'
#' The points are jittered sideways only, so their height is their score, and the jitter is the
#' same at each call. Rows where \code{predict} or \code{actual} is missing are left out, and
#' Observations in the caption counts the others.
#'
#' Adapted from \code{ConfusionMatrixInfo()} by Ethen Liu,
#' \url{https://github.com/ethen8181/machine-learning}, MIT license.
#' @examples
#' # Continued from plot_roc_info example
#' data(df_admission, package = "rwf")
#' model <- glm(formula = admit ~ gre + gpa + rank, family = binomial, data = df_admission)
#' df_admission$score <- predict(object = model, type = "response")
#'
#' # Use the cost-optimal cutoff from plot_roc_info
#' roc_result <- plot_roc_info(
#'   data = df_admission,
#'   predict = "score",
#'   actual = "admit",
#'   cost.fp = 1,
#'   cost.fn = 1
#' )
#'
#' cm <- compute_cm_info(
#'   data = df_admission,
#'   predict = "score",
#'   actual = "admit",
#'   cutoff = roc_result$cutoff
#' )
#'
#' cm$plot
#'
#' # Tabulate the four categories
#' table(cm$data$type)
#'
#' # Try a different cutoff and compare
#' cm_strict <- compute_cm_info(
#'   data = df_admission,
#'   predict = "score",
#'   actual = "admit",
#'   cutoff = 0.7
#' )
#' cm_strict$plot
compute_cm_info <- function(data, predict, actual, cutoff, base_size = 10, title = "") {
  type <- NULL
  predicted <- data[[predict]]
  observed <- data[[actual]]
  if (is.null(predicted) || !any(observed == 1, na.rm = TRUE)) {
    stop(
      "data needs the column ", predict, " with the scores and the column ", actual,
      " with 1 for the positive class"
    )
  }
  complete <- stats::complete.cases(predicted, observed)
  predicted <- predicted[complete]
  observed <- stats::relevel(as.factor(observed), "1")[complete]
  classification <- ifelse(
    predicted >= cutoff,
    ifelse(observed == "1", "TP", "FP"),
    ifelse(observed == "1", "FN", "TN")
  )
  cm_data <- data.table::data.table(
    actual = observed,
    predict = predicted,
    type = as.factor(classification)
  )
  plot <- ggplot2::ggplot(cm_data, ggplot2::aes(x = actual, y = predict, color = type)) +
    ggplot2::geom_violin(fill = "gray90", color = NA) +
    ggplot2::geom_point(shape = 1, position = ggplot2::position_jitter(height = 0, seed = 1)) +
    ggplot2::geom_hline(yintercept = cutoff, linetype = "dashed", color = "gray25") +
    ggplot2::scale_color_discrete(
      limits = c("FN", "FP", "TN", "TP"),
      breaks = c("TP", "FN", "FP", "TN")
    ) +
    ggplot2::guides(color = ggplot2::guide_legend(nrow = 2)) +
    ggplot2::labs(
      title = paste("Confusion Matrix", title),
      x = "Observed",
      y = "Predicted Score",
      color = "Type",
      caption = paste0("Observations:", nrow(cm_data), "\nCutoff:", round(cutoff, 2))
    ) +
    ggplot2::theme_bw(base_size = base_size)
  result <- list(data = cm_data, plot = plot)
  return(result)
}
