# Difficile Data

This data set contains fictional information about the impact of
different doses of Viagra on libido: the example of one-way ANOVA in
Field, Miles and Field (2012).

## Usage

``` r
df_difficile
```

## Format

A data frame with 15 rows and 3 variables:

- person:

  Unique identifier for each person

- dose:

  Dose received (1=placebo, 2=low dose, 3=high dose)

- libido:

  Libido level of the person

## Source

Field, A., Miles, J., & Field, Z. (2012). *Discovering statistics using
R*. Sage. Chapter 10, file Viagra.dat. Andy Field also publishes these
values under GPL-3, as `puppies` in his R package discovr
(<https://github.com/profandyfield/discovr>). rwf downloaded them from
Corey Bryant's [Data-sets
repository](https://github.com/Corey-Bryant/Data-sets) (researchpy).
License: GPL-3 (discovr).

## Examples

``` r
data(df_difficile)
head(df_difficile)
#>   person dose libido
#> 1      1    1      3
#> 2      2    1      2
#> 3      3    1      1
#> 4      4    1      1
#> 5      5    1      4
#> 6      6    2      5
```
