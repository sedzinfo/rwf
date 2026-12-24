# Report EFA model

Reports a psych EFA model with its plots, loadings, residuals,
Bartlett's test, determinant and KMO, and writes them to PDF and Excel
files when `file` is given.

## Usage

``` r
report_efa(
  model,
  df,
  file = NULL,
  w = 10,
  h = 5,
  cut = 0,
  base_size = 10,
  scores = FALSE
)
```

## Arguments

- model:

  psych EFA model

- df:

  dataframe

- file:

  output filename

- w:

  width of pdf file

- h:

  height of pdf file

- cut:

  cut point for loadings: smaller loadings are left blank in the
  loadings sheet and are not salient in the item checks; when 0, all
  loadings are shown, and when 0 or NULL the item checks use the
  critical loading for the sample size (Hair et al., 2010)

- base_size:

  base font size

- scores:

  if TRUE it will output factor scores in excel file

## Value

list of tables: `correlations`, `npobs`, `residual_stats`,
`residual_pairs`, `determinant_test`, `bartlett_test`, `kmo_test`,
`fit_index`, `item_checks`, `communalities`, `eigenvalues`,
`sample_size`, `reliability`, `score_adequacy` (NULL when the model has
no factor score R square), `call` with the model settings, and `plots`
(the plots of the PDF file, which are not printed); also `loadings`,
`factor_correlations` (oblique rotations), `parallel_analysis`,
`instruction_loading_critical_values` and `weights` when the model has
eigenvalues, and `scores` when `scores=TRUE`

## Details

Every sheet of the Excel file has help comments: on the column headers,
or on the first cell when the columns are items or factors. With \\p\\
items, \\k\\ factors, \\N\\ cases, observed correlations \\r\_{ij}\\,
residual correlations \\r^\*\_{ij}\\, loadings \\a\_{ik}\\ and
communalities \\h^2_i\\, the item statistics are \$\$complexity_i =
\frac{(\sum_k a\_{ik}^2)^2}{\sum_k a\_{ik}^4}, \quad u_i = 1 - h^2_i\$\$
Bartlett's test of sphericity and the Kaiser-Meyer-Olkin measure of
sampling adequacy, with \\R\\ the correlation matrix the model analyzed
(`model$r`, polychoric when the model is), \\N\\ the number of cases
(with missing data, the harmonic mean of the pairwise numbers of cases)
and \\q\_{ij}\\ the partial correlations, are \$\$\chi^2 = -\left(N -
1 - \frac{2p + 5}{6}\right) \log \|R\|, \quad df = \frac{p(p - 1)}{2},
\quad MSA = \frac{\sum\_{i \ne j} r\_{ij}^2}{\sum\_{i \ne j} r\_{ij}^2 +
\sum\_{i \ne j} q\_{ij}^2}\$\$ The model chi square uses the maximum
likelihood fitting function \\F\\ for any extraction method, with
\\\hat{R}\\ the reproduced correlation matrix with ones in its diagonal:
\$\$\chi^2 = \left(N - 1 - \frac{2p + 5}{6} - \frac{2k}{3}\right) F,
\quad F = \mathrm{tr}(\hat{R}^{-1} R) - \log \|\hat{R}^{-1} R\| - p,
\quad df = \frac{p(p - 1)}{2} - pk + \frac{k(k - 1)}{2}\$\$ psych
computes the fit indices from the model chi square \\\chi^2\\ with
\\df\\ degrees of freedom, the chi square \\\chi^2_0\\ of the null model
with \\df_0 = p(p - 1) / 2\\, and the empirical chi square \\\chi^2_e =
N \sum\_{i \< j} r^{\*2}\_{ij}\\: \$\$RMSEA =
\sqrt{\max\left(\frac{\chi^2}{df N} - \frac{1}{N - 1}, 0\right)}, \quad
CFI = \frac{\max(\chi^2_0 - df_0, 0) - \max(\chi^2 - df,
0)}{\max(\chi^2_0 - df_0, 0)}\$\$ \$\$RMS = \sqrt{\frac{2 \sum\_{i \< j}
r^{\*2}\_{ij}}{p(p - 1)}}, \quad CRMS = \sqrt{\frac{\sum\_{i \< j}
r^{\*2}\_{ij}}{df}}\$\$ \$\$BIC = \chi^2 - df \log N, \quad SABIC =
\chi^2 - df \log \frac{N + 2}{24}, \quad EBIC = \chi^2_e - df \log N,
\quad ESABIC = \chi^2_e - df \log \frac{N + 2}{24}\$\$ \$\$fit = 1 -
\frac{\sum\_{i, j} r^{\*2}\_{ij}}{\sum\_{i, j} r^2\_{ij}}, \quad fit.off
= 1 - \frac{\sum\_{i \ne j} r^{\*2}\_{ij}}{\sum\_{i \ne j}
r^2\_{ij}}\$\$ With missing data, psych weights each squared residual by
its number of pairwise observations in \\\chi^2_e\\, and uses the
harmonic mean of the pairwise counts for \\N\\ in RMS, CRMS, EBIC and
ESABIC; the model chi square, RMSEA, TLI, CFI, BIC and SABIC use the
number of rows. The factor score adequacy uses the multiple R square of
the factor scores with each factor, \\R^2\\, giving their correlation
\\\rho = \sqrt{R^2}\\ and the minimum correlation between two equally
valid sets of scores, \\\rho\_{min} = 2R^2 - 1\\ (Guttman, 1955). The
sample size sheet gives \\N / p\\, the cases per item, and the mean
communality, which says more about the sample a solution needs
(MacCallum et al., 1999). When the sample size is unknown, as for a
correlation matrix without `n.obs`, the item checks use .40 as the
salient loading cut unless `cut` is given. The parallel analysis, the
item checks and the reliability of each factor are explained on the help
pages of
[`compute_parallel_analysis`](https://sedzinfo.github.io/rwf/reference/compute_parallel_analysis.md),
[`compute_item_checks`](https://sedzinfo.github.io/rwf/reference/compute_item_checks.md)
and
[`compute_factor_reliability`](https://sedzinfo.github.io/rwf/reference/compute_factor_reliability.md).

## Note

Orthogonal=varimax, Oblique=oblimin  
Correlations above .8 between items suggest multicollinearity.

## Examples

``` r
model <- psych::fa(mtcars, nfactors = 2, rotate = "oblimin", fm = "minres", oblique.scores = TRUE)
efa <- report_efa(model = model, df = mtcars, file = file.path(tempdir(), "efa"))
efa$item_checks
#>      primary_factor primary_loading secondary_factor secondary_loading salient_loadings cross_loading no_salient_loading communality heywood largest_residual largest_residual_with
#> mpg             MR2         -0.6075              MR1            0.5444                0         FALSE               TRUE      0.8528   FALSE         -0.07806                  carb
#> cyl             MR2          0.7149              MR1           -0.4800                0         FALSE               TRUE      0.9358   FALSE         -0.04931                  qsec
#> disp            MR1         -0.6027              MR2            0.5802                0         FALSE               TRUE      0.8980   FALSE         -0.05664                  carb
#> hp              MR2          0.8941              MR1           -0.1226                1         FALSE              FALSE      0.8765   FALSE          0.06434                    vs
#> drat            MR1          0.7773              MR2           -0.1701                1         FALSE              FALSE      0.7080   FALSE          0.04183                  carb
#> wt              MR1         -0.6950              MR2            0.4167                0         FALSE               TRUE      0.8207   FALSE          0.10343                  qsec
#> qsec            MR2         -0.9183              MR1           -0.3508                1         FALSE              FALSE      0.7839   FALSE          0.10343                    wt
#> vs              MR2         -0.7983              MR1            0.1223                1         FALSE              FALSE      0.7076   FALSE          0.10180                  qsec
#> am              MR1          0.9323              MR2            0.1335                1         FALSE              FALSE      0.8165   FALSE         -0.04600                  carb
#> gear            MR1          0.9315              MR2            0.2188                1         FALSE              FALSE      0.8001   FALSE          0.10419                  carb
#> carb            MR2          0.8457              MR1            0.2391                1         FALSE              FALSE      0.6579   FALSE          0.10419                  gear
model <- psych::fa(mtcars, nfactors = 2, rotate = "varimax", fm = "ml")
efa <- report_efa(model = model, df = mtcars)
efa$plots$plot_loadings_pattern
```
