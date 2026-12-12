# Decompose datetime objects to dataframe columns

Splits dates and times into columns for the year, month, day, hour,
minute and second, and with `extended=TRUE` adds the quarter, month
name, Julian day, weekday and part of the day.

## Usage

``` r
decompose_datetime(
  x,
  format = "",
  origin = "1970-01-01",
  tz = "GMT",
  extended = FALSE,
  breaks = c(-1, 5, 13, 16, 20, 23),
  ...
)
```

## Arguments

- x:

  datetime object

- format:

  date time format

- origin:

  Starting date. The default is the unix time origin "1970-01-01"

- tz:

  Timezone

- extended:

  if TRUE it will display additional day time categories\
  WEEKDAY MONTH JULIAN QUARTER DAY_PERIOD

- breaks:

  Numeric vector Breaks define hour of day for classifying into\
  "Night", "Morning", "Noon", "Afternoon", "Evening".\
  This argument is used if extended=TRUE

- ...:

  arguments passed to as.POSIXct

## Value

data frame with YEAR, MONTH_NUMERIC and DAY_NUMERIC, HOUR, MINUTE and
SECOND when the input has a time, FULL_DATE and, with a time, FULL_TIME;
with `extended=TRUE`, QUARTER, MONTH, JULIAN, WEEKDAY and DAY_PERIOD
come first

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
#>   QUARTER   MONTH     JULIAN  WEEKDAY DAY_PERIOD YEAR MONTH_NUMERIC DAY_NUMERIC  FULL_DATE
#> 1      Q1 January 20468 days Thursday       <NA> 2026            01          15 2026-01-15
decompose_datetime(x = d2, extended = TRUE)
#>   QUARTER   MONTH       JULIAN  WEEKDAY DAY_PERIOD YEAR MONTH_NUMERIC DAY_NUMERIC HOUR MINUTE SECOND  FULL_DATE FULL_TIME
#> 1      Q1 January 20468.6 days Thursday       Noon 2026            01          15   14     30     00 2026-01-15     14:30
decompose_datetime(x = "01/15/1900", format = "%m/%e/%Y")
#>   YEAR MONTH_NUMERIC DAY_NUMERIC  FULL_DATE
#> 1 1900            01          15 1900-01-15
decompose_datetime(x = "01/15/1900", format = "%m/%e/%Y", extended = TRUE)
#>   QUARTER   MONTH      JULIAN WEEKDAY DAY_PERIOD YEAR MONTH_NUMERIC DAY_NUMERIC  FULL_DATE
#> 1      Q1 January -25553 days  Monday       <NA> 1900            01          15 1900-01-15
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
