##########################################################################################
# CHECK DATAFRAME
##########################################################################################
#' @title Check dataframe
#' @description Summarizes the missing values, types and ranges of every column of a dataframe, and writes them to an Excel file when \code{file} is given.
#' @param df dataframe to inspect, with columns of any type: numeric, integer, character, factor, logical, \code{Date} or \code{POSIXct}
#' @param name_length maximum number of characters shown of the column names and of MIN and MAX, a third of the console width by default
#' @param digits number of decimal places of MEAN, MEDIAN and SD
#' @param nuniques if above 0, adds the columns UNIQUES and LEVELS (see Details); 0 leaves them out, which is faster
#' @param parallel if \code{TRUE}, summarizes the columns in parallel on every available core, which pays off for wide dataframes (over 100 columns) or many rows
#' @param file output filename, without extension; an existing file of that name is replaced
#' @return named list of the whole-dataframe counts (\code{summary}) and the table of the columns (\code{check})
#' @details
#' \code{summary} has one row with the counts of the whole dataframe: COLUMNS,
#' ROWS, TOTAL, EMPTY, null, NAN, na, INF, FIN and FACTOR.
#'
#' \code{check} has one row per column of \code{df}:
#' \describe{
#'   \item{NAMES}{Column name (truncated to \code{name_length}).}
#'   \item{EMPTY}{Count of \code{""} empty strings.}
#'   \item{null}{Count of \code{NULL} values (always 0 for dataframe columns).}
#'   \item{na}{Count of \code{NA} values.}
#'   \item{NOT_NA}{Count of non-\code{NA} values.}
#'   \item{NAN}{Count of \code{NaN} values.}
#'   \item{INF}{Count of \code{Inf} and \code{-Inf} values.}
#'   \item{FIN}{Count of finite values.}
#'   \item{RANGE}{Number of distinct values.}
#'   \item{MEAN}{Arithmetic mean, rounded to \code{digits}. \code{NA} for non-numeric columns.}
#'   \item{MEDIAN}{Median, rounded to \code{digits}. \code{NA} for non-numeric columns.}
#'   \item{SD}{Standard deviation, rounded to \code{digits}. \code{NA} for non-numeric columns.}
#'   \item{MIN}{Minimum value or first label in sorted order.}
#'   \item{MAX}{Maximum value or last label in sorted order.}
#'   \item{MODE}{Storage mode as returned by \code{mode()}.}
#'   \item{TYPE}{Type as returned by \code{typeof()}.}
#'   \item{CLASS}{Class as returned by \code{class()}; several classes are
#'     joined with \code{", "} (e.g. \code{"ordered, factor"}).}
#'   \item{FACTOR}{Logical; \code{TRUE} if the column is a factor.}
#' }
#' With \code{nuniques} above 0, UNIQUES lists the distinct values of each
#' column and LEVELS the levels of each factor. A column with more than
#' \code{nuniques} of them shows their number instead, as \code{"12 Uniques"}
#' or \code{"5 Levels"}. LEVELS is left out when no column is a factor.
#'
#' MEAN, MEDIAN and SD use the observed values \eqn{x_1, \ldots, x_n} of a
#' numeric column, leaving out missing values:
#' \deqn{\bar{x} = \frac{1}{n} \sum_{i = 1}^{n} x_i, \qquad s = \sqrt{\frac{1}{n - 1} \sum_{i = 1}^{n} (x_i - \bar{x})^2}}
#'
#' The columns are summarized with \code{future.apply::future_lapply()}. With
#' \code{parallel = TRUE} it runs on a \code{future::multisession} plan with
#' \code{parallelly::availableCores()} workers, which respects
#' \code{options(mc.cores)}; otherwise on a sequential plan. The caller's plan
#' is restored when the function returns.
#'
#' The Excel file has two sheets: \code{variables} with \code{check} and
#' \code{summary} with \code{summary}.
#' @note MEAN, MEDIAN and SD are \code{NA} for non-numeric columns. MIN and
#'   MAX of columns that are not double come from \code{gtools::mixedsort()}
#'   of their values as text, so \code{"x2"} comes before \code{"x10"}.
#' @importFrom future plan multisession sequential
#' @importFrom future.apply future_lapply future_sapply
#' @importFrom parallelly availableCores
#' @importFrom gtools mixedsort
#' @importFrom plyr rbind.fill
#' @importFrom openxlsx createWorkbook saveWorkbook
#' @importFrom stats median sd na.omit
#' @keywords dataframe diagnostics summary missing-values
#' @export
#' @examples
#' # cdf(df = mtcars, parallel = TRUE)
#' cdf(df = change_data_type(df = mtcars, type = "factor"), nuniques = 3)
#' cdf(
#'   df = data.frame(t(mtcars)),
#'   file = file.path(tempdir(), "mtcars"),
#'   nuniques = 10
#' )
#' cdf(df = mtcars)
#' cdf(df = generate_missing(df = mtcars))
#' cdf(df = infert, nuniques = 10)
#' cdf(df = infert)
#' df <- data.frame(infert,
#'   date = seq(
#'     from = as.Date("2010-1-1"), to = as.Date("2020-1-1"),
#'     length.out = nrow(infert)
#'   )
#' )
#' cdf(df = df)
cdf <- function(df, name_length = (getOption("width") / 3), digits = 2, nuniques = 0, parallel = FALSE, file = NULL) {
  # future_lapply below runs on the plan set here; restore the caller's plan afterwards
  if (parallel) {
    old_plan <- future::plan(future::multisession, gc = TRUE, .cleanup = TRUE, workers = parallelly::availableCores())
  } else {
    old_plan <- future::plan(future::sequential)
  }
  on.exit(future::plan(old_plan), add = TRUE)
  check_df <- future.apply::future_lapply(df, function(y) {
    return(list(
      EMPTY = length(which(as.character(y) == "")),
      null = length(which(is.null(y))),
      na = length(which(is.na(y))),
      NOT_NA = length(which(!is.na(y))),
      NAN = length(which(is.nan(unlist(y)))),
      INF = length(which(is.infinite(unlist(y)))),
      FIN = length(which(is.finite(unlist(y)))),
      RANGE = length(unique(y)),
      MEAN = if (is.numeric(y)) round(mean(y, na.rm = TRUE), digits) else NA,
      MEDIAN = if (is.numeric(y)) round(stats::median(y, na.rm = TRUE), digits) else NA,
      SD = if (is.numeric(y)) round(stats::sd(y, na.rm = TRUE), digits) else NA,
      MIN = if (is.double(y)) min(y, na.rm = TRUE) else gtools::mixedsort(as.character(stats::na.omit(unique(y))))[1],
      MAX = if (is.double(y)) max(y, na.rm = TRUE) else gtools::mixedsort(as.character(stats::na.omit(unique(y))))[length(stats::na.omit(unique(y)))],
      MODE = mode(y),
      TYPE = typeof(y),
      CLASS = toString(class(y)),
      FACTOR = is.factor(y)
    ))
  })
  check_df <- data.frame(NAMES = names(df), do.call(rbind, lapply(check_df, function(x) {
    return(as.data.frame(x, stringsAsFactors = FALSE))
  })), stringsAsFactors = FALSE, check.names = FALSE)
  summary_dataframe <- data.frame(
    COLUMNS = length(df),
    ROWS = nrow(df),
    TOTAL = length(df) * nrow(df),
    EMPTY = sum(as.numeric(check_df$EMPTY), na.rm = TRUE),
    null = sum(as.numeric(check_df$null), na.rm = TRUE),
    NAN = sum(as.numeric(check_df$NAN), na.rm = TRUE),
    na = sum(as.numeric(check_df$na), na.rm = TRUE),
    INF = sum(as.numeric(check_df$INF), na.rm = TRUE),
    FIN = sum(as.numeric(check_df$FIN), na.rm = TRUE),
    FACTOR = sum(future.apply::future_sapply(df, function(y) length(which(is.factor(y))))),
    row.names = NULL,
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
  if (nuniques > 0) {
    uniques <- future.apply::future_lapply(df, unique)
    level <- future.apply::future_lapply(df, levels)
    uniques_df <- levels_df <- data.frame()
    for (i in seq_along(uniques)) {
      if (length(uniques[[i]]) > nuniques) {
        uniques[[i]] <- paste(length(uniques[[i]]), "Uniques")
      }
      if (length(level[[i]]) > nuniques) {
        level[[i]] <- paste(length(level[[i]]), "Levels")
      }
      uniques_df <- plyr::rbind.fill(uniques_df, data.frame(UNIQUES = toString(t(sort(uniques[[i]]))), check.names = FALSE))
      levels_df <- plyr::rbind.fill(levels_df, data.frame(LEVELS = toString(level[[i]]), check.names = FALSE))
    }
    if (all(levels_df$LEVELS == "")) {
      check_df <- data.frame(check_df, uniques_df, check.names = FALSE)
    } else {
      check_df <- data.frame(check_df, uniques_df, levels_df, check.names = FALSE)
    }
  }
  if (!is.null(file)) {
    filename <- paste0(file, ".xlsx")
    if (file.exists(filename)) file.remove(filename)
    wb <- openxlsx::createWorkbook()
    excel_critical_value(df = check_df, workbook = wb, sheet = "variables", numFmt = "#0.00")
    excel_critical_value(df = summary_dataframe, workbook = wb, sheet = "summary", numFmt = "#0.00")
    openxlsx::saveWorkbook(wb = wb, file = filename, overwrite = TRUE)
  }
  check_df$NAMES <- substr(check_df$NAMES, 1, name_length)
  check_df$MIN <- substr(check_df$MIN, 1, name_length)
  check_df$MAX <- substr(check_df$MAX, 1, name_length)

  row.names(check_df) <- NULL
  result <- list(summary = summary_dataframe, check = check_df)
  return(result)
}
##########################################################################################
# CHECK DATAFRAME (OPTIMIZED)
##########################################################################################
#' @title Check dataframe (optimized)
#' @description Summarizes every column of a dataframe as \code{\link{cdf}} does, in one pass over each column, and writes the result to an Excel file when \code{file} is given.
#' @inheritParams cdf
#' @return named list of the whole-dataframe counts (\code{summary}) and the table of the columns (\code{check}), with the fields that \code{\link{cdf}} describes
#' @details
#' A faster equivalent of \code{\link{cdf}}. Produces the same column-level
#' diagnostic summary (except for the cases listed in Note) but computes every
#' statistic, including UNIQUES and LEVELS, in a single pass over each column,
#' builds the result without \code{rbind} calls, and removes the \code{gtools}
#' and \code{plyr} dependencies. Recommended for large dataframes (> 100k rows
#' or > 50 columns).
#'
#' With \code{parallel = TRUE}, the columns are summarized with
#' \code{future.apply::future_lapply()} on a \code{future::multisession} plan
#' with \code{parallelly::availableCores()} workers, which respects
#' \code{options(mc.cores)}, and the caller's plan is restored when the
#' function returns; otherwise with \code{lapply()}.
#' @note MIN and MAX are only reported where the values have a natural order:
#'   numeric columns (double or integer) give the smallest and largest value,
#'   ordered factors the lowest and highest level that occurs, and dates or
#'   date-times the earliest and latest value. Unordered factors, character and
#'   logical columns have no natural order, so their MIN and MAX are \code{NA}
#'   (use \code{nuniques} to list their values instead), as are columns with
#'   only missing values. This differs from \code{\link{cdf}}, which reports
#'   the first and last label in sorted order for non-double columns.
#'
#'   MEAN, MEDIAN and SD are \code{NA} (rather than \code{NaN}) for numeric
#'   columns without any observed value. UNIQUES lists the values in their
#'   natural order (numbers by value, factor levels in level order, dates by
#'   time), leaving out \code{NA} and \code{NaN}; RANGE still counts them.
#'
#' @importFrom future plan multisession
#' @importFrom future.apply future_lapply
#' @importFrom parallelly availableCores
#' @importFrom openxlsx createWorkbook saveWorkbook
#' @importFrom stats median sd
#' @keywords dataframe diagnostics summary missing-values
#' @export
#' @examples
#' # cdff(df = mtcars, parallel = TRUE)
#' cdff(df = change_data_type(df = mtcars, type = "factor"), nuniques = 3)
#' cdff(
#'   df = data.frame(t(mtcars)),
#'   file = file.path(tempdir(), "mtcars"),
#'   nuniques = 10
#' )
#' cdff(df = mtcars)
#' cdff(df = generate_missing(df = mtcars))
#' cdff(df = infert, nuniques = 10)
#' cdff(df = infert)
#' df <- data.frame(infert,
#'   date = seq(
#'     from = as.Date("2010-1-1"), to = as.Date("2020-1-1"),
#'     length.out = nrow(infert)
#'   )
#' )
#' cdff(df = df)
cdff <- function(df, name_length = (getOption("width") / 3), digits = 2, nuniques = 0, parallel = FALSE, file = NULL) {
  # plain lapply unless parallel is requested; restore the caller's future plan afterwards
  if (parallel) {
    old_plan <- future::plan(future::multisession, gc = TRUE, .cleanup = TRUE, workers = parallelly::availableCores())
    on.exit(future::plan(old_plan), add = TRUE)
    apply_fun <- future.apply::future_lapply
  } else {
    apply_fun <- lapply
  }

  # one pass per column: every statistic (and UNIQUES / LEVELS when requested) comes from
  # the same cached vectors, so no column is scanned twice
  check_list <- apply_fun(df, function(y) {
    # --- cache expensive operations ---
    y_na <- is.na(y)
    y_notna <- !y_na
    has_data <- any(y_notna)
    y_unlisted <- unlist(y) # once only
    u <- unique(y) # once only, reused for RANGE and UNIQUES

    is_num <- is.numeric(y)
    is_fin <- is.finite(y_unlisted)

    # MIN / MAX only where values have a natural order: numbers (double or integer)
    # by value, ordered factors by level order, dates by time; unordered factors,
    # text and logicals have no order, so MIN / MAX stay NA
    col_min <- col_max <- NA
    if (has_data) {
      if (is_num) {
        col_min <- min(y, na.rm = TRUE)
        col_max <- max(y, na.rm = TRUE)
      } else if (is.ordered(y) || inherits(y, "Date")) {
        col_min <- as.character(min(y, na.rm = TRUE))
        col_max <- as.character(max(y, na.rm = TRUE))
      } else if (inherits(y, "POSIXt")) {
        # fixed format, otherwise a time at midnight prints as a bare date
        col_min <- format(min(y, na.rm = TRUE), "%Y-%m-%d %H:%M:%S")
        col_max <- format(max(y, na.rm = TRUE), "%Y-%m-%d %H:%M:%S")
      }
    }

    result <- list(
      # only text can be empty; converting numbers to text just to count "" was the slow part
      EMPTY   = if (is.character(y) || is.factor(y)) sum(y == "", na.rm = TRUE) else 0L,
      null    = sum(is.null(y)), # always 0 for df columns; kept for parity
      na      = sum(y_na),
      NOT_NA  = sum(y_notna),
      # only doubles (and complex numbers) can hold NaN
      NAN     = if (is.double(y_unlisted) || is.complex(y_unlisted)) sum(is.nan(y_unlisted)) else 0L,
      # only numbers and dates can be Inf; for them "not finite and not NA" is exactly +-Inf
      # (NaN counts as NA), and reusing is_fin / y_notna avoids another pass over the column
      INF     = if (is_num || inherits(y, c("Date", "POSIXt"))) sum(!is_fin & y_notna) else 0L,
      FIN     = sum(is_fin),
      RANGE   = length(u),
      # NA (not NaN) when a numeric column has no observed values
      MEAN    = if (is_num && has_data) round(mean(y, na.rm = TRUE), digits) else NA,
      MEDIAN  = if (is_num && has_data) round(stats::median(y, na.rm = TRUE), digits) else NA,
      SD      = if (is_num && has_data) round(stats::sd(y, na.rm = TRUE), digits) else NA,
      MIN     = col_min,
      MAX     = col_max,
      MODE    = mode(y),
      TYPE    = typeof(y),
      CLASS   = toString(class(y)),
      FACTOR  = is.factor(y)
    )
    if (nuniques > 0) {
      lv <- levels(y)
      # sort the values themselves, so numbers list as 1, 2, 10 and not as text 1, 10, 2
      result$UNIQUES <- if (length(u) > nuniques) paste(length(u), "Uniques") else toString(if (is.list(u)) sort(as.character(u)) else sort(u))
      result$LEVELS <- if (length(lv) > nuniques) paste(length(lv), "Levels") else toString(lv)
    }
    return(result)
  })

  # build check_df column by column (much faster than rbind of one-row data frames on wide data)
  fields <- if (length(check_list)) names(check_list[[1]]) else character(0)
  check_df <- data.frame(NAMES = names(df), stringsAsFactors = FALSE, check.names = FALSE)
  for (field in fields) {
    check_df[[field]] <- unlist(lapply(check_list, `[[`, field), use.names = FALSE)
  }
  # the LEVELS column is only kept when at least one column is a factor
  if (nuniques > 0 && all(check_df$LEVELS == "")) {
    check_df$LEVELS <- NULL
  }

  # Summary — reuse check_df instead of re-scanning df
  summary_dataframe <- data.frame(
    COLUMNS = length(df),
    ROWS = nrow(df),
    TOTAL = length(df) * nrow(df),
    EMPTY = sum(as.numeric(check_df$EMPTY), na.rm = TRUE),
    null = sum(as.numeric(check_df$null), na.rm = TRUE),
    NAN = sum(as.numeric(check_df$NAN), na.rm = TRUE),
    na = sum(as.numeric(check_df$na), na.rm = TRUE),
    INF = sum(as.numeric(check_df$INF), na.rm = TRUE),
    FIN = sum(as.numeric(check_df$FIN), na.rm = TRUE),
    FACTOR = sum(as.logical(check_df$FACTOR), na.rm = TRUE), # ← reused
    row.names = NULL,
    check.names = FALSE,
    stringsAsFactors = FALSE
  )

  if (!is.null(file)) {
    filename <- paste0(file, ".xlsx")
    if (file.exists(filename)) file.remove(filename)
    wb <- openxlsx::createWorkbook()
    excel_critical_value(df = check_df, workbook = wb, sheet = "variables", numFmt = "#0.00")
    excel_critical_value(df = summary_dataframe, workbook = wb, sheet = "summary", numFmt = "#0.00")
    openxlsx::saveWorkbook(wb = wb, file = filename, overwrite = TRUE)
  }

  check_df$NAMES <- substr(check_df$NAMES, 1, name_length)
  check_df$MIN <- substr(check_df$MIN, 1, name_length)
  check_df$MAX <- substr(check_df$MAX, 1, name_length)

  row.names(check_df) <- NULL
  result <- list(summary = summary_dataframe, check = check_df)
  return(result)
}
