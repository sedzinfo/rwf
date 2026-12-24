# Carbon Dioxide Uptake in Grass Plants

The CO2 data frame has 84 rows and 5 columns of data from an experiment
on the cold tolerance of the grass species Echinochloa crus-galli.

## Usage

``` r
df_co2
```

## Format

A data frame with 84 rows and 5 variables:

- Plant:

  a character vector giving a unique identifier for each plant (Qn1 to
  Qn3, Qc1 to Qc3, Mn1 to Mn3, Mc1 to Mc3; an ordered factor in
  [`datasets::CO2`](https://rdrr.io/r/datasets/zCO2.html)). Used as a
  grouping factor.

- Type:

  a character vector, Quebec or Mississippi, giving the origin of the
  plant

- Treatment:

  a character vector, nonchilled or chilled

- conc:

  a numeric vector of ambient carbon dioxide concentrations (\\\mu\\L/L)

- uptake:

  a numeric vector of carbon dioxide uptake rates (in \\\mu\\mol/m²/sec)

## Source

R's [`datasets::CO2`](https://rdrr.io/r/datasets/zCO2.html), read from a
CSV file, so its factors are character here. License: GPL-2 \| GPL-3
(part of R). Potvin, C., Lechowicz, M. J. and Tardif, S. (1990) “The
statistical analysis of ecophysiological response curves obtained from
experiments involving repeated measures”, Ecology, 71, 1389–1400.
<https://doi.org/10.2307/1938276>. Pinheiro, J. C. and Bates, D. M.
(2000) Mixed-effects Models in S and S-PLUS, Springer.

## Details

Grouped formulas like `uptake ~ conc | Plant` are useful in lattice
graphics and mixed-effect models. The vertical bar (`|`) separates the
grouping variable. This allows modeling or plotting the response
(`uptake`) versus the predictor (`conc`) within each level of `Plant`.

## Examples

``` r
data(df_co2)
head(df_co2)
#>   Plant   Type  Treatment conc uptake
#> 1   Qn1 Quebec nonchilled   95   16.0
#> 2   Qn1 Quebec nonchilled  175   30.4
#> 3   Qn1 Quebec nonchilled  250   34.8
#> 4   Qn1 Quebec nonchilled  350   37.2
#> 5   Qn1 Quebec nonchilled  500   35.3
#> 6   Qn1 Quebec nonchilled  675   39.2
```
