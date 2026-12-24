# Plot a multitrait-multimethod matrix

Plots a multitrait-multimethod (MTMM) matrix, with the alphas of the
scales on the diagonal, their correlations in the other cells and each
cell colored by its type.

## Usage

``` r
plot_mtmm(df, key, method, subject, title = "")
```

## Arguments

- df:

  data frame in long format, with one row per subject and method and the
  item columns of every trait

- key:

  named list of the item columns of each trait, such as
  `list(t1 = c("x1", "x2", "x3"), t2 = c("x4", "x5", "x6"))`

- method:

  name of the column that holds the method of each row

- subject:

  name of the column that identifies the subject, used to align the
  scores of the methods

- title:

  text added to the plot title

## Value

ggplot object with one panel per pair of methods, the traits as rows and
columns, and the type of each cell as its fill

## Details

The matrix is the one of Campbell and Fiske (1959). For each trait and
method, a subject's scale score is the mean of the trait's items,
leaving out missing answers. The diagonal holds Cronbach's alpha of the
items, from
[`compute_raw_alpha`](https://sedzinfo.github.io/rwf/reference/compute_raw_alpha.md),
\$\$\alpha = \frac{k}{k - 1} \left( 1 - \frac{\sum
\mathrm{diag}(\Sigma)}{\sum \Sigma} \right)\$\$ where \\k\\ is the
number of items and \\\Sigma\\ their covariance matrix, from pairwise
complete observations. The other cells hold the Pearson correlations of
the scale scores, each from the pairs without a missing score. Each cell
has one of four types:

- monotrait-monomethod (reliability):

  same trait, same method: Cronbach's alpha

- monotrait-heteromethod (validity):

  same trait, different methods: convergent validity

- heterotrait-monomethod:

  different traits, same method: discriminant validity within a method

- heterotrait-heteromethod:

  different traits, different methods: discriminant validity across
  methods

## References

Campbell, D. T., & Fiske, D. W. (1959). Convergent and discriminant
validation by the multitrait-multimethod matrix. Psychological Bulletin,
56(2), 81-105. [doi:10.1037/h0046016](https://doi.org/10.1037/h0046016)

## Examples

``` r
set.seed(12345)
population_model <- "t1=~x1+.9*x2+.9*x3
                     t2=~x4+.9*x5+.9*x6
                     t3=~x7+.9*x8+.9*x9"
model_data <- lavaan::simulateData(model = population_model, sample.nobs = 1000)
model_data <- model_data[sample(x = 1:1000, size = 1000, replace = TRUE), ]
model_data <- rbind(model_data, model_data, model_data)
model_data$method <- rep(x = c("m1", "m2", "m3"), each = 1000)
model_data$id <- rep(x = 1:1000, times = 3)
key <- list(t1 = paste0("x", 1:3), t2 = paste0("x", 4:6), t3 = paste0("x", 7:9))
plot_mtmm(df = model_data, key = key, method = "method", subject = "id")
```
