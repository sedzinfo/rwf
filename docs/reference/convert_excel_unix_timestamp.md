# Convert UNIX EXCEL timestamp

Converts a timestamp between Excel dates and Unix time, in both
directions.

## Usage

``` r
convert_excel_unix_timestamp(timestamp)
```

## Arguments

- timestamp:

  unix or excel timestamp

## Value

list with `unix_timestamp`, the input read as an Excel date (days since
1899-12-30) and given in seconds since 1970-01-01, and
`excel_timestamp`, the input read as seconds since 1970-01-01 and given
in days since 1904-01-01 (Excel's 1904 date system)

## Examples

``` r
convert_excel_unix_timestamp(1)
#> $unix_timestamp
#> [1] -2209075200
#> 
#> $excel_timestamp
#> [1] 24107
#> 
```
