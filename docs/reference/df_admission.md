# Admission Data

This data set contains hypothetical information about graduate
admission, including GRE scores, GPA, and the ranking of the
undergraduate institution. The UCLA Statistical Consulting Group made it
up for its example of logistic regression.

## Usage

``` r
df_admission
```

## Format

A data frame with 400 rows and 4 variables:

- admit:

  Binary variable indicating admission (0=No, 1=Yes)

- gre:

  GRE (Graduate Record Examination) score

- gpa:

  Grade Point Average

- rank:

  Ranking of the undergraduate institution (1=highest, 4=lowest)

## Source

UCLA Statistical Consulting Group, Logit Regression: R Data Analysis
Examples, file binary.csv,
<https://stats.oarc.ucla.edu/r/dae/logit-regression/>. rwf downloaded it
from Corey Bryant's [Data-sets
repository](https://github.com/Corey-Bryant/Data-sets) (researchpy).
License: none; UCLA allows copying and redistribution for nonprofit
purposes, with credit.

## Examples

``` r
data(df_admission)
head(df_admission)
#>   admit gre  gpa rank
#> 1     0 380 3.61    3
#> 2     1 660 3.67    3
#> 3     1 800 4.00    1
#> 4     1 640 3.19    4
#> 5     0 520 2.93    4
#> 6     1 760 3.00    2
```
