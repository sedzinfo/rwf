# Compute item checks

Flags the items of a psych EFA model that are Heywood cases or that load
on several factors or on none, and lists the item pairs with large
residual correlations.

## Usage

``` r
compute_item_checks(model, cut = NULL, residual_cut = 0.05)
```

## Arguments

- model:

  psych EFA model

- cut:

  smallest absolute pattern loading that counts as salient; if NULL, the
  critical loading of Hair et al. (2010) for the sample size

- residual_cut:

  smallest absolute residual correlation of the pairs listed

## Value

list of the checks of each item (`items`), the item pairs whose absolute
residual correlation is above `residual_cut`, largest first
(`residual_pairs`), and the salient loading cut used (`cut`)

## Details

With pattern loadings \\a\_{ik}\\ of item \\i\\ on factor \\k\\,
communalities \\h^2_i\\, observed correlations \\r\_{ij}\\ and
reproduced correlations \\\hat{r}\_{ij}\\, the checks are
\$\$salient\_{ik} = \|a\_{ik}\| \ge cut, \quad heywood_i = h^2_i \ge
.995, \quad r^\*\_{ij} = r\_{ij} - \hat{r}\_{ij}\$\$ An item cross-loads
when it has two or more salient loadings, and has no salient loading
when none reaches the cut. When `cut` is NULL, it is the critical
loading of Hair et al. (2010) for the largest sample size of their table
that the data reach (.75 below 50 cases; see
[`compute_critical_loading`](https://sedzinfo.github.io/rwf/reference/compute_critical_loading.md)).
The Heywood threshold is .995 because psych keeps uniquenesses at or
above .005 for some extraction methods (ml) and lets communalities pass
1 for others (minres, pa). Absolute residual correlations above .10
suggest that a pair of items shares variance that the factors do not
explain (Kline, 2016).

## Examples

``` r
model <- psych::fa(psych::bfi[, 1:25], nfactors = 5, rotate = "oblimin", fm = "minres")
compute_item_checks(model = model)
#> $items
#>    primary_factor primary_loading secondary_factor secondary_loading salient_loadings cross_loading no_salient_loading communality heywood largest_residual largest_residual_with
#> A1            MR4      -0.4137090              MR2        0.21293426                1         FALSE              FALSE   0.1916359   FALSE      -0.09692849                    A2
#> A2            MR4       0.6402559              MR5        0.07715966                1         FALSE              FALSE   0.4471645   FALSE      -0.09692849                    A1
#> A3            MR4       0.6604958              MR3        0.11597610                1         FALSE              FALSE   0.5228951   FALSE      -0.04429230                    N5
#> A4            MR4       0.4328252              MR5        0.19284987                1         FALSE              FALSE   0.2800350   FALSE      -0.05034594                    C3
#> A5            MR4       0.5318019              MR3        0.23349103                1         FALSE              FALSE   0.4637966   FALSE       0.04287087                    E4
#> C1            MR5       0.5462424              MR1        0.14787531                1         FALSE              FALSE   0.3301196   FALSE       0.05671728                    E4
#> C2            MR5       0.6664000              MR2        0.14862494                1         FALSE              FALSE   0.4504365   FALSE       0.05527824                    C1
#> C3            MR5       0.5665548              MR4        0.09233287                1         FALSE              FALSE   0.3181806   FALSE      -0.05034594                    A4
#> C4            MR5      -0.6137315              MR2        0.17406986                1         FALSE              FALSE   0.4506346   FALSE       0.08944315                    A1
#> C5            MR5      -0.5530034              MR2        0.18880996                1         FALSE              FALSE   0.4272243   FALSE       0.05654425                    C4
#> E1            MR3      -0.5571539              MR5        0.10644533                1         FALSE              FALSE   0.3479668   FALSE       0.07424968                    A1
#> E2            MR3      -0.6760912              MR2        0.09872721                1         FALSE              FALSE   0.5435069   FALSE       0.05687989                    E1
#> E3            MR3       0.4180859              MR1        0.28320115                1         FALSE              FALSE   0.4388935   FALSE       0.06035430                    A1
#> E4            MR3       0.5908329              MR4        0.28744646                1         FALSE              FALSE   0.5313137   FALSE       0.05671728                    C1
#> E5            MR3       0.4209489              MR5        0.27148797                1         FALSE              FALSE   0.4026389   FALSE       0.07511715                    A2
#> N1            MR2       0.8147010              MR4       -0.11140930                1         FALSE              FALSE   0.6522811   FALSE       0.08443622                    N2
#> N2            MR2       0.7766417              MR4       -0.09425259                1         FALSE              FALSE   0.5999804   FALSE       0.08443622                    N1
#> N3            MR2       0.7064617              MR3       -0.10031517                1         FALSE              FALSE   0.5470682   FALSE       0.05945660                    N4
#> N4            MR2       0.4736836              MR3       -0.38631230                2          TRUE              FALSE   0.4880865   FALSE       0.05945660                    N3
#> N5            MR2       0.4860473              MR4        0.20653624                1         FALSE              FALSE   0.3496052   FALSE      -0.05895293                    E1
#> O1            MR1       0.5077502              MR3        0.10256818                1         FALSE              FALSE   0.3126345   FALSE       0.06867929                    A1
#> O2            MR1      -0.4558677              MR2        0.19494201                1         FALSE              FALSE   0.2574296   FALSE       0.06015471                    O5
#> O3            MR1       0.6094406              MR3        0.15193799                1         FALSE              FALSE   0.4642754   FALSE       0.05687380                    C4
#> O4            MR1       0.3712785              MR3       -0.32335586                2          TRUE              FALSE   0.2512326   FALSE       0.04998782                    C1
#> O5            MR1      -0.5422879              MR2        0.13186649                1         FALSE              FALSE   0.3001116   FALSE       0.07723685                    C4
#> 
#> $residual_pairs
#>    item_1 item_2    observed  reproduced    residual
#> 1      A1     A2 -0.34019325 -0.24326476 -0.09692849
#> 2      A1     C4  0.12966956  0.04022641  0.08944315
#> 3      N1     N2  0.70698096  0.62254474  0.08443622
#> 4      C4     O5  0.19779782  0.12056097  0.07723685
#> 5      A2     E5  0.29389896  0.21878181  0.07511715
#> 6      A1     E1  0.10620426  0.03195457  0.07424968
#> 7      A1     O1  0.01258036 -0.05609892  0.06867929
#> 8      E1     O1 -0.10037326 -0.16106764  0.06069437
#> 9      A1     E3 -0.04649820 -0.10685250  0.06035430
#> 10     O2     O5  0.32486984  0.26471513  0.06015471
#> 11     C4     E1  0.09378962  0.03410584  0.05968378
#> 12     N3     N4  0.51950432  0.46004772  0.05945660
#> 13     E1     N5  0.05087128  0.10982421 -0.05895293
#> 14     E1     O5  0.10090587  0.04315352  0.05775236
#> 15     C4     O2  0.21128738  0.15404964  0.05723774
#> 16     C4     O1 -0.08641135 -0.14333741  0.05692605
#> 17     E1     E2  0.46715718  0.41027729  0.05687989
#> 18     C4     O3 -0.07811735 -0.13499115  0.05687380
#> 19     C1     E4  0.14034795  0.08363067  0.05671728
#> 20     C4     C5  0.47637081  0.41982656  0.05654425
#> 21     A1     O2  0.07905686  0.02317369  0.05588316
#> 22     C1     C2  0.42782308  0.37254484  0.05527824
#> 23     A2     E3  0.25102931  0.30449785 -0.05346854
#> 24     C4     N2  0.16296844  0.21628382 -0.05331538
#> 25     A1     O5  0.11449130  0.06192885  0.05256245
#> 26     C1     C5 -0.24974416 -0.30022038  0.05047622
#> 27     A4     C3  0.13222125  0.18256720 -0.05034594
#> 
#> $cut
#> [1] 0.3
#> 
compute_item_checks(model = model, cut = 0.4, residual_cut = 0.1)
#> $items
#>    primary_factor primary_loading secondary_factor secondary_loading salient_loadings cross_loading no_salient_loading communality heywood largest_residual largest_residual_with
#> A1            MR4      -0.4137090              MR2        0.21293426                1         FALSE              FALSE   0.1916359   FALSE      -0.09692849                    A2
#> A2            MR4       0.6402559              MR5        0.07715966                1         FALSE              FALSE   0.4471645   FALSE      -0.09692849                    A1
#> A3            MR4       0.6604958              MR3        0.11597610                1         FALSE              FALSE   0.5228951   FALSE      -0.04429230                    N5
#> A4            MR4       0.4328252              MR5        0.19284987                1         FALSE              FALSE   0.2800350   FALSE      -0.05034594                    C3
#> A5            MR4       0.5318019              MR3        0.23349103                1         FALSE              FALSE   0.4637966   FALSE       0.04287087                    E4
#> C1            MR5       0.5462424              MR1        0.14787531                1         FALSE              FALSE   0.3301196   FALSE       0.05671728                    E4
#> C2            MR5       0.6664000              MR2        0.14862494                1         FALSE              FALSE   0.4504365   FALSE       0.05527824                    C1
#> C3            MR5       0.5665548              MR4        0.09233287                1         FALSE              FALSE   0.3181806   FALSE      -0.05034594                    A4
#> C4            MR5      -0.6137315              MR2        0.17406986                1         FALSE              FALSE   0.4506346   FALSE       0.08944315                    A1
#> C5            MR5      -0.5530034              MR2        0.18880996                1         FALSE              FALSE   0.4272243   FALSE       0.05654425                    C4
#> E1            MR3      -0.5571539              MR5        0.10644533                1         FALSE              FALSE   0.3479668   FALSE       0.07424968                    A1
#> E2            MR3      -0.6760912              MR2        0.09872721                1         FALSE              FALSE   0.5435069   FALSE       0.05687989                    E1
#> E3            MR3       0.4180859              MR1        0.28320115                1         FALSE              FALSE   0.4388935   FALSE       0.06035430                    A1
#> E4            MR3       0.5908329              MR4        0.28744646                1         FALSE              FALSE   0.5313137   FALSE       0.05671728                    C1
#> E5            MR3       0.4209489              MR5        0.27148797                1         FALSE              FALSE   0.4026389   FALSE       0.07511715                    A2
#> N1            MR2       0.8147010              MR4       -0.11140930                1         FALSE              FALSE   0.6522811   FALSE       0.08443622                    N2
#> N2            MR2       0.7766417              MR4       -0.09425259                1         FALSE              FALSE   0.5999804   FALSE       0.08443622                    N1
#> N3            MR2       0.7064617              MR3       -0.10031517                1         FALSE              FALSE   0.5470682   FALSE       0.05945660                    N4
#> N4            MR2       0.4736836              MR3       -0.38631230                1         FALSE              FALSE   0.4880865   FALSE       0.05945660                    N3
#> N5            MR2       0.4860473              MR4        0.20653624                1         FALSE              FALSE   0.3496052   FALSE      -0.05895293                    E1
#> O1            MR1       0.5077502              MR3        0.10256818                1         FALSE              FALSE   0.3126345   FALSE       0.06867929                    A1
#> O2            MR1      -0.4558677              MR2        0.19494201                1         FALSE              FALSE   0.2574296   FALSE       0.06015471                    O5
#> O3            MR1       0.6094406              MR3        0.15193799                1         FALSE              FALSE   0.4642754   FALSE       0.05687380                    C4
#> O4            MR1       0.3712785              MR3       -0.32335586                0         FALSE               TRUE   0.2512326   FALSE       0.04998782                    C1
#> O5            MR1      -0.5422879              MR2        0.13186649                1         FALSE              FALSE   0.3001116   FALSE       0.07723685                    C4
#> 
#> $residual_pairs
#> [1] item_1     item_2     observed   reproduced residual  
#> <0 rows> (or 0-length row.names)
#> 
#> $cut
#> [1] 0.4
#> 
```
