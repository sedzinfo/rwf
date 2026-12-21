# Plot eigenvalues as a scree plot

Plots the eigenvalues of the correlation matrix, with lines at 1 (Kaiser
criterion) and 0.7 (Jolliffe criterion).

## Usage

``` r
plot_scree(
  df,
  base_size = 15,
  title = "",
  color = c("#5F2C91", "#5E912C"),
  correlation = NULL
)
```

## Arguments

- df:

  dataframe; not needed when `correlation` is given

- base_size:

  base font size

- title:

  text added to the plot title

- color:

  two colors: the eigenvalues and the Kaiser line, then the Jolliffe
  line

- correlation:

  correlation matrix to use instead of the Pearson correlations of `df`,
  such as `model$r` of a psych model

## Value

ggplot object

## Details

The number of factors each criterion suggests is the number of
eigenvalues \\\lambda_j\\ of the correlation matrix above its line:
\$\$k\_{Kaiser} = \sum_j \[\lambda_j \> 1\], \quad k\_{Jolliffe} =
\sum_j \[\lambda_j \> 0.7\]\$\$

## Examples

``` r
plot_scree(df = mtcars, title = "", base_size = 15)

plot_scree(correlation = stats::cor(mtcars, method = "spearman"), title = "(Spearman)")
```
