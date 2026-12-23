# Run a battery of normality tests

Runs seven normality tests on each numeric column of `df`.

## Usage

``` r
report_normality_tests(df, file = NULL)
```

## Arguments

- df:

  data frame or numeric vector

- file:

  output filename, without extension, of a `.log` and an `.xlsx` file;
  `NULL` writes no file

## Value

invisible `NULL`; the results are printed, and written to the files when
`file` is given

## Details

The tests are Shapiro-Wilk, Anderson-Darling, Cramér-von Mises,
Shapiro-Francia, Jarque-Bera (the robust version of Gel and Gastwirth,
2008), Lilliefors, and Pearson chi-squared. All of them test the
composite null hypothesis that the data come from some normal
distribution, with the mean and SD estimated from the data. Lilliefors
is the Kolmogorov-Smirnov test for this case: its statistic is the
Kolmogorov-Smirnov statistic \$\$D = \sup_x \|F_n(x) - \Phi((x -
\bar{x}) / s)\|\$\$ but its p value allows for \\\bar{x}\\ and \\s\\
being estimated. The plain Kolmogorov-Smirnov p value assumes a fully
specified normal distribution and is far too large when the mean and SD
come from the same data, so it is not reported. Each column is
z-standardized before testing. Columns with fewer than 8 or more than
4999 non-missing observations are skipped with a console message.
Results are printed to the console; when `file` is supplied they are
also written to a `.log` file and a color-coded `.xlsx` file with
significant p-values (\\p \le 0.05\\) highlighted.

## Examples

``` r
file <- file.path(tempdir(), "normality_tests")
vector <- generate_missing(df = rnorm(50), missing = 10)
df <- generate_missing(df = mtcars[, 1:2], missing = 10)
report_normality_tests(df = df)
#> [1] "##################################################"
#> [1] "NORMALITY TESTS"
#> [1] "##################################################"
#> [1] "Significant values indicate deviation from normality,p values depend on sample size"
#> [1] "#########################"
#>    variable  n statistic df            p                                         method alternative n.classes
#> 1       mpg 22   0.94351 NA 0.2336273805                    Shapiro-Wilk normality test          NA        NA
#> 2       mpg 22   0.44630 NA 0.2559992288                Anderson-Darling normality test          NA        NA
#> 3       mpg 22   0.07085 NA 0.2597518367                Cramer-von Mises normality test          NA        NA
#> 4       mpg 22   0.95197 NA 0.2938563796                 Shapiro-Francia normality test          NA        NA
#> 5       mpg 22   1.17648  2 0.5553028005                        Robust Jarque Bera Test          NA        NA
#> 6       mpg 22   0.14383 NA 0.2776302746 Lilliefors (Kolmogorov-Smirnov) normality test          NA        NA
#> 7       mpg 22   5.36364  4 0.2519785081              Pearson chi-square normality test          NA         7
#> 8       cyl 22   0.73970 NA 0.0000654667                    Shapiro-Wilk normality test          NA        NA
#> 9       cyl 22   2.37833 NA 0.0000030613                Anderson-Darling normality test          NA        NA
#> 10      cyl 22   0.34675 NA 0.0000812074                Cramer-von Mises normality test          NA        NA
#> 11      cyl 22   0.76570 NA 0.0003442400                 Shapiro-Francia normality test          NA        NA
#> 12      cyl 22   1.79943  2 0.4066847330                        Robust Jarque Bera Test          NA        NA
#> 13      cyl 22   0.29271 NA 0.0000316411 Lilliefors (Kolmogorov-Smirnov) normality test          NA        NA
#> 14      cyl 22  35.27273  4 0.0000004083              Pearson chi-square normality test          NA         7
#>                                                                                                            instruction
#> 1                                                      Shapiro-Wilk Composite null hypothesis: any normal distribution
#> 2                                                  Anderson-Darling Composite null hypothesis: any normal distribution
#> 3                                                  Cramer-von-Mises Composite null hypothesis: any normal distribution
#> 4                                                   Shapiro-Francia Composite null hypothesis: any normal distribution
#> 5                                                       Jarque-Bera Composite null hypothesis: any normal distribution
#> 6        Lilliefors (Kolmogorov-Smirnov with estimated mean and SD) Composite null hypothesis: any normal distribution
#> 7  Pearson X2 Tests weaker null hypothesis: any distribution with the same probabilities for the given class intervals
#> 8                                                      Shapiro-Wilk Composite null hypothesis: any normal distribution
#> 9                                                  Anderson-Darling Composite null hypothesis: any normal distribution
#> 10                                                 Cramer-von-Mises Composite null hypothesis: any normal distribution
#> 11                                                  Shapiro-Francia Composite null hypothesis: any normal distribution
#> 12                                                      Jarque-Bera Composite null hypothesis: any normal distribution
#> 13       Lilliefors (Kolmogorov-Smirnov with estimated mean and SD) Composite null hypothesis: any normal distribution
#> 14 Pearson X2 Tests weaker null hypothesis: any distribution with the same probabilities for the given class intervals
report_normality_tests(df = vector, file = file)
#> [1] "##################################################"
#> [1] "NORMALITY TESTS"
#> [1] "##################################################"
#> [1] "Significant values indicate deviation from normality,p values depend on sample size"
#> [1] "#########################"
#>   variable  n statistic df      p                                         method alternative n.classes
#> 1       df 40   0.97618 NA 0.5503                    Shapiro-Wilk normality test          NA        NA
#> 2       df 40   0.37883 NA 0.3898                Anderson-Darling normality test          NA        NA
#> 3       df 40   0.06275 NA 0.3399                Cramer-von Mises normality test          NA        NA
#> 4       df 40   0.97759 NA 0.5134                 Shapiro-Francia normality test          NA        NA
#> 5       df 40   1.00849  2 0.6040                        Robust Jarque Bera Test          NA        NA
#> 6       df 40   0.11583 NA 0.1935 Lilliefors (Kolmogorov-Smirnov) normality test          NA        NA
#> 7       df 40   8.15000  6 0.2273              Pearson chi-square normality test          NA         9
#>                                                                                                           instruction
#> 1                                                     Shapiro-Wilk Composite null hypothesis: any normal distribution
#> 2                                                 Anderson-Darling Composite null hypothesis: any normal distribution
#> 3                                                 Cramer-von-Mises Composite null hypothesis: any normal distribution
#> 4                                                  Shapiro-Francia Composite null hypothesis: any normal distribution
#> 5                                                      Jarque-Bera Composite null hypothesis: any normal distribution
#> 6       Lilliefors (Kolmogorov-Smirnov with estimated mean and SD) Composite null hypothesis: any normal distribution
#> 7 Pearson X2 Tests weaker null hypothesis: any distribution with the same probabilities for the given class intervals
```
