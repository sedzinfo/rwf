# Count the matches of a pattern

Counts the matches of a pattern in each string, as
[`stringr::str_count()`](https://stringr.tidyverse.org/reference/str_count.html)
does.

## Usage

``` r
str_count(string, pattern)
```

## Arguments

- string:

  character vector, or a vector that
  [`as.character()`](https://rdrr.io/r/base/character.html) turns into
  one, such as numbers

- pattern:

  regular expression, or a literal string wrapped in
  [`fixed`](https://sedzinfo.github.io/rwf/reference/fixed.md)

## Value

integer vector the length of `string`, with NA for a missing string

## Details

The matches are those of
[`gregexpr()`](https://rdrr.io/r/base/grep.html), which do not overlap:
"aa" occurs twice in "aaaa".

## Examples

``` r
# count vowels
str_count(string = c("banana", "apple", "cherry"), pattern = "[aeiou]")
#> [1] 3 2 1

# count literal semicolons, as in delimited data
str_count(string = c("a;b;c", "x;y", "z", NA), pattern = fixed(pattern = ";"))
#> [1]  2  1  0 NA

# count digits
str_count(string = c("abc123", "99bottles", "none"), pattern = "[0-9]")
#> [1] 3 2 0
```
