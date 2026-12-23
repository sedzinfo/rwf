# Decompose datetime objects to dataframe columns

Splits dates and times into columns for the year, month, day, hour,
minute and second, and with `extended = TRUE` adds the quarter, month
name, day of the year, weekday and part of the day.

## Usage

``` r
decompose_datetime(
  x,
  format = "",
  origin = "1970-01-01",
  tz = "GMT",
  extended = FALSE,
  breaks = c(-1, 5, 11, 13, 17, 23),
  ...
)
```

## Arguments

- x:

  datetime object

- format:

  date time format

- origin:

  starting date of numeric input; the default is the Unix time origin
  "1970-01-01"

- tz:

  time zone in which the parts are given; other date-times are converted
  to it (default GMT)

- extended:

  if TRUE, adds the columns QUARTER, MONTH, JULIAN, WEEKDAY and
  DAY_PERIOD

- breaks:

  six break points, in hours, that bound the parts of the day in
  DAY_PERIOD (Night, Morning, Noon, Afternoon and Evening), used when
  `extended = TRUE`; the default gives Night 0-5, Morning 6-11, Noon
  12-13, Afternoon 14-17 and Evening 18-23

- ...:

  arguments passed to as.POSIXct

## Value

data frame with YEAR, MONTH_NUMERIC and DAY_NUMERIC, HOUR, MINUTE and
SECOND when the input has a time, FULL_DATE and, with a time, FULL_TIME;
with `extended = TRUE`, QUARTER, MONTH, JULIAN (the day of the year,
"001" to "366"), WEEKDAY and DAY_PERIOD come first

## Details

With `extended = TRUE`, hour \\h\\ gets part of the day \\k\\ when \\b_k
\< h \le b\_{k+1}\\, where \\b_1, \ldots, b_6\\ are the `breaks`, as in
[`cut()`](https://rdrr.io/r/base/cut.html). JULIAN is the day of the
year, `format(x, "%j")`, not R's
[`julian()`](https://rdrr.io/r/base/weekday.POSIXt.html), which counts
days since 1970-01-01.

## Examples

``` r
# a fixed date and time, so that the output is the same on every run
# (Sys.Date() and Sys.time() work as well)
d1 <- as.Date("2026-01-15")
d2 <- as.POSIXct("2026-01-15 14:30:00", tz = "GMT")
timestamp1 <- as.numeric(as.POSIXct(d1))
timestamp2 <- as.numeric(as.POSIXct(d2))
decompose_datetime(x = d1)
#>   YEAR MONTH_NUMERIC DAY_NUMERIC  FULL_DATE
#> 1 2026            01          15 2026-01-15
decompose_datetime(x = d2)
#>   YEAR MONTH_NUMERIC DAY_NUMERIC HOUR MINUTE SECOND  FULL_DATE FULL_TIME
#> 1 2026            01          15   14     30     00 2026-01-15     14:30
decompose_datetime(x = d1, extended = TRUE)
#>   QUARTER   MONTH JULIAN  WEEKDAY DAY_PERIOD YEAR MONTH_NUMERIC DAY_NUMERIC  FULL_DATE
#> 1      Q1 January    015 Thursday       <NA> 2026            01          15 2026-01-15
decompose_datetime(x = d2, extended = TRUE)
#>   QUARTER   MONTH JULIAN  WEEKDAY DAY_PERIOD YEAR MONTH_NUMERIC DAY_NUMERIC HOUR MINUTE SECOND  FULL_DATE FULL_TIME
#> 1      Q1 January    015 Thursday  Afternoon 2026            01          15   14     30     00 2026-01-15     14:30
decompose_datetime(x = "01/15/1900", format = "%m/%e/%Y")
#>   YEAR MONTH_NUMERIC DAY_NUMERIC  FULL_DATE
#> 1 1900            01          15 1900-01-15
decompose_datetime(x = "01/15/1900", format = "%m/%e/%Y", extended = TRUE)
#>   QUARTER   MONTH JULIAN WEEKDAY DAY_PERIOD YEAR MONTH_NUMERIC DAY_NUMERIC  FULL_DATE
#> 1      Q1 January    015  Monday       <NA> 1900            01          15 1900-01-15
decompose_datetime(x = as.Date(as.POSIXct(10000, origin = "1970-01-01")))
#>   YEAR MONTH_NUMERIC DAY_NUMERIC  FULL_DATE
#> 1 1970            01          01 1970-01-01
decompose_datetime(
  x = as.Date(as.POSIXct(timestamp1, origin = "1970-01-01")),
  format = "%m/%e/%Y"
)
#>   YEAR MONTH_NUMERIC DAY_NUMERIC  FULL_DATE
#> 1 2026            01          15 2026-01-15
decompose_datetime(
  x = as.Date(as.POSIXct(timestamp2, origin = "1970-01-01")),
  format = "%m/%e/%Y"
)
#>   YEAR MONTH_NUMERIC DAY_NUMERIC  FULL_DATE
#> 1 2026            01          15 2026-01-15
```
