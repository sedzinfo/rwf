# Split strings into a matrix of pieces

Splits each string at the matches of a pattern into the columns of a
character matrix, as
[`stringr::str_split_fixed()`](https://stringr.tidyverse.org/reference/str_split.html)
does.

## Usage

``` r
str_split_fixed(string, pattern, n)
```

## Arguments

- string:

  character vector, or a vector that
  [`as.character()`](https://rdrr.io/r/base/character.html) turns into
  one, such as numbers or a factor

- pattern:

  regular expression, or a literal string wrapped in
  [`fixed`](https://sedzinfo.github.io/rwf/reference/fixed.md)

- n:

  number of columns; `Inf` gives as many as the string with the most
  pieces needs

## Value

character matrix with one row per element of `string` and `n` columns: a
string with fewer pieces is followed by "", and the last column keeps
the rest of a string with more pieces

## Details

The pieces are those of
[`strsplit()`](https://rdrr.io/r/base/strsplit.html): a match of length
zero at the start of the text, such as a match of the pattern "", splits
off one character. Two things differ from stringr: a missing string
gives a row of "", and with `n = Inf` a match at the end of a string
adds no column.

## Examples

``` r
x <- c("speed.run", "height.jump", "weight.lift.max")
# split "trait.method" labels into two columns: the second keeps the rest
str_split_fixed(string = x, pattern = fixed(pattern = "."), n = 2)
#>      [,1]     [,2]      
#> [1,] "speed"  "run"     
#> [2,] "height" "jump"    
#> [3,] "weight" "lift.max"

# fewer pieces than n: the row is filled with ""
str_split_fixed(string = x, pattern = fixed(pattern = "."), n = 4)
#>      [,1]     [,2]   [,3]  [,4]
#> [1,] "speed"  "run"  ""    ""  
#> [2,] "height" "jump" ""    ""  
#> [3,] "weight" "lift" "max" ""  

# split on a regular expression
str_split_fixed(string = c("a1b", "c2d", "e3f"), pattern = "[0-9]", n = 2)
#>      [,1] [,2]
#> [1,] "a"  "b" 
#> [2,] "c"  "d" 
#> [3,] "e"  "f" 

# as many columns as the longest split needs
str_split_fixed(string = c("A,B,C", "B", "A,C"), pattern = ",", n = Inf)
#>      [,1] [,2] [,3]
#> [1,] "A"  "B"  "C" 
#> [2,] "B"  ""   ""  
#> [3,] "A"  "C"  ""  
```
