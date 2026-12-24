##########################################################################################
# CONVERT EXCEL TIMESTAMP TO UNIX TIMESTAMP
##########################################################################################
#' @title Convert UNIX EXCEL timestamp
#' @description Converts a timestamp between Excel dates and Unix time, in both directions.
#' @param timestamp unix or excel timestamp
#' @return list with \code{unix_timestamp}, the input read as an Excel date (days since 1899-12-30) and given in seconds since 1970-01-01, and \code{excel_timestamp}, the input read as seconds since 1970-01-01 and given in days since 1904-01-01 (Excel's 1904 date system)
#' @keywords timestamp
#' @export
#' @examples
#' convert_excel_unix_timestamp(1)
convert_excel_unix_timestamp <- function(timestamp) {
  unix_timestamp <- (timestamp - 25569) * 86400
  excel_timestamp <- (timestamp / 86400) + 24107
  result <- list(unix_timestamp = unix_timestamp, excel_timestamp = excel_timestamp)
  return(result)
}
##########################################################################################
# DECOMPOSE DATE TIME
##########################################################################################
#' @title Decompose datetime objects to dataframe columns
#' @description Splits dates and times into columns for the year, month, day, hour, minute and second, and with \code{extended = TRUE} adds the quarter, month name, day of the year, weekday and part of the day.
#' @param x datetime object
#' @param format date time format
#' @param origin starting date of numeric input; the default is the Unix time origin "1970-01-01"
#' @param tz time zone in which the parts are given; other date-times are converted to it (default GMT)
#' @param extended if TRUE, adds the columns QUARTER, MONTH, JULIAN, WEEKDAY and DAY_PERIOD
#' @param breaks six break points, in hours, that bound the parts of the day in DAY_PERIOD (Night, Morning, Noon, Afternoon and Evening), used when \code{extended = TRUE}; the default gives Night 0-5, Morning 6-11, Noon 12-13, Afternoon 14-17 and Evening 18-23
#' @param ... arguments passed to as.POSIXct
#' @return data frame with YEAR, MONTH_NUMERIC and DAY_NUMERIC, HOUR, MINUTE and SECOND when the input has a time, FULL_DATE and, with a time, FULL_TIME; with \code{extended = TRUE}, QUARTER, MONTH, JULIAN (the day of the year, "001" to "366"), WEEKDAY and DAY_PERIOD come first
#' @details With \code{extended = TRUE}, hour \eqn{h} gets part of the day \eqn{k} when \eqn{b_k < h \le b_{k+1}}, where \eqn{b_1, \ldots, b_6} are the \code{breaks}, as in \code{cut()}. JULIAN is the day of the year, \code{format(x, "\%j")}, not R's \code{julian()}, which counts days since 1970-01-01.
#' @keywords timestamp
#' @export
#' @examples
#' # a fixed date and time, so that the output is the same on every run
#' # (Sys.Date() and Sys.time() work as well)
#' d1 <- as.Date("2026-01-15")
#' d2 <- as.POSIXct("2026-01-15 14:30:00", tz = "GMT")
#' timestamp1 <- as.numeric(as.POSIXct(d1))
#' timestamp2 <- as.numeric(as.POSIXct(d2))
#' decompose_datetime(x = d1)
#' decompose_datetime(x = d2)
#' decompose_datetime(x = d1, extended = TRUE)
#' decompose_datetime(x = d2, extended = TRUE)
#' decompose_datetime(x = "01/15/1900", format = "%m/%e/%Y")
#' decompose_datetime(x = "01/15/1900", format = "%m/%e/%Y", extended = TRUE)
#' decompose_datetime(x = as.Date(as.POSIXct(10000, origin = "1970-01-01")))
#' decompose_datetime(
#'   x = as.Date(as.POSIXct(timestamp1, origin = "1970-01-01")),
#'   format = "%m/%e/%Y"
#' )
#' decompose_datetime(
#'   x = as.Date(as.POSIXct(timestamp2, origin = "1970-01-01")),
#'   format = "%m/%e/%Y"
#' )
decompose_datetime <- function(x, format = "", origin = "1970-01-01", tz = "GMT", extended = FALSE, breaks = c(-1, 5, 11, 13, 17, 23), ...) {
  column_names <- c("YEAR", "MONTH_NUMERIC", "DAY_NUMERIC", "HOUR", "MINUTE", "SECOND", "MILLISECOND")
  dt <- as.POSIXct(x, format = format, origin = origin, tz = tz, na.rm = TRUE, ...)
  date_data <- str_mgsub(mydata = dt, pattern = c(" ", ":", "/", "-", ".", "."), replacement = ";", fixed = TRUE)
  separators_n <- max(str_count(string = date_data, pattern = ";"), na.rm = TRUE)
  for (i in 1:length(date_data)) {
    if (is.na(date_data[i])) {
      date_data[i] <- gsub(",", " ", toString(rep(";", separators_n + 1)))
    }
  }
  converted_date <- str_split(vector = date_data, split = ";", include_original = FALSE)
  names(converted_date)[1:length(converted_date)] <- column_names[1:length(converted_date)]
  converted_date$FULL_DATE <- paste0(
    converted_date$YEAR, "-",
    str_pad(string = converted_date$MONTH_NUMERIC, width = 2, side = "left", pad = "0"), "-",
    str_pad(string = converted_date$DAY_NUMERIC, width = 2, side = "left", pad = "0")
  )
  if (length(converted_date) > 4) {
    converted_date$FULL_TIME <- paste0(
      str_pad(string = converted_date$HOUR, width = 2, side = "left", pad = "0"), ":",
      str_pad(string = converted_date$MINUTE, width = 2, side = "left", pad = "0")
    )
  }
  converted_date <- data.frame(converted_date, stringsAsFactors = FALSE)
  if (extended) {
    heure <- as.integer(substr(as.character(dt), 12, 13))
    weekday <- weekdays(dt)
    month <- months(dt)
    day_of_year <- format(dt, "%j")
    quarter <- quarters(dt)
    day_period <- as.character(cut(heure, breaks = breaks, labels = c("Night", "Morning", "Noon", "Afternoon", "Evening")))
    converted_date <- data.frame(QUARTER = quarter, MONTH = month, JULIAN = day_of_year, WEEKDAY = weekday, DAY_PERIOD = day_period, converted_date, stringsAsFactors = FALSE, check.names = FALSE)
  }
  return(converted_date)
}
