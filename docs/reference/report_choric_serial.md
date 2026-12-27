# Report polychoric tetrachoric polyserial biserial correlation

Computes tetrachoric, polychoric, polyserial or biserial correlations,
plots them, and writes them to PDF and Excel files when `file` is given.

## Usage

``` r
report_choric_serial(
  x,
  y = NULL,
  file = NULL,
  w = 10,
  h = 10,
  type = "tetrachoric",
  ...
)
```

## Arguments

- x:

  the input, in one of four forms:  
  a) a data frame or matrix of dichotomous data (e.g., the lsat6 from
  the bock data set) or discrete numerical (i.e., not too many levels,
  e.g., the big 5 data set, bfi) for polychoric, or continuous for the
  case of biserial and polyserial  
  b) a 2 x 2 table of cell counts or cell frequencies (for tetrachoric)
  or an n x m table of cell counts (for both tetrachoric and
  polychoric)  
  c) a vector with elements corresponding to the four cell frequencies
  (for tetrachoric)  
  d) a vector with elements of the two marginal frequencies (row and
  column) and the comorbidity (for tetrachoric)  

- y:

  matrix or dataframe of discrete scores, used only by polyserial
  (ordered categories, not too many) and biserial (dichotomous)

- file:

  output filename

- w:

  width of pdf file

- h:

  height of pdf file

- type:

  "tetrachoric" "polychoric" "polyserial" "biserial"

- ...:

  arguments passed to the psych function that `type` selects:
  [`psych::tetrachoric()`](https://rdrr.io/pkg/psych/man/tetrachor.html),
  [`psych::polychoric()`](https://rdrr.io/pkg/psych/man/tetrachor.html),
  [`psych::polyserial()`](https://rdrr.io/pkg/psych/man/tetrachor.html)
  or [`psych::biserial()`](https://rdrr.io/pkg/psych/man/tetrachor.html)

## Value

for tetrachoric and polychoric, the result of
[`psych::tetrachoric`](https://rdrr.io/pkg/psych/man/tetrachor.html) or
[`psych::polychoric`](https://rdrr.io/pkg/psych/man/tetrachor.html) (a
list with `rho`, `tau` and others); for polyserial and biserial, a data
frame of correlations

## Examples

``` r
report_choric_serial(
  x = generate_data(min = 0, max = 1, type = "uniform"),
  type = "tetrachoric", file = file.path(tempdir(), "tetrachoric")
)
#> For i = 4 j = 3  A cell entry of 0 was replaced with correct =  0.5.  Check your data!
#> Warning: Matrix was not positive definite, smoothing was done
#> 

#> Call: psych::tetrachoric(x = x)
#> tetrachoric correlation 
#>    X1    X2    X3    X4    X5   
#> X1  1.00                        
#> X2  0.71  1.00                  
#> X3  0.03  0.55  1.00            
#> X4  0.00  0.59  0.76  1.00      
#> X5  0.31 -0.31 -0.17 -0.54  1.00
#> 
#>  with tau of 
#>    X1    X2    X3    X4    X5 
#>  0.00  0.00 -0.25  0.25 -0.52 
report_choric_serial(
  x = generate_data(nrows = 100, min = 1, max = 5, type = "uniform"),
  type = "polychoric"
)

#> Call: psych::polychoric(x = x)
#> Polychoric correlations 
#>    X1    X2    X3    X4    X5   
#> X1  1.00                        
#> X2  0.14  1.00                  
#> X3  0.06 -0.20  1.00            
#> X4 -0.17  0.02 -0.25  1.00      
#> X5  0.04 -0.02  0.14 -0.02  1.00
#> 
#>  with tau of 
#>        1      2    3    4
#> X1 -0.95 -0.332 0.20 0.71
#> X2 -0.92 -0.440 0.18 0.88
#> X3 -0.71 -0.025 0.52 0.99
#> X4 -0.92 -0.228 0.31 0.95
#> X5 -0.95 -0.228 0.28 0.92
report_choric_serial(
  x = mtcars[, c("mpg", "hp", "wt")], y = mtcars[, c("cyl", "gear", "carb")],
  type = "polyserial", file = file.path(tempdir(), "polyserial")
)

#>          mpg      hp      wt
#> cyl  -0.9829  0.9602  0.9026
#> gear  0.5473 -0.1432 -0.6647
#> carb -0.6004  0.8171  0.4660
report_choric_serial(
  x = mtcars[, c("mpg", "hp", "wt")], y = mtcars[, c("am", "vs")],
  type = "biserial", file = file.path(tempdir(), "biserial")
)
#> 

#>       mpg      hp      wt
#> am 0.7476 -0.3031 -0.8630
#> vs 0.8228 -0.8960 -0.6876
```
