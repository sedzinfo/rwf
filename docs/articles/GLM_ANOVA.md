# ANOVA

## Description

This shows the output of ANOVA-related functions from the package rwf.
The functions cover non-parametric alternatives (Kruskal-Wallis),
one-way and factorial ANOVA, MANOVA, effect size estimation, and post
hoc comparisons.

The sections Kruskal-Wallis Test, One-Way ANOVA and Effect Size show rwf
output next to the results of established packages, so you can verify
the numbers. The other sections show rwf output only. `report_oneway`
runs the functions checked here for several variables at once.
`report_factorial_anova` takes its tests from
[`ez::ezANOVA`](https://rdrr.io/pkg/ez/man/ezANOVA.html), and
`report_manova` from `manova` and
[`car::Anova`](https://rdrr.io/pkg/car/man/Anova.html).
`compute_posthoc` is checked in the article [Post hoc
comparisons](https://sedzinfo.github.io/rwf/articles/GLM_COMPUTE_POSTHOC.html#checks-against-other-packages).

Installation instructions for rwf can be found
[here](https://github.com/sedzinfo/rwf)

The code can be found
[here](https://github.com/sedzinfo/rwf/blob/main/rwf/R/GLM_ANOVA.R)

## Formula

The built-in `mtcars` dataset is used throughout the non-parametric and
one-way sections. The formula `qsec ~ cyl` models quarter-mile time
(`qsec`) as a function of number of cylinders (`cyl`), treating
cylinders as a grouping factor. `cyl` is a number in `mtcars`, so a copy
of the data, `df_cars`, turns it into a factor with three groups: 4, 6
and 8 cylinders. As a number,
[`aov()`](https://rdrr.io/r/stats/aov.html) and
[`lm()`](https://rdrr.io/r/stats/lm.html) would fit a slope with 1
degree of freedom instead of comparing the three groups with 2.

``` r
df_cars <- mtcars
df_cars$cyl <- factor(df_cars$cyl)
form <- formula(qsec ~ cyl)
head(df_cars[, c("qsec", "cyl")])
```

    ##                    qsec cyl
    ## Mazda RX4         16.46   6
    ## Mazda RX4 Wag     17.02   6
    ## Datsun 710        18.61   4
    ## Hornet 4 Drive    19.44   6
    ## Hornet Sportabout 17.02   8
    ## Valiant           20.22   6

## Kruskal-Wallis Test

The Kruskal-Wallis test is the non-parametric equivalent of a one-way
ANOVA. It tests whether the distributions of two or more independent
groups differ, without assuming normality. Use it when your data violate
the normality assumption or when you have ordinal outcomes.

The effect sizes reported here are **epsilon-squared (ε²)** and
**eta-squared based on H (η²\[H\])**, two rank-based analogues of
eta-squared. Values close to 0 indicate no effect; values close to 1
indicate a strong effect.

`compute_kruskal_wallis_test` is verified against
[`stats::kruskal.test`](https://rdrr.io/r/stats/kruskal.test.html) (test
statistic and p-value),
[`rcompanion::epsilonSquared`](https://rdrr.io/pkg/rcompanion/man/epsilonSquared.html)
(effect size with confidence intervals), and
[`rstatix::kruskal_effsize`](https://rpkgs.datanovia.com/rstatix/reference/kruskal_effsize.html)
(effect size via bootstrap CI). Its H, df and p should equal those of
[`stats::kruskal.test`](https://rdrr.io/r/stats/kruskal.test.html). Its
`epsilonsq` should equal the ε² of `rcompanion`, \varepsilon^2=H/(n-1),
and its `etasq` the η²\[H\] of `rstatix`, \eta^2_H=(H-k+1)/(n-k) for k
groups: a different measure, which comes out smaller.

``` r
set.seed(12345)
stats::kruskal.test(formula=form,data=df_cars)
```

    ## 
    ##  Kruskal-Wallis rank sum test
    ## 
    ## data:  qsec by cyl
    ## Kruskal-Wallis chi-squared = 10.155, df = 2, p-value = 0.006235

``` r
rcompanion::epsilonSquared(x=df_cars$qsec,g=df_cars$cyl,group="row",ci=TRUE,conf=0.95,type="perc",R=1000,digits=3)
```

    ##   epsilon.squared lower.ci upper.ci
    ## 1           0.328    0.109    0.656

``` r
rstatix::kruskal_effsize(df_cars,form,ci=TRUE,conf.level=0.95,ci.type="perc",nboot=100)
```

    ## # A tibble: 1 × 7
    ##   .y.       n effsize conf.low conf.high method  magnitude
    ## * <chr> <int>   <dbl>    <dbl>     <dbl> <chr>   <ord>    
    ## 1 qsec     32   0.281     0.07      0.63 eta2[H] large

``` r
compute_kruskal_wallis_test(formula=form,df=df_cars)
```

    ##      formula                       method     etasq epsilonsq        H df           p
    ## 1 qsec ~ cyl Kruskal-Wallis rank sum test 0.2812123 0.3275857 10.15516  2 0.006234986

## One-Way ANOVA

`compute_one_way_test` runs a one-way ANOVA and returns the full table
including **Sum of Squares (SS)**, **Mean Squares (MS)**, **effect
size** (η²), and **observed power**. It supports both equal-variance
(`var.equal = TRUE`, classic Fisher ANOVA) and unequal-variance
(`var.equal = FALSE`, Welch ANOVA) versions.

The Fisher ANOVA is verified against `oneway.test` (F and p),
[`car::Anova`](https://rdrr.io/pkg/car/man/Anova.html) (type II SS),
[`lsr::etaSquared`](https://lsr.djnavarro.net/reference/etaSquared.html)
(η²), and
[`sjstats::anova_stats`](https://strengejacke.github.io/sjstats/reference/anova_stats.html)
(full table). All should agree.

The Welch ANOVA agrees with `oneway.test` in F, degrees of freedom and
p. Its SS, effect sizes and power differ from those of the Fisher ANOVA
and of the other packages. Welch’s test has no sums of squares of its
own: the SS shown only reproduce its F, and the effect sizes and power
are converted from that F and its degrees of freedom. The article
[One-way
ANOVA](https://sedzinfo.github.io/rwf/articles/GLM_ONE_WAY.html#welch-effect-sizes)
has the formulas and checks the effect sizes.

``` r
compute_one_way_test(formula=form,df=df_cars,var.equal=TRUE)
```

    ##      formula                             method ss_effect ss_error ms_effect ms_error     etasq partial.etasq   omegasq partial.omegasq  cohens.f     power statistic df_effect df_error           p
    ## 1 qsec ~ cyl Assuming homoscedasticity (Fisher)  34.60575  64.3824  17.30288 2.220083 0.3495949     0.3495949 0.2980547       0.2980547 0.7331462 0.9502718  7.793798         2       29 0.001955091

``` r
compute_one_way_test(formula=form,df=df_cars,var.equal=FALSE)
```

    ##      formula                                method ss_effect ss_error ms_effect ms_error     etasq partial.etasq   omegasq partial.omegasq cohens.f     power statistic df_effect df_error           p
    ## 1 qsec ~ cyl Not assuming homoscedasticity (Welch)  32.28002  29.4274  16.14001 2.094919 0.5231141     0.5231141 0.4402688       0.4402688 1.047348 0.9984608  7.704359         2 14.04703 0.005512376

``` r
oneway.test(formula=form,data=df_cars,var.equal=TRUE)
```

    ## 
    ##  One-way analysis of means
    ## 
    ## data:  qsec and cyl
    ## F = 7.7938, num df = 2, denom df = 29, p-value = 0.001955

``` r
oneway.test(formula=form,data=df_cars,var.equal=FALSE)
```

    ## 
    ##  One-way analysis of means (not assuming equal variances)
    ## 
    ## data:  qsec and cyl
    ## F = 7.7044, num df = 2.000, denom df = 14.047, p-value = 0.005512

``` r
car::Anova(aov(form,data=df_cars),type=2)
```

    ## Anova Table (Type II tests)
    ## 
    ## Response: qsec
    ##           Sum Sq Df F value   Pr(>F)   
    ## cyl       34.606  2  7.7938 0.001955 **
    ## Residuals 64.382 29                    
    ## ---
    ## Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

``` r
model<-lm(form,data=df_cars)
lsr::etaSquared(aov(form,data=df_cars),type=3,anova=TRUE)
```

    ##              eta.sq eta.sq.part       SS df        MS        F           p
    ## cyl       0.3495949   0.3495949 34.60575  2 17.302877 7.793798 0.001955091
    ## Residuals 0.6504051          NA 64.38240 29  2.220083       NA          NA

``` r
sjstats::anova_stats(model,digits=22)
```

    ## etasq | partial.etasq | omegasq | partial.omegasq | epsilonsq | cohens.f |      term |  sumsq | df | meansq | statistic | p.value | power
    ## -----------------------------------------------------------------------------------------------------------------------------------------
    ## 0.350 |         0.350 |   0.298 |           0.298 |     0.305 |    0.733 |       cyl | 34.606 |  2 | 17.303 |     7.794 |   0.002 | 0.950
    ##       |               |         |                 |           |          | Residuals | 64.382 | 29 |  2.220 |           |         |

## Report One-Way ANOVA

`report_oneway` is a convenience wrapper that runs a one-way ANOVA
across multiple dependent variables (`dv`) and grouping factors (`iv`)
in a single call. It returns a structured report with SS, MS, effect
sizes, power, and post hoc pairwise comparisons.

- `result0` skips diagnostic and means plots — useful when you just need
  the tables.
- `result1` adds diagnostic plots (residuals, Q-Q) and a means plot with
  error bars, which helps assess whether ANOVA assumptions are met.

The chunk uses `results='hide'` to suppress raw output during
computation; the formatted results are printed in the next chunk.

``` r
result0<-report_oneway(df=mtcars,dv=2:4,iv=9:10,plot_diagnostics=FALSE,plot_means=FALSE)
result1<-report_oneway(df=mtcars,dv=2:4,iv=9:10,plot_diagnostics=TRUE,plot_means=TRUE)
```

![Six diagnostic panels for the ANOVA of cyl by am: residuals against
fitted values, normal Q-Q plot, scale-location, Cook's distance by
observation, residuals against leverage, and Cook's distance against
leverage.](GLM_ANOVA_files/figure-html/report_one-way-1.png)![The same
six diagnostic panels for the ANOVA of cyl by
gear.](GLM_ANOVA_files/figure-html/report_one-way-2.png)![The same six
diagnostic panels for the ANOVA of disp by
am.](GLM_ANOVA_files/figure-html/report_one-way-3.png)![The same six
diagnostic panels for the ANOVA of disp by
gear.](GLM_ANOVA_files/figure-html/report_one-way-4.png)![The same six
diagnostic panels for the ANOVA of hp by
am.](GLM_ANOVA_files/figure-html/report_one-way-5.png)![The same six
diagnostic panels for the ANOVA of hp by
gear.](GLM_ANOVA_files/figure-html/report_one-way-6.png)![Means of cyl
with confidence intervals for am = 0 and am = 1: about 6.9 and 5.1
cylinders.](GLM_ANOVA_files/figure-html/report_one-way-7.png)![Means of
cyl with confidence intervals for 3, 4 and 5 gears: about 7.5, 4.7 and
6, with a wide interval for the 5 cars with 5
gears.](GLM_ANOVA_files/figure-html/report_one-way-8.png)![Means of disp
with confidence intervals for am = 0 and am = 1: about 290 and
143.](GLM_ANOVA_files/figure-html/report_one-way-9.png)![Means of disp
with confidence intervals for 3, 4 and 5 gears: about 326, 123 and 202,
with a wide interval for 5
gears.](GLM_ANOVA_files/figure-html/report_one-way-10.png)![Means of hp
with confidence intervals for am = 0 and am = 1: about 160 and 127, with
overlapping
intervals.](GLM_ANOVA_files/figure-html/report_one-way-11.png)![Means of
hp with confidence intervals for 3, 4 and 5 gears: about 176, 89 and
196, with a wide interval for 5
gears.](GLM_ANOVA_files/figure-html/report_one-way-12.png)

    ## $instructions
    ## $instructions$fisher
    ## [1] "Fisher assumes homoscedasticity (equal variances)"
    ## 
    ## $instructions$welch
    ## [1] "Welch does not assume homoscedasticity (it allows unequal variances)"
    ## 
    ## $instructions$kruskal
    ## [1] "Kruskal Wallis procedure does not assume normality but it is not an alternative for violations of heteroscedasticity"
    ## 
    ## $instructions$tukey
    ## [1] "Post hoc Tukey (Tukey-Kramer): handles unequal sample sizes but assumes equal variances"
    ## 
    ## $instructions$games_howell
    ## [1] "Post hoc Games Howell: good for unequal sample sizes and heteroscedasticity"
    ## 
    ## $instructions$homogeneity_instruction
    ## [1] "Significant tests suggest unequal variances (heteroscedasticity): then read Welch and Games-Howell. Levene's test here uses the deviations from the group means, which gives false alarms with skewed data; Bartlett's test assumes normality and gives even more. Large samples make small differences significant"
    ## 
    ## 
    ## $fisher
    ##     DV   IV     formula                             method    ss_effect     ss_error    ms_effect     ms_error      etasq partial.etasq    omegasq partial.omegasq  cohens.f     power statistic
    ## 1  cyl   am    cyl ~ am Assuming homoscedasticity (Fisher)     27.00455     71.87045     27.00455     2.395682 0.27311813    0.27311813 0.24300096      0.24300096 0.6129758 0.9184281 11.272181
    ## 2  cyl gear  cyl ~ gear Assuming homoscedasticity (Fisher)     52.47500     46.40000     26.23750     1.600000 0.53072061    0.53072061 0.49042050      0.49042050 1.0634504 0.9996388 16.398437
    ## 3 disp   am   disp ~ am Assuming homoscedasticity (Fisher) 166450.11542 309734.67927 166450.11542 10324.489309 0.34954941    0.34954941 0.32090986      0.32090986 0.7330728 0.9798600 16.121874
    ## 4 disp gear disp ~ gear Assuming homoscedasticity (Fisher) 280220.63002 195964.16467 140110.31501  6757.384989 0.58847034    0.58847034 0.55225216      0.55225216 1.1958087 0.9999773 20.734399
    ## 5   hp   am     hp ~ am Assuming homoscedasticity (Fisher)   8619.49848 137107.37652   8619.49848  4570.245884 0.05914831    0.05914831 0.02694165      0.02694165 0.2507325 0.2790832  1.886003
    ## 6   hp gear   hp ~ gear Assuming homoscedasticity (Fisher)  64212.94167  81513.93333  32106.47083  2810.825287 0.44063898    0.44063898 0.39445401      0.39445401 0.8875552 0.9929814 11.422436
    ##   df_effect df_error            p bonferroni_p significant
    ## 1         1       30 2.151207e-03  0.008333333        TRUE
    ## 2         2       29 1.720904e-05  0.008333333        TRUE
    ## 3         1       30 3.662114e-04  0.008333333        TRUE
    ## 4         2       29 2.563401e-06  0.008333333        TRUE
    ## 5         1       30 1.798309e-01  0.008333333       FALSE
    ## 6         2       29 2.195517e-04  0.008333333        TRUE
    ## 
    ## $welch
    ##     DV   IV     formula                                method  ss_effect ss_error ms_effect ms_error      etasq partial.etasq    omegasq partial.omegasq  cohens.f     power statistic df_effect
    ## 1  cyl   am    cyl ~ am Not assuming homoscedasticity (Welch)  11.250079 25.85363 11.250079 1.000000 0.30320635    0.30320635 0.26900478      0.26900478 0.6596553 0.9484216 11.250079         1
    ## 2  cyl gear  cyl ~ gear Not assuming homoscedasticity (Welch)  89.718224 21.14094 44.859112 2.134628 0.80929909    0.80929909 0.75622706      0.75622706 2.0600518 1.0000000 21.014951         2
    ## 3 disp   am   disp ~ am Not assuming homoscedasticity (Welch)  17.620909 29.25845 17.620909 1.000000 0.37587775    0.37587775 0.34714140      0.34714140 0.7760478 0.9887519 17.620909         1
    ## 4 disp gear disp ~ gear Not assuming homoscedasticity (Welch) 115.251778 20.05336 57.625889 2.142450 0.85179157    0.85179157 0.80733957      0.80733957 2.3973432 1.0000000 26.897193         2
    ## 5   hp   am     hp ~ am Not assuming homoscedasticity (Welch)   1.603234 18.71541  1.603234 1.000000 0.07890458    0.07890458 0.02829608      0.02829608 0.2926839 0.3488429  1.603234         1
    ## 6   hp gear   hp ~ gear Not assuming homoscedasticity (Welch)  78.700513 19.94351 39.350256 2.143291 0.79782339    0.79782339 0.73832634      0.73832634 1.9864971 1.0000000 18.359738         2
    ##    df_error            p bonferroni_p significant
    ## 1 25.853626 0.0024647126  0.008333333        TRUE
    ## 2  9.903806 0.0002731347  0.008333333        TRUE
    ## 3 29.258453 0.0002300413  0.008333333        TRUE
    ## 4  9.360015 0.0001317283  0.008333333        TRUE
    ## 5 18.715410 0.2209795813  0.008333333       FALSE
    ## 6  9.305091 0.0005886831  0.008333333        TRUE
    ## 
    ## $kruskal_wallis
    ##     IV   DV     formula                       method     etasq epsilonsq         H df            p bonferroni_p significant
    ## 1   am  cyl    cyl ~ am Kruskal-Wallis rank sum test 0.2483103 0.2725583  8.449308  1 0.0036518239  0.008333333        TRUE
    ## 2 gear  cyl  cyl ~ gear Kruskal-Wallis rank sum test 0.5076650 0.5394286 16.722286  2 0.0002337770  0.008333333        TRUE
    ## 3   am disp   disp ~ am Kruskal-Wallis rank sum test 0.3691091 0.3894605 12.073274  1 0.0005114979  0.008333333        TRUE
    ## 4 gear disp disp ~ gear Kruskal-Wallis rank sum test 0.5026731 0.5347587 16.577519  2 0.0002513261  0.008333333        TRUE
    ## 5   am   hp     hp ~ am Kruskal-Wallis rank sum test 0.1023240 0.1312813  4.069719  1 0.0436585370  0.008333333       FALSE
    ## 6 gear   hp   hp ~ gear Kruskal-Wallis rank sum test 0.4347059 0.4711765 14.606471  2 0.0006733567  0.008333333        TRUE
    ## 
    ## $games_howell
    ##          method   IV   DV LEVEL         t        df            p bonferroni_p significant
    ## 1  Games Howell   am  cyl   0:1 3.3541138 25.853626 2.464713e-03  0.008333333        TRUE
    ## 2  Games Howell gear  cyl   3:4 6.6975616 24.949414 1.510268e-06  0.008333333        TRUE
    ## 3  Games Howell gear  cyl   3:5 1.5512092  4.975258 3.466759e-01  0.008333333       FALSE
    ## 4  Games Howell gear  cyl   4:5 1.4206860  4.830969 4.016459e-01  0.008333333       FALSE
    ## 5  Games Howell   am disp   0:1 4.1977266 29.258453 2.300413e-04  0.008333333        TRUE
    ## 6  Games Howell gear disp   3:4 7.5447410 19.415582 9.992173e-07  0.008333333        TRUE
    ## 7  Games Howell gear disp   3:5 2.1661489  5.915543 1.573336e-01  0.008333333       FALSE
    ## 8  Games Howell gear disp   4:5 1.5033871  4.383729 3.741102e-01  0.008333333       FALSE
    ## 9  Games Howell   am   hp   0:1 1.2661888 18.715410 2.209796e-01  0.008333333       FALSE
    ## 10 Games Howell gear   hp   3:4 6.0143334 22.355479 1.277187e-05  0.008333333        TRUE
    ## 11 Games Howell gear   hp   3:5 0.4088898  4.587327 9.136296e-01  0.008333333       FALSE
    ## 12 Games Howell gear   hp   4:5 2.2772062  4.213060 1.655664e-01  0.008333333       FALSE
    ## 
    ## $tukey
    ##    Method   IV   DV LEVEL         t df            p bonferroni_p significant
    ## 1   Tukey   am  cyl   0:1 3.3574068 30 2.151207e-03  0.008333333        TRUE
    ## 2   Tukey gear  cyl   3:4 5.7154761 29 1.019711e-05  0.008333333        TRUE
    ## 3   Tukey gear  cyl   3:5 2.2453656 29 8.029755e-02  0.008333333       FALSE
    ## 4   Tukey gear  cyl   4:5 1.9802951 29 1.351338e-01  0.008333333       FALSE
    ## 5   Tukey   am disp   0:1 4.0152053 30 3.662114e-04  0.008333333        TRUE
    ## 6   Tukey gear disp   3:4 6.3850869 29 1.638269e-06  0.008333333        TRUE
    ## 7   Tukey gear disp   3:5 2.9168702 29 1.800373e-02  0.008333333       FALSE
    ## 8   Tukey gear disp   4:5 1.8160534 29 1.821800e-01  0.008333333       FALSE
    ## 9   Tukey   am   hp   0:1 1.3733183 30 1.798309e-01  0.008333333       FALSE
    ## 10  Tukey gear   hp   3:4 4.2191257 29 6.267499e-04  0.008333333        TRUE
    ## 11  Tukey gear   hp   3:5 0.7110339 29 7.589758e-01  0.008333333       FALSE
    ## 12  Tukey gear   hp   4:5 3.7596691 29 2.144708e-03  0.008333333        TRUE
    ## 
    ## $homogeneity
    ##        Test   DV   IV    Statistic df_1 df_2            p bonferroni_p significant
    ## 1    Levene  cyl   am 2.640471e-04    1   30 0.9871429143  0.008333333       FALSE
    ## 2    Levene  cyl gear 2.485472e+00    2   29 0.1008580083  0.008333333       FALSE
    ## 3    Levene disp   am 1.687300e+00    1   30 0.2038527460  0.008333333       FALSE
    ## 4    Levene disp gear 5.310649e+00    2   29 0.0108344001  0.008333333       FALSE
    ## 5    Levene   hp   am 1.096916e+00    1   30 0.3033090390  0.008333333       FALSE
    ## 6    Levene   hp gear 8.909260e+00    2   29 0.0009631958  0.008333333        TRUE
    ## 7  Bartlett  cyl   am 3.570702e-04    1   NA 0.9849238307  0.008333333       FALSE
    ## 8  Bartlett  cyl gear 3.403548e+00    2   NA 0.1823597392  0.008333333       FALSE
    ## 9  Bartlett disp   am 7.310694e-01    1   NA 0.3925367660  0.008333333       FALSE
    ## 10 Bartlett disp gear 9.151295e+00    2   NA 0.0102996280  0.008333333       FALSE
    ## 11 Bartlett   hp   am 2.820842e+00    1   NA 0.0930475533  0.008333333       FALSE
    ## 12 Bartlett   hp gear 1.263581e+01    2   NA 0.0018037216  0.008333333        TRUE

    ## $instructions
    ## $instructions$fisher
    ## [1] "Fisher assumes homoscedasticity (equal variances)"
    ## 
    ## $instructions$welch
    ## [1] "Welch does not assume homoscedasticity (it allows unequal variances)"
    ## 
    ## $instructions$kruskal
    ## [1] "Kruskal Wallis procedure does not assume normality but it is not an alternative for violations of heteroscedasticity"
    ## 
    ## $instructions$tukey
    ## [1] "Post hoc Tukey (Tukey-Kramer): handles unequal sample sizes but assumes equal variances"
    ## 
    ## $instructions$games_howell
    ## [1] "Post hoc Games Howell: good for unequal sample sizes and heteroscedasticity"
    ## 
    ## $instructions$homogeneity_instruction
    ## [1] "Significant tests suggest unequal variances (heteroscedasticity): then read Welch and Games-Howell. Levene's test here uses the deviations from the group means, which gives false alarms with skewed data; Bartlett's test assumes normality and gives even more. Large samples make small differences significant"
    ## 
    ## 
    ## $fisher
    ##     DV   IV     formula                             method    ss_effect     ss_error    ms_effect     ms_error      etasq partial.etasq    omegasq partial.omegasq  cohens.f     power statistic
    ## 1  cyl   am    cyl ~ am Assuming homoscedasticity (Fisher)     27.00455     71.87045     27.00455     2.395682 0.27311813    0.27311813 0.24300096      0.24300096 0.6129758 0.9184281 11.272181
    ## 2  cyl gear  cyl ~ gear Assuming homoscedasticity (Fisher)     52.47500     46.40000     26.23750     1.600000 0.53072061    0.53072061 0.49042050      0.49042050 1.0634504 0.9996388 16.398437
    ## 3 disp   am   disp ~ am Assuming homoscedasticity (Fisher) 166450.11542 309734.67927 166450.11542 10324.489309 0.34954941    0.34954941 0.32090986      0.32090986 0.7330728 0.9798600 16.121874
    ## 4 disp gear disp ~ gear Assuming homoscedasticity (Fisher) 280220.63002 195964.16467 140110.31501  6757.384989 0.58847034    0.58847034 0.55225216      0.55225216 1.1958087 0.9999773 20.734399
    ## 5   hp   am     hp ~ am Assuming homoscedasticity (Fisher)   8619.49848 137107.37652   8619.49848  4570.245884 0.05914831    0.05914831 0.02694165      0.02694165 0.2507325 0.2790832  1.886003
    ## 6   hp gear   hp ~ gear Assuming homoscedasticity (Fisher)  64212.94167  81513.93333  32106.47083  2810.825287 0.44063898    0.44063898 0.39445401      0.39445401 0.8875552 0.9929814 11.422436
    ##   df_effect df_error            p bonferroni_p significant
    ## 1         1       30 2.151207e-03  0.008333333        TRUE
    ## 2         2       29 1.720904e-05  0.008333333        TRUE
    ## 3         1       30 3.662114e-04  0.008333333        TRUE
    ## 4         2       29 2.563401e-06  0.008333333        TRUE
    ## 5         1       30 1.798309e-01  0.008333333       FALSE
    ## 6         2       29 2.195517e-04  0.008333333        TRUE
    ## 
    ## $welch
    ##     DV   IV     formula                                method  ss_effect ss_error ms_effect ms_error      etasq partial.etasq    omegasq partial.omegasq  cohens.f     power statistic df_effect
    ## 1  cyl   am    cyl ~ am Not assuming homoscedasticity (Welch)  11.250079 25.85363 11.250079 1.000000 0.30320635    0.30320635 0.26900478      0.26900478 0.6596553 0.9484216 11.250079         1
    ## 2  cyl gear  cyl ~ gear Not assuming homoscedasticity (Welch)  89.718224 21.14094 44.859112 2.134628 0.80929909    0.80929909 0.75622706      0.75622706 2.0600518 1.0000000 21.014951         2
    ## 3 disp   am   disp ~ am Not assuming homoscedasticity (Welch)  17.620909 29.25845 17.620909 1.000000 0.37587775    0.37587775 0.34714140      0.34714140 0.7760478 0.9887519 17.620909         1
    ## 4 disp gear disp ~ gear Not assuming homoscedasticity (Welch) 115.251778 20.05336 57.625889 2.142450 0.85179157    0.85179157 0.80733957      0.80733957 2.3973432 1.0000000 26.897193         2
    ## 5   hp   am     hp ~ am Not assuming homoscedasticity (Welch)   1.603234 18.71541  1.603234 1.000000 0.07890458    0.07890458 0.02829608      0.02829608 0.2926839 0.3488429  1.603234         1
    ## 6   hp gear   hp ~ gear Not assuming homoscedasticity (Welch)  78.700513 19.94351 39.350256 2.143291 0.79782339    0.79782339 0.73832634      0.73832634 1.9864971 1.0000000 18.359738         2
    ##    df_error            p bonferroni_p significant
    ## 1 25.853626 0.0024647126  0.008333333        TRUE
    ## 2  9.903806 0.0002731347  0.008333333        TRUE
    ## 3 29.258453 0.0002300413  0.008333333        TRUE
    ## 4  9.360015 0.0001317283  0.008333333        TRUE
    ## 5 18.715410 0.2209795813  0.008333333       FALSE
    ## 6  9.305091 0.0005886831  0.008333333        TRUE
    ## 
    ## $kruskal_wallis
    ##     IV   DV     formula                       method     etasq epsilonsq         H df            p bonferroni_p significant
    ## 1   am  cyl    cyl ~ am Kruskal-Wallis rank sum test 0.2483103 0.2725583  8.449308  1 0.0036518239  0.008333333        TRUE
    ## 2 gear  cyl  cyl ~ gear Kruskal-Wallis rank sum test 0.5076650 0.5394286 16.722286  2 0.0002337770  0.008333333        TRUE
    ## 3   am disp   disp ~ am Kruskal-Wallis rank sum test 0.3691091 0.3894605 12.073274  1 0.0005114979  0.008333333        TRUE
    ## 4 gear disp disp ~ gear Kruskal-Wallis rank sum test 0.5026731 0.5347587 16.577519  2 0.0002513261  0.008333333        TRUE
    ## 5   am   hp     hp ~ am Kruskal-Wallis rank sum test 0.1023240 0.1312813  4.069719  1 0.0436585370  0.008333333       FALSE
    ## 6 gear   hp   hp ~ gear Kruskal-Wallis rank sum test 0.4347059 0.4711765 14.606471  2 0.0006733567  0.008333333        TRUE
    ## 
    ## $games_howell
    ##          method   IV   DV LEVEL         t        df            p bonferroni_p significant
    ## 1  Games Howell   am  cyl   0:1 3.3541138 25.853626 2.464713e-03  0.008333333        TRUE
    ## 2  Games Howell gear  cyl   3:4 6.6975616 24.949414 1.510268e-06  0.008333333        TRUE
    ## 3  Games Howell gear  cyl   3:5 1.5512092  4.975258 3.466759e-01  0.008333333       FALSE
    ## 4  Games Howell gear  cyl   4:5 1.4206860  4.830969 4.016459e-01  0.008333333       FALSE
    ## 5  Games Howell   am disp   0:1 4.1977266 29.258453 2.300413e-04  0.008333333        TRUE
    ## 6  Games Howell gear disp   3:4 7.5447410 19.415582 9.992173e-07  0.008333333        TRUE
    ## 7  Games Howell gear disp   3:5 2.1661489  5.915543 1.573336e-01  0.008333333       FALSE
    ## 8  Games Howell gear disp   4:5 1.5033871  4.383729 3.741102e-01  0.008333333       FALSE
    ## 9  Games Howell   am   hp   0:1 1.2661888 18.715410 2.209796e-01  0.008333333       FALSE
    ## 10 Games Howell gear   hp   3:4 6.0143334 22.355479 1.277187e-05  0.008333333        TRUE
    ## 11 Games Howell gear   hp   3:5 0.4088898  4.587327 9.136296e-01  0.008333333       FALSE
    ## 12 Games Howell gear   hp   4:5 2.2772062  4.213060 1.655664e-01  0.008333333       FALSE
    ## 
    ## $tukey
    ##    Method   IV   DV LEVEL         t df            p bonferroni_p significant
    ## 1   Tukey   am  cyl   0:1 3.3574068 30 2.151207e-03  0.008333333        TRUE
    ## 2   Tukey gear  cyl   3:4 5.7154761 29 1.019711e-05  0.008333333        TRUE
    ## 3   Tukey gear  cyl   3:5 2.2453656 29 8.029755e-02  0.008333333       FALSE
    ## 4   Tukey gear  cyl   4:5 1.9802951 29 1.351338e-01  0.008333333       FALSE
    ## 5   Tukey   am disp   0:1 4.0152053 30 3.662114e-04  0.008333333        TRUE
    ## 6   Tukey gear disp   3:4 6.3850869 29 1.638269e-06  0.008333333        TRUE
    ## 7   Tukey gear disp   3:5 2.9168702 29 1.800373e-02  0.008333333       FALSE
    ## 8   Tukey gear disp   4:5 1.8160534 29 1.821800e-01  0.008333333       FALSE
    ## 9   Tukey   am   hp   0:1 1.3733183 30 1.798309e-01  0.008333333       FALSE
    ## 10  Tukey gear   hp   3:4 4.2191257 29 6.267499e-04  0.008333333        TRUE
    ## 11  Tukey gear   hp   3:5 0.7110339 29 7.589758e-01  0.008333333       FALSE
    ## 12  Tukey gear   hp   4:5 3.7596691 29 2.144708e-03  0.008333333        TRUE
    ## 
    ## $homogeneity
    ##        Test   DV   IV    Statistic df_1 df_2            p bonferroni_p significant
    ## 1    Levene  cyl   am 2.640471e-04    1   30 0.9871429143  0.008333333       FALSE
    ## 2    Levene  cyl gear 2.485472e+00    2   29 0.1008580083  0.008333333       FALSE
    ## 3    Levene disp   am 1.687300e+00    1   30 0.2038527460  0.008333333       FALSE
    ## 4    Levene disp gear 5.310649e+00    2   29 0.0108344001  0.008333333       FALSE
    ## 5    Levene   hp   am 1.096916e+00    1   30 0.3033090390  0.008333333       FALSE
    ## 6    Levene   hp gear 8.909260e+00    2   29 0.0009631958  0.008333333        TRUE
    ## 7  Bartlett  cyl   am 3.570702e-04    1   NA 0.9849238307  0.008333333       FALSE
    ## 8  Bartlett  cyl gear 3.403548e+00    2   NA 0.1823597392  0.008333333       FALSE
    ## 9  Bartlett disp   am 7.310694e-01    1   NA 0.3925367660  0.008333333       FALSE
    ## 10 Bartlett disp gear 9.151295e+00    2   NA 0.0102996280  0.008333333       FALSE
    ## 11 Bartlett   hp   am 2.820842e+00    1   NA 0.0930475533  0.008333333       FALSE
    ## 12 Bartlett   hp gear 1.263581e+01    2   NA 0.0018037216  0.008333333        TRUE

## Report Factorial ANOVA

`report_factorial_anova` handles designs with multiple factors, both
within-subjects (repeated measures) and between-subjects, including
mixed designs, and can adjust for covariates. It returns the ANOVA
table, effect sizes and post hoc comparisons. Covariates are handled as
[`ez::ezANOVA()`](https://rdrr.io/pkg/ez/man/ezANOVA.html) handles them:
the dependent variable is adjusted for each covariate before the ANOVA,
y\_{adjusted}=y-b(x-\bar{x}) with b the slope of y on the covariate x.
Unlike an ANCOVA, the covariates then take no degrees of freedom; the
help page of `report_factorial_anova` explains this.

### Define models

A synthetic dataset is generated here with 80 subjects (`id`), four
independent variables (`IV1`–`IV4`), and four dependent variables
(`DV1`–`DV4`). The DVs are drawn from a correlated multivariate
distribution (near-zero inter-correlations) and shifted so that `IV1`
groups differ on `DV1` — this ensures at least one meaningful effect to
detect.

In `df`, every subject is measured in all combinations of the
independent variables, which makes these within-subjects factors. In a
between-subjects design each subject has one combination only.
`df_between` is such a dataset: 72 of the subjects, each with the rows
of one of the nine IV1 × IV2 cells, 8 subjects per cell.

- **r1**: Fully within-subjects design (IV1 × IV2 repeated, with post
  hocs)
- **r2**: Fully between-subjects design (IV1 × IV2 in `df_between`, with
  post hocs)
- **r3**: The design of r2 with `post_hoc_test = FALSE`, which leaves
  the post hoc comparisons out of the Excel file (`file`), not out of
  the result
- **r4**: The within-subjects design of r1, adjusted for the
  within-subjects covariates DV3 and DV4

``` r
set.seed(12345)
df<-data.frame(id=rep(seq(1,80),each=81,1),
               IV1=rep(LETTERS[1:3],each=1,2160),
               IV2=rep(LETTERS[4:6],each=3,720),
               IV3=rep(LETTERS[7:9],each=9,240),
               IV4=rep(LETTERS[10:12],each=27,80),
               stringsAsFactors=FALSE)
ctdf<-data.frame(matrix(.01,ncol=4,nrow=4))
correlation_matrix<-as.matrix(ctdf)
diag(correlation_matrix)<-1
ctdf<-generate_correlation_matrix(correlation_matrix,nrows=nrow(df))+10
names(ctdf)<-paste0("DV",1:4)
df<-data.frame(df,ctdf)
df$DV2<-df$DV2+10
df$DV3<-df$DV3+20
df$DV4<-df$DV4+30
df[df$IV1%in%"A",]$DV1<-df[df$IV1%in%"A",]$DV1+1
df[df$IV1%in%"B",]$DV1<-df[df$IV1%in%"B",]$DV1+2
df[df$IV1%in%"C",]$DV1<-df[df$IV1%in%"C",]$DV1+3
cdf(df)
```

    ## $summary
    ##   COLUMNS ROWS TOTAL EMPTY null NAN na INF   FIN FACTOR
    ## 1       9 6480 58320     0    0   0  0   0 32400      0
    ## 
    ## $check
    ##   NAMES EMPTY null na NOT_NA NAN INF  FIN RANGE  MEAN MEDIAN    SD              MIN              MAX      MODE      TYPE     CLASS FACTOR
    ## 1    id     0    0  0   6480   0   0 6480    80 40.50  40.50 23.09                1               80   numeric   integer   integer  FALSE
    ## 2   IV1     0    0  0   6480   0   0    0     3    NA     NA    NA                A                C character character character  FALSE
    ## 3   IV2     0    0  0   6480   0   0    0     3    NA     NA    NA                D                F character character character  FALSE
    ## 4   IV3     0    0  0   6480   0   0    0     3    NA     NA    NA                G                I character character character  FALSE
    ## 5   IV4     0    0  0   6480   0   0    0     3    NA     NA    NA                J                L character character character  FALSE
    ## 6   DV1     0    0  0   6480   0   0 6480  6480 11.98  11.99  1.30 7.51291207335776 16.2640490751635   numeric    double   numeric  FALSE
    ## 7   DV2     0    0  0   6480   0   0 6480  6480 20.01  20.02  1.00 16.3378832518107 23.6232526335438   numeric    double   numeric  FALSE
    ## 8   DV3     0    0  0   6480   0   0 6480  6480 30.01  30.00  0.98 26.1265203294059 33.1419727424988   numeric    double   numeric  FALSE
    ## 9   DV4     0    0  0   6480   0   0 6480  6480 40.00  39.99  1.01  36.482400155701 43.7443144516511   numeric    double   numeric  FALSE

``` r
r1<-report_factorial_anova(df=df,
                           wid="id",
                           dv=c("DV1","DV2"),
                           within=c("IV1","IV2"),
                           within_full=c("IV1","IV2"),
                           between=NULL,
                           within_covariates=NULL,
                           between_covariates=NULL,
                           post_hoc_test=TRUE)
# between-subjects designs: 72 subjects, each in one IV1 x IV2 cell
cell <- as.integer(interaction(df$IV1, df$IV2))
df_between <- df[df$id <= 72 & cell == df$id %% 9 + 1, ]
r2<-report_factorial_anova(df=df_between,
                           wid="id",
                           dv=c("DV1","DV2"),
                           within=NULL,
                           within_full=NULL,
                           between=c("IV1","IV2"),
                           within_covariates=NULL,
                           between_covariates=NULL,
                           post_hoc_test=TRUE)
r3<-report_factorial_anova(df=df_between,
                           wid="id",
                           dv=c("DV1","DV2"),
                           # within=c("IV3","IV4"),
                           # within_full=c("IV3","IV4"),
                           between=c("IV1","IV2"),
                           within_covariates=NULL,
                           between_covariates=NULL,
                           post_hoc_test=FALSE)
r4<-report_factorial_anova(df=df,
                           wid="id",
                           dv=c("DV1","DV2"),
                           within=c("IV1","IV2"),
                           within_full=c("IV1","IV2"),
                           between=NULL,
                           within_covariates=c("DV3","DV4"),
                           between_covariates=NULL,
                           post_hoc_test=TRUE)
```

### Within-subjects with post hocs

``` r
r1
```

    ## $omnibus
    ##    dv      Effect DFn DFd          SSn       SSd            F             p      W[M]       p[M]       GGe         p[GG]       HFe         p[HF]
    ## 1 DV1         IV1   2 158 5.006671e+02 17.930125 2.205935e+03 3.643342e-116 0.9782102 0.42350247 0.9786749 9.499976e-114 1.0032624 3.643342e-116
    ## 2 DV1         IV2   2 158 4.504472e-01 17.900158 1.987989e+00  1.403820e-01 0.9706304 0.31268097 0.9714684  1.418139e-01 0.9955929  1.406031e-01
    ## 3 DV1     IV1:IV2   4 316 2.462502e-01 32.449806 5.995034e-01  6.632592e-01 0.8975588 0.49773872 0.9505826  6.548731e-01 1.0046403  6.632592e-01
    ## 4 DV1 (Intercept)   1  79 1.033068e+05  8.172377 9.986373e+05 8.512832e-164        NA         NA        NA            NA        NA            NA
    ## 5 DV2         IV1   2 158 3.109476e-01 17.270983 1.422320e+00  2.442245e-01 0.9774644 0.41108985 0.9779610  2.443691e-01 1.0025025  2.442245e-01
    ## 6 DV2         IV2   2 158 3.547385e-01 17.657932 1.587068e+00  2.077672e-01 0.9975940 0.91033076 0.9975998  2.078264e-01 1.0234165  2.077672e-01
    ## 7 DV2     IV1:IV2   4 316 3.513928e-01 34.051055 8.152474e-01  5.161703e-01 0.8244874 0.09264403 0.9243789  5.080674e-01 0.9754035  5.136027e-01
    ## 8 DV2 (Intercept)   1  79 2.884130e+05 10.463958 2.177439e+06 3.618624e-177        NA         NA        NA            NA        NA            NA
    ## 
    ## $omnibus_effect_size
    ##     dv etasq partial.etasq omegasq partial.omegasq epsilonsq cohens.f      group      term   sumsq  df  meansq statistic p.value power
    ## 1  DV1 0.014         0.201   0.000           0.001     0.000    0.502         id Residuals   8.172  79   0.103        NA      NA 0.999
    ## 2  DV1 0.866         0.939   0.866           0.871     0.866    3.928     id:IV1       IV1 500.667   2 250.334  2205.935   0.000 1.000
    ## 3  DV1 0.031         0.356   0.003           0.023     0.003    0.743     id:IV1 Residuals  17.930 158   0.113        NA      NA 1.000
    ## 4  DV1 0.001         0.014   0.000           0.003     0.000    0.118     id:IV2       IV2   0.450   2   0.225     1.988   0.140 0.450
    ## 5  DV1 0.031         0.356   0.003           0.022     0.003    0.743     id:IV2 Residuals  17.900 158   0.113        NA      NA 1.000
    ## 6  DV1 0.000         0.008   0.000          -0.002     0.000    0.087 id:IV1:IV2   IV1:IV2   0.246   4   0.062     0.600   0.663 0.200
    ## 7  DV1    NA            NA      NA              NA        NA       NA id:IV1:IV2 Residuals  32.450 316   0.103        NA      NA    NA
    ## 8  DV2 0.130         0.235   0.024           0.025     0.024    0.554         id Residuals  10.464  79   0.132        NA      NA 1.000
    ## 9  DV2 0.004         0.009   0.001           0.001     0.001    0.096     id:IV1       IV1   0.311   2   0.155     1.422   0.244 0.311
    ## 10 DV2 0.215         0.337   0.003           0.003     0.003    0.712     id:IV1 Residuals  17.271 158   0.109        NA      NA 1.000
    ## 11 DV2 0.004         0.010   0.002           0.002     0.002    0.102     id:IV2       IV2   0.355   2   0.177     1.587   0.208 0.349
    ## 12 DV2 0.219         0.341   0.008           0.008     0.008    0.720     id:IV2 Residuals  17.658 158   0.112        NA      NA 1.000
    ## 13 DV2 0.004         0.010  -0.001          -0.001    -0.001    0.102 id:IV1:IV2   IV1:IV2   0.351   4   0.088     0.815   0.516 0.264
    ## 14 DV2    NA            NA      NA              NA        NA       NA id:IV1:IV2 Residuals  34.051 316   0.108        NA      NA    NA
    ## 
    ## $post_hoc
    ##     dv  contrast      estimate         SE       df      t.ratio      p.value
    ## 1  DV1     A - B -1.0369057041 0.03075194 158.0000 -33.71838554 1.465494e-14
    ## 2  DV1     A - C -2.0425227385 0.03075194 158.0000 -66.41931749 1.465494e-14
    ## 3  DV1     B - C -1.0056170344 0.03075194 158.0000 -32.70093195 1.465494e-14
    ## 4  DV1     D - E  0.0504865094 0.03072623 158.0000   1.64310789 2.307019e-01
    ## 5  DV1     D - F  0.0553036770 0.03072623 158.0000   1.79988494 1.729367e-01
    ## 6  DV1     E - F  0.0048171676 0.03072623 158.0000   0.15677705 9.865421e-01
    ## 7  DV1 A D - B D -1.0083363900 0.05154774 472.9164 -19.56121477 3.020106e-11
    ## 8  DV1 A D - C D -2.0455057318 0.05154774 472.9164 -39.68177420 3.020106e-11
    ## 9  DV1 A D - A E  0.0727904308 0.05153241 472.9528   1.41251762 8.928075e-01
    ## 10 DV1 A D - B E -1.0144401291 0.05239777 553.4885 -19.36036702 4.328203e-10
    ## 11 DV1 A D - C E -1.9607328952 0.05239777 553.4885 -37.42015658 4.328203e-10
    ## 12 DV1 A D - A F  0.0585860764 0.05153241 472.9528   1.13687835 9.683248e-01
    ## 13 DV1 A D - B F -0.9565640860 0.05239777 553.4885 -18.25581545 4.328203e-10
    ## 14 DV1 A D - C F -1.9899530812 0.05239777 553.4885 -37.97781741 4.328203e-10
    ## 15 DV1 B D - C D -1.0371693419 0.05154774 472.9164 -20.12055942 3.020106e-11
    ## 16 DV1 B D - A E  1.0811268208 0.05239777 553.4885  20.63306788 4.328203e-10
    ## 17 DV1 B D - B E -0.0061037391 0.05153241 472.9528  -0.11844468 1.000000e+00
    ## 18 DV1 B D - C E -0.9523965053 0.05239777 553.4885 -18.17627809 4.328203e-10
    ## 19 DV1 B D - A F  1.0669224664 0.05239777 553.4885  20.36198089 4.328203e-10
    ## 20 DV1 B D - B F  0.0517723040 0.05153241 472.9528   1.00465529 9.853769e-01
    ## 21 DV1 B D - C F -0.9816166912 0.05239777 553.4885 -18.73393892 4.328203e-10
    ## 22 DV1 C D - A E  2.1182961626 0.05239777 553.4885  40.42721693 4.328203e-10
    ## 23 DV1 C D - B E  1.0310656027 0.05239777 553.4885  19.67766053 4.328203e-10
    ## 24 DV1 C D - C E  0.0847728366 0.05153241 472.9528   1.64503938 7.792801e-01
    ## 25 DV1 C D - A F  2.1040918082 0.05239777 553.4885  40.15612994 4.328203e-10
    ## 26 DV1 C D - B F  1.0889416459 0.05239777 553.4885  20.78221210 4.328203e-10
    ## 27 DV1 C D - C F  0.0555526506 0.05153241 472.9528   1.07801392 9.771442e-01
    ## 28 DV1 A E - B E -1.0872305599 0.05154774 472.9164 -21.09172167 3.020106e-11
    ## 29 DV1 A E - C E -2.0335233260 0.05154774 472.9164 -39.44932160 3.020106e-11
    ## 30 DV1 A E - A F -0.0142043544 0.05153241 472.9528  -0.27563926 9.999990e-01
    ## 31 DV1 A E - B F -1.0293545167 0.05239777 553.4885 -19.64500483 4.328203e-10
    ## 32 DV1 A E - C F -2.0627435120 0.05239777 553.4885 -39.36700679 4.328203e-10
    ## 33 DV1 B E - C E -0.9462927661 0.05154774 472.9164 -18.35759992 3.020106e-11
    ## 34 DV1 B E - A F  1.0730262055 0.05239777 553.4885  20.47846941 4.328203e-10
    ## 35 DV1 B E - B F  0.0578760432 0.05153241 472.9528   1.12309997 9.705838e-01
    ## 36 DV1 B E - C F -0.9755129521 0.05239777 553.4885 -18.61745039 4.328203e-10
    ## 37 DV1 C E - A F  2.0193189716 0.05239777 553.4885  38.53825898 4.328203e-10
    ## 38 DV1 C E - B F  1.0041688093 0.05239777 553.4885  19.16434113 4.328203e-10
    ## 39 DV1 C E - C F -0.0292201860 0.05153241 472.9528  -0.56702546 9.997406e-01
    ## 40 DV1 A F - B F -1.0151501623 0.05154774 472.9164 -19.69339850 3.020106e-11
    ## 41 DV1 A F - C F -2.0485391576 0.05154774 472.9164 -39.74062112 3.020106e-11
    ## 42 DV1 B F - C F -1.0333889953 0.05154774 472.9164 -20.04722261 3.020106e-11
    ## 43 DV2     A - B  0.0479519981 0.03018140 158.0000   1.58879309 2.534586e-01
    ## 44 DV2     A - C  0.0091815180 0.03018140 158.0000   0.30421115 9.502826e-01
    ## 45 DV2     B - C -0.0387704800 0.03018140 158.0000  -1.28458195 4.059592e-01
    ## 46 DV2     D - E  0.0188734694 0.03051763 158.0000   0.61844486 8.102461e-01
    ## 47 DV2     D - F -0.0347216147 0.03051763 158.0000  -1.13775605 4.923455e-01
    ## 48 DV2     E - F -0.0535950840 0.03051763 158.0000  -1.75620091 1.878610e-01
    ## 49 DV2 A D - B D  0.0011955595 0.05202748 473.9783   0.02297938 1.000000e+00
    ## 50 DV2 A D - C D -0.0240057438 0.05202748 473.9783  -0.46140509 9.999455e-01
    ## 51 DV2 A D - A E -0.0474360729 0.05222324 473.8582  -0.90833255 9.924667e-01
    ## 52 DV2 A D - B E  0.0514053968 0.05234705 564.8614   0.98201141 9.874125e-01
    ## 53 DV2 A D - C E  0.0298408999 0.05234705 564.8614   0.57005891 9.997310e-01
    ## 54 DV2 A D - A F -0.0483557728 0.05222324 473.8582  -0.92594348 9.914345e-01
    ## 55 DV2 A D - B F -0.0045368077 0.05234705 564.8614  -0.08666788 1.000000e+00
    ## 56 DV2 A D - C F -0.0740824478 0.05234705 564.8614  -1.41521735 8.918559e-01
    ## 57 DV2 B D - C D -0.0252013032 0.05202748 473.9783  -0.48438448 9.999211e-01
    ## 58 DV2 B D - A E -0.0486316323 0.05234705 564.8614  -0.92902343 9.912641e-01
    ## 59 DV2 B D - B E  0.0502098373 0.05222324 473.8582   0.96144615 9.890141e-01
    ## 60 DV2 B D - C E  0.0286453404 0.05234705 564.8614   0.54721981 9.998020e-01
    ## 61 DV2 B D - A F -0.0495513322 0.05234705 564.8614  -0.94659271 9.901081e-01
    ## 62 DV2 B D - B F -0.0057323672 0.05222324 473.8582  -0.10976659 1.000000e+00
    ## 63 DV2 B D - C F -0.0752780072 0.05234705 564.8614  -1.43805645 8.826715e-01
    ## 64 DV2 C D - A E -0.0234303291 0.05234705 564.8614  -0.44759601 9.999570e-01
    ## 65 DV2 C D - B E  0.0754111406 0.05234705 564.8614   1.44059973 8.816204e-01
    ## 66 DV2 C D - C E  0.0538466437 0.05222324 473.8582   1.03108576 9.827313e-01
    ## 67 DV2 C D - A F -0.0243500290 0.05234705 564.8614  -0.46516529 9.999423e-01
    ## 68 DV2 C D - B F  0.0194689360 0.05234705 564.8614   0.37192043 9.999897e-01
    ## 69 DV2 C D - C F -0.0500767040 0.05222324 473.8582  -0.95889684 9.892040e-01
    ## 70 DV2 A E - B E  0.0988414697 0.05202748 473.9783   1.89979357 6.142402e-01
    ## 71 DV2 A E - C E  0.0772769728 0.05202748 473.9783   1.48531074 8.621149e-01
    ## 72 DV2 A E - A F -0.0009196999 0.05222324 473.8582  -0.01761093 1.000000e+00
    ## 73 DV2 A E - B F  0.0428992651 0.05234705 564.8614   0.81951644 9.962788e-01
    ## 74 DV2 A E - C F -0.0266463749 0.05234705 564.8614  -0.50903302 9.998853e-01
    ## 75 DV2 B E - C E -0.0215644969 0.05202748 473.9783  -0.41448284 9.999761e-01
    ## 76 DV2 B E - A F -0.0997611696 0.05234705 564.8614  -1.90576502 6.100317e-01
    ## 77 DV2 B E - B F -0.0559422046 0.05222324 473.8582  -1.07121274 9.780294e-01
    ## 78 DV2 B E - C F -0.1254878446 0.05234705 564.8614  -2.39722876 2.874034e-01
    ## 79 DV2 C E - A F -0.0781966727 0.05234705 564.8614  -1.49381251 8.583339e-01
    ## 80 DV2 C E - B F -0.0343777077 0.05234705 564.8614  -0.65672679 9.992339e-01
    ## 81 DV2 C E - C F -0.1039233477 0.05222324 473.8582  -1.98998260 5.511505e-01
    ## 82 DV2 A F - B F  0.0438189650 0.05202748 473.9783   0.84222734 9.954928e-01
    ## 83 DV2 A F - C F -0.0257266750 0.05202748 473.9783  -0.49448245 9.999077e-01
    ## 84 DV2 B F - C F -0.0695456400 0.05202748 473.9783  -1.33670979 9.198388e-01
    ## 
    ## $object
    ## $object$DV1
    ## $object$DV1$ANOVA
    ##        Effect DFn DFd          SSn       SSd            F             p p<.05
    ## 1 (Intercept)   1  79 1.033068e+05  8.172377 9.986373e+05 8.512832e-164     *
    ## 2         IV1   2 158 5.006671e+02 17.930125 2.205935e+03 3.643342e-116     *
    ## 3         IV2   2 158 4.504472e-01 17.900158 1.987989e+00  1.403820e-01      
    ## 4     IV1:IV2   4 316 2.462502e-01 32.449806 5.995034e-01  6.632592e-01      
    ## 
    ## $object$DV1$`Mauchly's Test for Sphericity`
    ##    Effect      W[M]      p[M] p<.05[M]
    ## 2     IV1 0.9782102 0.4235025         
    ## 3     IV2 0.9706304 0.3126810         
    ## 4 IV1:IV2 0.8975588 0.4977387         
    ## 
    ## $object$DV1$`Sphericity Corrections`
    ##    Effect       GGe         p[GG] p[GG]<.05       HFe         p[HF] p[HF]<.05
    ## 2     IV1 0.9786749 9.499976e-114         * 1.0032624 3.643342e-116         *
    ## 3     IV2 0.9714684  1.418139e-01           0.9955929  1.406031e-01          
    ## 4 IV1:IV2 0.9505826  6.548731e-01           1.0046403  6.632592e-01          
    ## 
    ## $object$DV1$aov
    ## 
    ## Call:
    ## aov(formula = formula(aov_formula), data = data)
    ## 
    ## Grand Mean: 11.97839
    ## 
    ## Stratum 1: id
    ## 
    ## Terms:
    ##                 Residuals
    ## Sum of Squares   8.172377
    ## Deg. of Freedom        79
    ## 
    ## Residual standard error: 0.321633
    ## 
    ## Stratum 2: id:IV1
    ## 
    ## Terms:
    ##                      IV1 Residuals
    ## Sum of Squares  500.6671   17.9301
    ## Deg. of Freedom        2       158
    ## 
    ## Residual standard error: 0.3368706
    ## Estimated effects may be unbalanced
    ## 
    ## Stratum 3: id:IV2
    ## 
    ## Terms:
    ##                       IV2 Residuals
    ## Sum of Squares   0.450447 17.900158
    ## Deg. of Freedom         2       158
    ## 
    ## Residual standard error: 0.336589
    ## Estimated effects may be unbalanced
    ## 
    ## Stratum 4: id:IV1:IV2
    ## 
    ## Terms:
    ##                  IV1:IV2 Residuals
    ## Sum of Squares   0.24625  32.44981
    ## Deg. of Freedom        4       316
    ## 
    ## Residual standard error: 0.3204517
    ## Estimated effects may be unbalanced
    ## 
    ## $object$DV1$effect_size
    ##    dv etasq partial.etasq omegasq partial.omegasq epsilonsq cohens.f      group      term   sumsq  df  meansq statistic p.value power
    ## 1 DV1 0.014         0.201   0.000           0.001     0.000    0.502         id Residuals   8.172  79   0.103        NA      NA 0.999
    ## 2 DV1 0.866         0.939   0.866           0.871     0.866    3.928     id:IV1       IV1 500.667   2 250.334  2205.935   0.000 1.000
    ## 3 DV1 0.031         0.356   0.003           0.023     0.003    0.743     id:IV1 Residuals  17.930 158   0.113        NA      NA 1.000
    ## 4 DV1 0.001         0.014   0.000           0.003     0.000    0.118     id:IV2       IV2   0.450   2   0.225     1.988   0.140 0.450
    ## 5 DV1 0.031         0.356   0.003           0.022     0.003    0.743     id:IV2 Residuals  17.900 158   0.113        NA      NA 1.000
    ## 6 DV1 0.000         0.008   0.000          -0.002     0.000    0.087 id:IV1:IV2   IV1:IV2   0.246   4   0.062     0.600   0.663 0.200
    ## 7 DV1    NA            NA      NA              NA        NA       NA id:IV1:IV2 Residuals  32.450 316   0.103        NA      NA    NA
    ## 
    ## 
    ## $object$DV2
    ## $object$DV2$ANOVA
    ##        Effect DFn DFd          SSn      SSd            F             p p<.05
    ## 1 (Intercept)   1  79 2.884130e+05 10.46396 2.177439e+06 3.618624e-177     *
    ## 2         IV1   2 158 3.109476e-01 17.27098 1.422320e+00  2.442245e-01      
    ## 3         IV2   2 158 3.547385e-01 17.65793 1.587068e+00  2.077672e-01      
    ## 4     IV1:IV2   4 316 3.513928e-01 34.05105 8.152474e-01  5.161703e-01      
    ## 
    ## $object$DV2$`Mauchly's Test for Sphericity`
    ##    Effect      W[M]       p[M] p<.05[M]
    ## 2     IV1 0.9774644 0.41108985         
    ## 3     IV2 0.9975940 0.91033076         
    ## 4 IV1:IV2 0.8244874 0.09264403         
    ## 
    ## $object$DV2$`Sphericity Corrections`
    ##    Effect       GGe     p[GG] p[GG]<.05       HFe     p[HF] p[HF]<.05
    ## 2     IV1 0.9779610 0.2443691           1.0025025 0.2442245          
    ## 3     IV2 0.9975998 0.2078264           1.0234165 0.2077672          
    ## 4 IV1:IV2 0.9243789 0.5080674           0.9754035 0.5136027          
    ## 
    ## $object$DV2$aov
    ## 
    ## Call:
    ## aov(formula = formula(aov_formula), data = data)
    ## 
    ## Grand Mean: 20.01433
    ## 
    ## Stratum 1: id
    ## 
    ## Terms:
    ##                 Residuals
    ## Sum of Squares   10.46396
    ## Deg. of Freedom        79
    ## 
    ## Residual standard error: 0.3639439
    ## 
    ## Stratum 2: id:IV1
    ## 
    ## Terms:
    ##                       IV1 Residuals
    ## Sum of Squares   0.310948 17.270983
    ## Deg. of Freedom         2       158
    ## 
    ## Residual standard error: 0.3306207
    ## Estimated effects may be unbalanced
    ## 
    ## Stratum 3: id:IV2
    ## 
    ## Terms:
    ##                       IV2 Residuals
    ## Sum of Squares   0.354739 17.657932
    ## Deg. of Freedom         2       158
    ## 
    ## Residual standard error: 0.3343039
    ## Estimated effects may be unbalanced
    ## 
    ## Stratum 4: id:IV1:IV2
    ## 
    ## Terms:
    ##                  IV1:IV2 Residuals
    ## Sum of Squares   0.35139  34.05105
    ## Deg. of Freedom        4       316
    ## 
    ## Residual standard error: 0.3282629
    ## Estimated effects may be unbalanced
    ## 
    ## $object$DV2$effect_size
    ##    dv etasq partial.etasq omegasq partial.omegasq epsilonsq cohens.f      group      term  sumsq  df meansq statistic p.value power
    ## 1 DV2 0.130         0.235   0.024           0.025     0.024    0.554         id Residuals 10.464  79  0.132        NA      NA 1.000
    ## 2 DV2 0.004         0.009   0.001           0.001     0.001    0.096     id:IV1       IV1  0.311   2  0.155     1.422   0.244 0.311
    ## 3 DV2 0.215         0.337   0.003           0.003     0.003    0.712     id:IV1 Residuals 17.271 158  0.109        NA      NA 1.000
    ## 4 DV2 0.004         0.010   0.002           0.002     0.002    0.102     id:IV2       IV2  0.355   2  0.177     1.587   0.208 0.349
    ## 5 DV2 0.219         0.341   0.008           0.008     0.008    0.720     id:IV2 Residuals 17.658 158  0.112        NA      NA 1.000
    ## 6 DV2 0.004         0.010  -0.001          -0.001    -0.001    0.102 id:IV1:IV2   IV1:IV2  0.351   4  0.088     0.815   0.516 0.264
    ## 7 DV2    NA            NA      NA              NA        NA       NA id:IV1:IV2 Residuals 34.051 316  0.108        NA      NA    NA

### Between-subjects with post hocs

``` r
r2
```

    ## $omnibus
    ##    dv      Effect DFn DFd            F             p DFn[L] DFd[L]    SSn[L]   SSd[L]      F[L]      p[L]
    ## 1 DV1 (Intercept)   1  63 8.769438e+04 9.257435e-101      8     63 0.2452461 2.510601 0.7692630 0.6309182
    ## 2 DV1         IV1   2  63 2.113411e+02  1.145871e-28      8     63 0.2452461 2.510601 0.7692630 0.6309182
    ## 3 DV1         IV2   2  63 2.106410e-01  8.106330e-01      8     63 0.2452461 2.510601 0.7692630 0.6309182
    ## 4 DV1     IV1:IV2   4  63 1.148100e+00  3.422948e-01      8     63 0.2452461 2.510601 0.7692630 0.6309182
    ## 5 DV2 (Intercept)   1  63 1.730709e+05 4.686138e-110      8     63 0.1244695 3.617490 0.2709606 0.9730928
    ## 6 DV2         IV1   2  63 8.427785e-01  4.353080e-01      8     63 0.1244695 3.617490 0.2709606 0.9730928
    ## 7 DV2         IV2   2  63 1.342936e+00  2.684480e-01      8     63 0.1244695 3.617490 0.2709606 0.9730928
    ## 8 DV2     IV1:IV2   4  63 7.346831e-01  5.717568e-01      8     63 0.1244695 3.617490 0.2709606 0.9730928
    ## 
    ## $omnibus_effect_size
    ##    dv etasq partial.etasq omegasq partial.omegasq epsilonsq cohens.f      term  sumsq df meansq statistic p.value power
    ## 1 DV1 0.877         0.887   0.872           0.872     0.874    2.799       IV1 50.678  2 25.339   246.757   0.000 1.000
    ## 2 DV1 0.001         0.006  -0.003          -0.023    -0.003    0.080       IV2  0.042  2  0.021     0.202   0.817 0.082
    ## 3 DV1 0.010         0.082   0.003           0.022     0.003    0.299   IV1:IV2  0.578  4  0.144     1.406   0.242 0.444
    ## 4 DV1    NA            NA      NA              NA        NA       NA Residuals  6.469 63  0.103        NA      NA    NA
    ## 5 DV2 0.027         0.030  -0.001          -0.001    -0.001    0.175       IV1  0.279  2  0.139     0.960   0.388 0.218
    ## 6 DV2 0.042         0.045   0.013           0.013     0.014    0.217       IV2  0.431  2  0.215     1.484   0.235 0.318
    ## 7 DV2 0.050         0.054  -0.006          -0.006    -0.006    0.239   IV1:IV2  0.521  4  0.130     0.897   0.471 0.289
    ## 8 DV2    NA            NA      NA              NA        NA       NA Residuals  9.148 63  0.145        NA      NA    NA
    ## 
    ## $post_hoc
    ##     dv  contrast     estimate         SE df       t.ratio      p.value
    ## 1  DV1     A - B -1.050355808 0.09250552 63 -11.354519827 1.533518e-11
    ## 2  DV1     A - C -2.054856236 0.09250552 63 -22.213335434 1.532208e-11
    ## 3  DV1     B - C -1.004500429 0.09250552 63 -10.858815607 1.534162e-11
    ## 4  DV1     D - E  0.057962277 0.09250552 63   0.626581794 8.061123e-01
    ## 5  DV1     D - F  0.037727636 0.09250552 63   0.407841977 9.125256e-01
    ## 6  DV1     E - F -0.020234641 0.09250552 63  -0.218739818 9.739788e-01
    ## 7  DV1 A D - B D -1.191189425 0.16022427 63  -7.434513148 1.238088e-08
    ## 8  DV1 A D - C D -2.104196527 0.16022427 63 -13.132820371 1.532563e-11
    ## 9  DV1 A D - A E -0.078716959 0.16022427 63  -0.491292365 9.998991e-01
    ## 10 DV1 A D - B E -0.882587299 0.16022427 63  -5.508449575 2.430761e-05
    ## 11 DV1 A D - C E -2.160194861 0.16022427 63 -13.482320076 1.532408e-11
    ## 12 DV1 A D - A F -0.015767036 0.16022427 63  -0.098406040 1.000000e+00
    ## 13 DV1 A D - B F -1.171774693 0.16022427 63  -7.313340919 2.013442e-08
    ## 14 DV1 A D - C F -1.994661316 0.16022427 63 -12.449183535 1.533207e-11
    ## 15 DV1 B D - C D -0.913007102 0.16022427 63  -5.698307224 1.179563e-05
    ## 16 DV1 B D - A E  1.112472466 0.16022427 63   6.943220783 8.866858e-08
    ## 17 DV1 B D - B E  0.308602125 0.16022427 63   1.926063572 5.988353e-01
    ## 18 DV1 B D - C E -0.969005436 0.16022427 63  -6.047806928 3.056266e-06
    ## 19 DV1 B D - A F  1.175422389 0.16022427 63   7.336107108 1.837672e-08
    ## 20 DV1 B D - B F  0.019414732 0.16022427 63   0.121172229 1.000000e+00
    ## 21 DV1 B D - C F -0.803471891 0.16022427 63  -5.014670387 1.525038e-04
    ## 22 DV1 C D - A E  2.025479568 0.16022427 63  12.641528006 1.532963e-11
    ## 23 DV1 C D - B E  1.221609228 0.16022427 63   7.624370796 5.778997e-09
    ## 24 DV1 C D - C E -0.055998334 0.16022427 63  -0.349499705 9.999926e-01
    ## 25 DV1 C D - A F  2.088429492 0.16022427 63  13.034414331 1.532630e-11
    ## 26 DV1 C D - B F  0.932421834 0.16022427 63   5.819479452 7.404929e-06
    ## 27 DV1 C D - C F  0.109535211 0.16022427 63   0.683636836 9.988389e-01
    ## 28 DV1 A E - B E -0.803870340 0.16022427 63  -5.017157210 1.511277e-04
    ## 29 DV1 A E - C E -2.081477902 0.16022427 63 -12.991027711 1.532652e-11
    ## 30 DV1 A E - A F  0.062949924 0.16022427 63   0.392886325 9.999817e-01
    ## 31 DV1 A E - B F -1.093057734 0.16022427 63  -6.822048554 1.438296e-07
    ## 32 DV1 A E - C F -1.915944356 0.16022427 63 -11.957891170 1.534028e-11
    ## 33 DV1 B E - C E -1.277607562 0.16022427 63  -7.973870501 1.428359e-09
    ## 34 DV1 B E - A F  0.866820264 0.16022427 63   5.410043535 3.523959e-05
    ## 35 DV1 B E - B F -0.289187394 0.16022427 63  -1.804891344 6.787930e-01
    ## 36 DV1 B E - C F -1.112074016 0.16022427 63  -6.940733960 8.955411e-08
    ## 37 DV1 C E - A F  2.144427826 0.16022427 63  13.383914036 1.532408e-11
    ## 38 DV1 C E - B F  0.988420168 0.16022427 63   6.168979157 1.903995e-06
    ## 39 DV1 C E - C F  0.165533546 0.16022427 63   1.033136541 9.810420e-01
    ## 40 DV1 A F - B F -1.156007658 0.16022427 63  -7.214934879 2.987801e-08
    ## 41 DV1 A F - C F -1.978894280 0.16022427 63 -12.350777495 1.533340e-11
    ## 42 DV1 B F - C F -0.822886622 0.16022427 63  -5.135842616 9.782482e-05
    ## 43 DV2     A - B  0.050504909 0.11000099 63   0.459131419 8.905159e-01
    ## 44 DV2     A - C -0.099315581 0.11000099 63  -0.902860829 6.405194e-01
    ## 45 DV2     B - C -0.149820490 0.11000099 63  -1.361992248 3.668921e-01
    ## 46 DV2     D - E  0.141460116 0.11000099 63   1.285989529 4.082870e-01
    ## 47 DV2     D - F -0.038484274 0.11000099 63  -0.349853903 9.348293e-01
    ## 48 DV2     E - F -0.179944390 0.11000099 63  -1.635843432 2.382939e-01
    ## 49 DV2 A D - B D -0.030009913 0.19052730 63  -0.157509781 1.000000e+00
    ## 50 DV2 A D - C D  0.001161528 0.19052730 63   0.006096386 1.000000e+00
    ## 51 DV2 A D - A E  0.262997836 0.19052730 63   1.380368279 9.010068e-01
    ## 52 DV2 A D - B E  0.158473323 0.19052730 63   0.831761780 9.954105e-01
    ## 53 DV2 A D - C E -0.025939196 0.19052730 63  -0.136144252 1.000000e+00
    ## 54 DV2 A D - A F -0.140059706 0.19052730 63  -0.735116224 9.980528e-01
    ## 55 DV2 A D - B F  0.145989445 0.19052730 63   0.766239002 9.973946e-01
    ## 56 DV2 A D - C F -0.150230946 0.19052730 63  -0.788500908 9.968204e-01
    ## 57 DV2 B D - C D  0.031171441 0.19052730 63   0.163606167 1.000000e+00
    ## 58 DV2 B D - A E  0.293007748 0.19052730 63   1.537878060 8.332417e-01
    ## 59 DV2 B D - B E  0.188483235 0.19052730 63   0.989271561 9.855781e-01
    ## 60 DV2 B D - C E  0.004070717 0.19052730 63   0.021365529 1.000000e+00
    ## 61 DV2 B D - A F -0.110049794 0.19052730 63  -0.577606443 9.996607e-01
    ## 62 DV2 B D - B F  0.175999358 0.19052730 63   0.923748783 9.907408e-01
    ## 63 DV2 B D - C F -0.120221033 0.19052730 63  -0.630991127 9.993501e-01
    ## 64 DV2 C D - A E  0.261836308 0.19052730 63   1.374271893 9.032187e-01
    ## 65 DV2 C D - B E  0.157311795 0.19052730 63   0.825665393 9.956351e-01
    ## 66 DV2 C D - C E -0.027100724 0.19052730 63  -0.142240638 1.000000e+00
    ## 67 DV2 C D - A F -0.141221234 0.19052730 63  -0.741212610 9.979360e-01
    ## 68 DV2 C D - B F  0.144827917 0.19052730 63   0.760142615 9.975362e-01
    ## 69 DV2 C D - C F -0.151392474 0.19052730 63  -0.794597294 9.966463e-01
    ## 70 DV2 A E - B E -0.104524513 0.19052730 63  -0.548606499 9.997687e-01
    ## 71 DV2 A E - C E -0.288937032 0.19052730 63  -1.516512530 8.436009e-01
    ## 72 DV2 A E - A F -0.403057542 0.19052730 63  -2.115484503 4.724929e-01
    ## 73 DV2 A E - B F -0.117008391 0.19052730 63  -0.614129277 9.994669e-01
    ## 74 DV2 A E - C F -0.413228782 0.19052730 63  -2.168869187 4.380404e-01
    ## 75 DV2 B E - C E -0.184412519 0.19052730 63  -0.967906031 9.874591e-01
    ## 76 DV2 B E - A F -0.298533029 0.19052730 63  -1.566878004 8.186293e-01
    ## 77 DV2 B E - B F -0.012483878 0.19052730 63  -0.065522778 1.000000e+00
    ## 78 DV2 B E - C F -0.308704269 0.19052730 63  -1.620262687 7.901541e-01
    ## 79 DV2 C E - A F -0.114120510 0.19052730 63  -0.598971972 9.995563e-01
    ## 80 DV2 C E - B F  0.171928641 0.19052730 63   0.902383253 9.920642e-01
    ## 81 DV2 C E - C F -0.124291750 0.19052730 63  -0.652356656 9.991719e-01
    ## 82 DV2 A F - B F  0.286049151 0.19052730 63   1.501355226 8.507352e-01
    ## 83 DV2 A F - C F -0.010171239 0.19052730 63  -0.053384684 1.000000e+00
    ## 84 DV2 B F - C F -0.296220391 0.19052730 63  -1.554739909 8.248214e-01
    ## 
    ## $object
    ## $object$DV1
    ## $object$DV1$ANOVA
    ##        Effect DFn DFd            F             p p<.05
    ## 1 (Intercept)   1  63 87694.375497 9.257435e-101     *
    ## 2         IV1   2  63   211.341062  1.145871e-28     *
    ## 3         IV2   2  63     0.210641  8.106330e-01      
    ## 4     IV1:IV2   4  63     1.148100  3.422948e-01      
    ## 
    ## $object$DV1$`Levene's Test for Homogeneity of Variance`
    ##        Effect DFn[L] DFd[L]    SSn[L]   SSd[L]     F[L]      p[L] p<.05[L]
    ## 1 (Intercept)      8     63 0.2452461 2.510601 0.769263 0.6309182         
    ## 2         IV1      8     63 0.2452461 2.510601 0.769263 0.6309182         
    ## 3         IV2      8     63 0.2452461 2.510601 0.769263 0.6309182         
    ## 4     IV1:IV2      8     63 0.2452461 2.510601 0.769263 0.6309182         
    ## 
    ## $object$DV1$aov
    ## Call:
    ##    aov(formula = formula(aov_formula), data = data)
    ## 
    ## Terms:
    ##                      IV1      IV2  IV1:IV2 Residuals
    ## Sum of Squares  50.67762  0.04154  0.57762   6.46930
    ## Deg. of Freedom        2        2        4        63
    ## 
    ## Residual standard error: 0.3204485
    ## Estimated effects may be unbalanced
    ## 
    ## $object$DV1$effect_size
    ##          dv etasq partial.etasq omegasq partial.omegasq epsilonsq cohens.f      term  sumsq df meansq statistic p.value power
    ## IV1     DV1 0.877         0.887   0.872           0.872     0.874    2.799       IV1 50.678  2 25.339   246.757   0.000 1.000
    ## IV2     DV1 0.001         0.006  -0.003          -0.023    -0.003    0.080       IV2  0.042  2  0.021     0.202   0.817 0.082
    ## IV1:IV2 DV1 0.010         0.082   0.003           0.022     0.003    0.299   IV1:IV2  0.578  4  0.144     1.406   0.242 0.444
    ## 1       DV1    NA            NA      NA              NA        NA       NA Residuals  6.469 63  0.103        NA      NA    NA
    ## 
    ## 
    ## $object$DV2
    ## $object$DV2$ANOVA
    ##        Effect DFn DFd            F             p p<.05
    ## 1 (Intercept)   1  63 1.730709e+05 4.686138e-110     *
    ## 2         IV1   2  63 8.427785e-01  4.353080e-01      
    ## 3         IV2   2  63 1.342936e+00  2.684480e-01      
    ## 4     IV1:IV2   4  63 7.346831e-01  5.717568e-01      
    ## 
    ## $object$DV2$`Levene's Test for Homogeneity of Variance`
    ##        Effect DFn[L] DFd[L]    SSn[L]  SSd[L]      F[L]      p[L] p<.05[L]
    ## 1 (Intercept)      8     63 0.1244695 3.61749 0.2709606 0.9730928         
    ## 2         IV1      8     63 0.1244695 3.61749 0.2709606 0.9730928         
    ## 3         IV2      8     63 0.1244695 3.61749 0.2709606 0.9730928         
    ## 4     IV1:IV2      8     63 0.1244695 3.61749 0.2709606 0.9730928         
    ## 
    ## $object$DV2$aov
    ## Call:
    ##    aov(formula = formula(aov_formula), data = data)
    ## 
    ## Terms:
    ##                      IV1      IV2  IV1:IV2 Residuals
    ## Sum of Squares  0.278884 0.430976 0.521024  9.147764
    ## Deg. of Freedom        2        2        4        63
    ## 
    ## Residual standard error: 0.3810546
    ## Estimated effects may be unbalanced
    ## 
    ## $object$DV2$effect_size
    ##          dv etasq partial.etasq omegasq partial.omegasq epsilonsq cohens.f      term sumsq df meansq statistic p.value power
    ## IV1     DV2 0.027         0.030  -0.001          -0.001    -0.001    0.175       IV1 0.279  2  0.139     0.960   0.388 0.218
    ## IV2     DV2 0.042         0.045   0.013           0.013     0.014    0.217       IV2 0.431  2  0.215     1.484   0.235 0.318
    ## IV1:IV2 DV2 0.050         0.054  -0.006          -0.006    -0.006    0.239   IV1:IV2 0.521  4  0.130     0.897   0.471 0.289
    ## 1       DV2    NA            NA      NA              NA        NA       NA Residuals 9.148 63  0.145        NA      NA    NA

### Between-subjects with `post_hoc_test = FALSE`

No Excel file is written here, so r3 has the same tables as r2.

``` r
r3
```

    ## $omnibus
    ##    dv      Effect DFn DFd            F             p DFn[L] DFd[L]    SSn[L]   SSd[L]      F[L]      p[L]
    ## 1 DV1 (Intercept)   1  63 8.769438e+04 9.257435e-101      8     63 0.2452461 2.510601 0.7692630 0.6309182
    ## 2 DV1         IV1   2  63 2.113411e+02  1.145871e-28      8     63 0.2452461 2.510601 0.7692630 0.6309182
    ## 3 DV1         IV2   2  63 2.106410e-01  8.106330e-01      8     63 0.2452461 2.510601 0.7692630 0.6309182
    ## 4 DV1     IV1:IV2   4  63 1.148100e+00  3.422948e-01      8     63 0.2452461 2.510601 0.7692630 0.6309182
    ## 5 DV2 (Intercept)   1  63 1.730709e+05 4.686138e-110      8     63 0.1244695 3.617490 0.2709606 0.9730928
    ## 6 DV2         IV1   2  63 8.427785e-01  4.353080e-01      8     63 0.1244695 3.617490 0.2709606 0.9730928
    ## 7 DV2         IV2   2  63 1.342936e+00  2.684480e-01      8     63 0.1244695 3.617490 0.2709606 0.9730928
    ## 8 DV2     IV1:IV2   4  63 7.346831e-01  5.717568e-01      8     63 0.1244695 3.617490 0.2709606 0.9730928
    ## 
    ## $omnibus_effect_size
    ##    dv etasq partial.etasq omegasq partial.omegasq epsilonsq cohens.f      term  sumsq df meansq statistic p.value power
    ## 1 DV1 0.877         0.887   0.872           0.872     0.874    2.799       IV1 50.678  2 25.339   246.757   0.000 1.000
    ## 2 DV1 0.001         0.006  -0.003          -0.023    -0.003    0.080       IV2  0.042  2  0.021     0.202   0.817 0.082
    ## 3 DV1 0.010         0.082   0.003           0.022     0.003    0.299   IV1:IV2  0.578  4  0.144     1.406   0.242 0.444
    ## 4 DV1    NA            NA      NA              NA        NA       NA Residuals  6.469 63  0.103        NA      NA    NA
    ## 5 DV2 0.027         0.030  -0.001          -0.001    -0.001    0.175       IV1  0.279  2  0.139     0.960   0.388 0.218
    ## 6 DV2 0.042         0.045   0.013           0.013     0.014    0.217       IV2  0.431  2  0.215     1.484   0.235 0.318
    ## 7 DV2 0.050         0.054  -0.006          -0.006    -0.006    0.239   IV1:IV2  0.521  4  0.130     0.897   0.471 0.289
    ## 8 DV2    NA            NA      NA              NA        NA       NA Residuals  9.148 63  0.145        NA      NA    NA
    ## 
    ## $post_hoc
    ##     dv  contrast     estimate         SE df       t.ratio      p.value
    ## 1  DV1     A - B -1.050355808 0.09250552 63 -11.354519827 1.533518e-11
    ## 2  DV1     A - C -2.054856236 0.09250552 63 -22.213335434 1.532208e-11
    ## 3  DV1     B - C -1.004500429 0.09250552 63 -10.858815607 1.534162e-11
    ## 4  DV1     D - E  0.057962277 0.09250552 63   0.626581794 8.061123e-01
    ## 5  DV1     D - F  0.037727636 0.09250552 63   0.407841977 9.125256e-01
    ## 6  DV1     E - F -0.020234641 0.09250552 63  -0.218739818 9.739788e-01
    ## 7  DV1 A D - B D -1.191189425 0.16022427 63  -7.434513148 1.238088e-08
    ## 8  DV1 A D - C D -2.104196527 0.16022427 63 -13.132820371 1.532563e-11
    ## 9  DV1 A D - A E -0.078716959 0.16022427 63  -0.491292365 9.998991e-01
    ## 10 DV1 A D - B E -0.882587299 0.16022427 63  -5.508449575 2.430761e-05
    ## 11 DV1 A D - C E -2.160194861 0.16022427 63 -13.482320076 1.532408e-11
    ## 12 DV1 A D - A F -0.015767036 0.16022427 63  -0.098406040 1.000000e+00
    ## 13 DV1 A D - B F -1.171774693 0.16022427 63  -7.313340919 2.013442e-08
    ## 14 DV1 A D - C F -1.994661316 0.16022427 63 -12.449183535 1.533207e-11
    ## 15 DV1 B D - C D -0.913007102 0.16022427 63  -5.698307224 1.179563e-05
    ## 16 DV1 B D - A E  1.112472466 0.16022427 63   6.943220783 8.866858e-08
    ## 17 DV1 B D - B E  0.308602125 0.16022427 63   1.926063572 5.988353e-01
    ## 18 DV1 B D - C E -0.969005436 0.16022427 63  -6.047806928 3.056266e-06
    ## 19 DV1 B D - A F  1.175422389 0.16022427 63   7.336107108 1.837672e-08
    ## 20 DV1 B D - B F  0.019414732 0.16022427 63   0.121172229 1.000000e+00
    ## 21 DV1 B D - C F -0.803471891 0.16022427 63  -5.014670387 1.525038e-04
    ## 22 DV1 C D - A E  2.025479568 0.16022427 63  12.641528006 1.532963e-11
    ## 23 DV1 C D - B E  1.221609228 0.16022427 63   7.624370796 5.778997e-09
    ## 24 DV1 C D - C E -0.055998334 0.16022427 63  -0.349499705 9.999926e-01
    ## 25 DV1 C D - A F  2.088429492 0.16022427 63  13.034414331 1.532630e-11
    ## 26 DV1 C D - B F  0.932421834 0.16022427 63   5.819479452 7.404929e-06
    ## 27 DV1 C D - C F  0.109535211 0.16022427 63   0.683636836 9.988389e-01
    ## 28 DV1 A E - B E -0.803870340 0.16022427 63  -5.017157210 1.511277e-04
    ## 29 DV1 A E - C E -2.081477902 0.16022427 63 -12.991027711 1.532652e-11
    ## 30 DV1 A E - A F  0.062949924 0.16022427 63   0.392886325 9.999817e-01
    ## 31 DV1 A E - B F -1.093057734 0.16022427 63  -6.822048554 1.438296e-07
    ## 32 DV1 A E - C F -1.915944356 0.16022427 63 -11.957891170 1.534028e-11
    ## 33 DV1 B E - C E -1.277607562 0.16022427 63  -7.973870501 1.428359e-09
    ## 34 DV1 B E - A F  0.866820264 0.16022427 63   5.410043535 3.523959e-05
    ## 35 DV1 B E - B F -0.289187394 0.16022427 63  -1.804891344 6.787930e-01
    ## 36 DV1 B E - C F -1.112074016 0.16022427 63  -6.940733960 8.955411e-08
    ## 37 DV1 C E - A F  2.144427826 0.16022427 63  13.383914036 1.532408e-11
    ## 38 DV1 C E - B F  0.988420168 0.16022427 63   6.168979157 1.903995e-06
    ## 39 DV1 C E - C F  0.165533546 0.16022427 63   1.033136541 9.810420e-01
    ## 40 DV1 A F - B F -1.156007658 0.16022427 63  -7.214934879 2.987801e-08
    ## 41 DV1 A F - C F -1.978894280 0.16022427 63 -12.350777495 1.533340e-11
    ## 42 DV1 B F - C F -0.822886622 0.16022427 63  -5.135842616 9.782482e-05
    ## 43 DV2     A - B  0.050504909 0.11000099 63   0.459131419 8.905159e-01
    ## 44 DV2     A - C -0.099315581 0.11000099 63  -0.902860829 6.405194e-01
    ## 45 DV2     B - C -0.149820490 0.11000099 63  -1.361992248 3.668921e-01
    ## 46 DV2     D - E  0.141460116 0.11000099 63   1.285989529 4.082870e-01
    ## 47 DV2     D - F -0.038484274 0.11000099 63  -0.349853903 9.348293e-01
    ## 48 DV2     E - F -0.179944390 0.11000099 63  -1.635843432 2.382939e-01
    ## 49 DV2 A D - B D -0.030009913 0.19052730 63  -0.157509781 1.000000e+00
    ## 50 DV2 A D - C D  0.001161528 0.19052730 63   0.006096386 1.000000e+00
    ## 51 DV2 A D - A E  0.262997836 0.19052730 63   1.380368279 9.010068e-01
    ## 52 DV2 A D - B E  0.158473323 0.19052730 63   0.831761780 9.954105e-01
    ## 53 DV2 A D - C E -0.025939196 0.19052730 63  -0.136144252 1.000000e+00
    ## 54 DV2 A D - A F -0.140059706 0.19052730 63  -0.735116224 9.980528e-01
    ## 55 DV2 A D - B F  0.145989445 0.19052730 63   0.766239002 9.973946e-01
    ## 56 DV2 A D - C F -0.150230946 0.19052730 63  -0.788500908 9.968204e-01
    ## 57 DV2 B D - C D  0.031171441 0.19052730 63   0.163606167 1.000000e+00
    ## 58 DV2 B D - A E  0.293007748 0.19052730 63   1.537878060 8.332417e-01
    ## 59 DV2 B D - B E  0.188483235 0.19052730 63   0.989271561 9.855781e-01
    ## 60 DV2 B D - C E  0.004070717 0.19052730 63   0.021365529 1.000000e+00
    ## 61 DV2 B D - A F -0.110049794 0.19052730 63  -0.577606443 9.996607e-01
    ## 62 DV2 B D - B F  0.175999358 0.19052730 63   0.923748783 9.907408e-01
    ## 63 DV2 B D - C F -0.120221033 0.19052730 63  -0.630991127 9.993501e-01
    ## 64 DV2 C D - A E  0.261836308 0.19052730 63   1.374271893 9.032187e-01
    ## 65 DV2 C D - B E  0.157311795 0.19052730 63   0.825665393 9.956351e-01
    ## 66 DV2 C D - C E -0.027100724 0.19052730 63  -0.142240638 1.000000e+00
    ## 67 DV2 C D - A F -0.141221234 0.19052730 63  -0.741212610 9.979360e-01
    ## 68 DV2 C D - B F  0.144827917 0.19052730 63   0.760142615 9.975362e-01
    ## 69 DV2 C D - C F -0.151392474 0.19052730 63  -0.794597294 9.966463e-01
    ## 70 DV2 A E - B E -0.104524513 0.19052730 63  -0.548606499 9.997687e-01
    ## 71 DV2 A E - C E -0.288937032 0.19052730 63  -1.516512530 8.436009e-01
    ## 72 DV2 A E - A F -0.403057542 0.19052730 63  -2.115484503 4.724929e-01
    ## 73 DV2 A E - B F -0.117008391 0.19052730 63  -0.614129277 9.994669e-01
    ## 74 DV2 A E - C F -0.413228782 0.19052730 63  -2.168869187 4.380404e-01
    ## 75 DV2 B E - C E -0.184412519 0.19052730 63  -0.967906031 9.874591e-01
    ## 76 DV2 B E - A F -0.298533029 0.19052730 63  -1.566878004 8.186293e-01
    ## 77 DV2 B E - B F -0.012483878 0.19052730 63  -0.065522778 1.000000e+00
    ## 78 DV2 B E - C F -0.308704269 0.19052730 63  -1.620262687 7.901541e-01
    ## 79 DV2 C E - A F -0.114120510 0.19052730 63  -0.598971972 9.995563e-01
    ## 80 DV2 C E - B F  0.171928641 0.19052730 63   0.902383253 9.920642e-01
    ## 81 DV2 C E - C F -0.124291750 0.19052730 63  -0.652356656 9.991719e-01
    ## 82 DV2 A F - B F  0.286049151 0.19052730 63   1.501355226 8.507352e-01
    ## 83 DV2 A F - C F -0.010171239 0.19052730 63  -0.053384684 1.000000e+00
    ## 84 DV2 B F - C F -0.296220391 0.19052730 63  -1.554739909 8.248214e-01
    ## 
    ## $object
    ## $object$DV1
    ## $object$DV1$ANOVA
    ##        Effect DFn DFd            F             p p<.05
    ## 1 (Intercept)   1  63 87694.375497 9.257435e-101     *
    ## 2         IV1   2  63   211.341062  1.145871e-28     *
    ## 3         IV2   2  63     0.210641  8.106330e-01      
    ## 4     IV1:IV2   4  63     1.148100  3.422948e-01      
    ## 
    ## $object$DV1$`Levene's Test for Homogeneity of Variance`
    ##        Effect DFn[L] DFd[L]    SSn[L]   SSd[L]     F[L]      p[L] p<.05[L]
    ## 1 (Intercept)      8     63 0.2452461 2.510601 0.769263 0.6309182         
    ## 2         IV1      8     63 0.2452461 2.510601 0.769263 0.6309182         
    ## 3         IV2      8     63 0.2452461 2.510601 0.769263 0.6309182         
    ## 4     IV1:IV2      8     63 0.2452461 2.510601 0.769263 0.6309182         
    ## 
    ## $object$DV1$aov
    ## Call:
    ##    aov(formula = formula(aov_formula), data = data)
    ## 
    ## Terms:
    ##                      IV1      IV2  IV1:IV2 Residuals
    ## Sum of Squares  50.67762  0.04154  0.57762   6.46930
    ## Deg. of Freedom        2        2        4        63
    ## 
    ## Residual standard error: 0.3204485
    ## Estimated effects may be unbalanced
    ## 
    ## $object$DV1$effect_size
    ##          dv etasq partial.etasq omegasq partial.omegasq epsilonsq cohens.f      term  sumsq df meansq statistic p.value power
    ## IV1     DV1 0.877         0.887   0.872           0.872     0.874    2.799       IV1 50.678  2 25.339   246.757   0.000 1.000
    ## IV2     DV1 0.001         0.006  -0.003          -0.023    -0.003    0.080       IV2  0.042  2  0.021     0.202   0.817 0.082
    ## IV1:IV2 DV1 0.010         0.082   0.003           0.022     0.003    0.299   IV1:IV2  0.578  4  0.144     1.406   0.242 0.444
    ## 1       DV1    NA            NA      NA              NA        NA       NA Residuals  6.469 63  0.103        NA      NA    NA
    ## 
    ## 
    ## $object$DV2
    ## $object$DV2$ANOVA
    ##        Effect DFn DFd            F             p p<.05
    ## 1 (Intercept)   1  63 1.730709e+05 4.686138e-110     *
    ## 2         IV1   2  63 8.427785e-01  4.353080e-01      
    ## 3         IV2   2  63 1.342936e+00  2.684480e-01      
    ## 4     IV1:IV2   4  63 7.346831e-01  5.717568e-01      
    ## 
    ## $object$DV2$`Levene's Test for Homogeneity of Variance`
    ##        Effect DFn[L] DFd[L]    SSn[L]  SSd[L]      F[L]      p[L] p<.05[L]
    ## 1 (Intercept)      8     63 0.1244695 3.61749 0.2709606 0.9730928         
    ## 2         IV1      8     63 0.1244695 3.61749 0.2709606 0.9730928         
    ## 3         IV2      8     63 0.1244695 3.61749 0.2709606 0.9730928         
    ## 4     IV1:IV2      8     63 0.1244695 3.61749 0.2709606 0.9730928         
    ## 
    ## $object$DV2$aov
    ## Call:
    ##    aov(formula = formula(aov_formula), data = data)
    ## 
    ## Terms:
    ##                      IV1      IV2  IV1:IV2 Residuals
    ## Sum of Squares  0.278884 0.430976 0.521024  9.147764
    ## Deg. of Freedom        2        2        4        63
    ## 
    ## Residual standard error: 0.3810546
    ## Estimated effects may be unbalanced
    ## 
    ## $object$DV2$effect_size
    ##          dv etasq partial.etasq omegasq partial.omegasq epsilonsq cohens.f      term sumsq df meansq statistic p.value power
    ## IV1     DV2 0.027         0.030  -0.001          -0.001    -0.001    0.175       IV1 0.279  2  0.139     0.960   0.388 0.218
    ## IV2     DV2 0.042         0.045   0.013           0.013     0.014    0.217       IV2 0.431  2  0.215     1.484   0.235 0.318
    ## IV1:IV2 DV2 0.050         0.054  -0.006          -0.006    -0.006    0.239   IV1:IV2 0.521  4  0.130     0.897   0.471 0.289
    ## 1       DV2    NA            NA      NA              NA        NA       NA Residuals 9.148 63  0.145        NA      NA    NA

### Within-subjects with covariates

DV3 and DV4 are unrelated to DV1 (r = .000 and .012), so adjusting for
them should change little. Yet for DV1 the sum of squares of IV1 falls
from 500.7 in r1 to 296.7, its error sum of squares rises from 17.9 to
52.0, and the difference A - B shrinks from -1.04 to -0.80.

The reason is that
[`ez::ezANOVA()`](https://rdrr.io/pkg/ez/man/ezANOVA.html) fits the
slope b of a within-subjects covariate for each subject, on the cell
means of that subject. The nine means differ mainly because of IV1, so
the slope picks up a part of this effect by chance, and the adjustment
removes it. With k cells per subject, each covariate removes 1/(k-1) of
the effects on average, here 1/8, whether or not it is related to the
outcome.

The effects in r4 are therefore too small. Use within-subjects
covariates only when they explain much of the outcome, and compare the
results with those without covariates. A mixed model with one slope for
all subjects,
`lme4::lmer(DV1 ~ IV1 * IV2 + DV3 + DV4 + (1 | id), data = df)`, keeps
the difference A - B at -1.04.

``` r
r4
```

    ## $omnibus
    ##    dv      Effect DFn DFd          SSn       SSd            F             p      W[M]      p[M]       GGe        p[GG]       HFe        p[HF]
    ## 1 DV1         IV1   2 158 2.967359e+02 51.994548 4.508575e+02  5.057923e-66 0.9760229 0.3880964 0.9765843 1.528332e-64 1.0010372 5.057923e-66
    ## 2 DV1         IV2   2 158 1.220871e-01 32.927608 2.929118e-01  7.464922e-01 0.9705123 0.3112011 0.9713569 7.401368e-01 0.9954744 7.455025e-01
    ## 3 DV1     IV1:IV2   4 316 1.340495e-01 76.447415 1.385254e-01  9.678921e-01 0.9255343 0.7409047 0.9624972 9.645320e-01 1.0179609 9.678921e-01
    ## 4 DV1 (Intercept)   1  79 1.033068e+05  8.172377 9.986373e+05 8.512832e-164        NA        NA        NA           NA        NA           NA
    ## 5 DV2         IV1   2 158 3.637383e-01 14.559097 1.973702e+00  1.423523e-01 0.9984852 0.9425907 0.9984875 1.424273e-01 1.0243623 1.423523e-01
    ## 6 DV2         IV2   2 158 5.024354e-01 14.002782 2.834608e+00  6.173293e-02 0.9921089 0.7342007 0.9921707 6.218041e-02 1.0176327 6.173293e-02
    ## 7 DV2     IV1:IV2   4 316 6.144287e-01 26.034286 1.864459e+00  1.164553e-01 0.8436821 0.1556243 0.9308177 1.216442e-01 0.9825801 1.177405e-01
    ## 8 DV2 (Intercept)   1  79 2.884130e+05 10.463958 2.177439e+06 3.618624e-177        NA        NA        NA           NA        NA           NA
    ## 
    ## $omnibus_effect_size
    ##     dv etasq partial.etasq omegasq partial.omegasq epsilonsq cohens.f      group      term   sumsq  df  meansq statistic p.value power
    ## 1  DV1 0.018         0.097  -0.023          -0.067    -0.023    0.327         id Residuals   8.172  79   0.103        NA      NA 0.800
    ## 2  DV1 0.636         0.795   0.635           0.630     0.635    1.970     id:IV1       IV1 296.736   2 148.368   450.858   0.000 1.000
    ## 3  DV1 0.111         0.405   0.030           0.073     0.030    0.825     id:IV1 Residuals  51.995 158   0.329        NA      NA 1.000
    ## 4  DV1 0.000         0.002  -0.001          -0.002    -0.001    0.040     id:IV2       IV2   0.122   2   0.061     0.293   0.746 0.090
    ## 5  DV1 0.071         0.301  -0.011          -0.031    -0.011    0.656     id:IV2 Residuals  32.928 158   0.208        NA      NA 1.000
    ## 6  DV1 0.000         0.002  -0.002          -0.005    -0.002    0.042 id:IV1:IV2   IV1:IV2   0.134   4   0.034     0.139   0.968 0.079
    ## 7  DV1    NA            NA      NA              NA        NA       NA id:IV1:IV2 Residuals  76.447 316   0.242        NA      NA    NA
    ## 8  DV2 0.157         0.287   0.059           0.063     0.059    0.634         id Residuals  10.464  79   0.132        NA      NA 1.000
    ## 9  DV2 0.005         0.014   0.003           0.003     0.003    0.118     id:IV1       IV1   0.364   2   0.182     1.974   0.142 0.453
    ## 10 DV2 0.219         0.359   0.023           0.025     0.023    0.748     id:IV1 Residuals  14.559 158   0.092        NA      NA 1.000
    ## 11 DV2 0.008         0.019   0.005           0.006     0.005    0.139     id:IV2       IV2   0.502   2   0.251     2.835   0.062 0.591
    ## 12 DV2 0.210         0.350   0.015           0.016     0.015    0.733     id:IV2 Residuals  14.003 158   0.089        NA      NA 1.000
    ## 13 DV2 0.009         0.023   0.004           0.005     0.004    0.154 id:IV1:IV2   IV1:IV2   0.614   4   0.154     1.864   0.116 0.571
    ## 14 DV2    NA            NA      NA              NA        NA       NA id:IV1:IV2 Residuals  26.034 316   0.082        NA      NA    NA
    ## 
    ## $post_hoc
    ##     dv  contrast      estimate         SE       df       t.ratio      p.value
    ## 1  DV1     A - B -0.8027747423 0.05236725 158.0000 -15.329710782 1.465494e-14
    ## 2  DV1     A - C -1.5723970223 0.05236725 158.0000 -30.026345269 1.465494e-14
    ## 3  DV1     B - C -0.7696222800 0.05236725 158.0000 -14.696634487 1.465494e-14
    ## 4  DV1     D - E  0.0318604796 0.04167359 158.0000   0.764524457 7.252796e-01
    ## 5  DV1     D - F  0.0172444149 0.04167359 158.0000   0.413797190 9.099986e-01
    ## 6  DV1     E - F -0.0146160647 0.04167359 158.0000  -0.350727266 9.344736e-01
    ## 7  DV1 A D - B D -0.7661149523 0.08230653 463.3477  -9.308069941 7.581713e-12
    ## 8  DV1 A D - C D -1.5657766104 0.08230653 463.3477 -19.023722430 7.498113e-12
    ## 9  DV1 A D - A E  0.0410791553 0.07595212 471.7877   0.540855927 9.998180e-01
    ## 10 DV1 A D - B E -0.7655066163 0.08059178 530.3134  -9.498569402 3.029837e-10
    ## 11 DV1 A D - C E -1.5118826630 0.08059178 530.3134 -18.759762616 3.029026e-10
    ## 12 DV1 A D - A F  0.0513059410 0.07595212 471.7877   0.675503721 9.990561e-01
    ## 13 DV1 A D - B F -0.7843175620 0.08059178 530.3134  -9.731979629 3.029846e-10
    ## 14 DV1 A D - C F -1.5471466970 0.08059178 530.3134 -19.197326273 3.029026e-10
    ## 15 DV1 B D - C D -0.7996616581 0.08230653 463.3477  -9.715652489 7.580048e-12
    ## 16 DV1 B D - A E  0.8071941077 0.08059178 530.3134  10.015836689 3.029896e-10
    ## 17 DV1 B D - B E  0.0006083361 0.07595212 471.7877   0.008009468 1.000000e+00
    ## 18 DV1 B D - C E -0.7457677107 0.08059178 530.3134  -9.253644851 3.029913e-10
    ## 19 DV1 B D - A F  0.8174208933 0.08059178 530.3134  10.142732827 3.029871e-10
    ## 20 DV1 B D - B F -0.0182026097 0.07595212 471.7877  -0.239659001 9.999997e-01
    ## 21 DV1 B D - C F -0.7810317447 0.08059178 530.3134  -9.691208508 3.029880e-10
    ## 22 DV1 C D - A E  1.6068557658 0.08059178 530.3134  19.938209136 3.029026e-10
    ## 23 DV1 C D - B E  0.8002699942 0.08059178 530.3134   9.929920811 3.029851e-10
    ## 24 DV1 C D - C E  0.0538939474 0.07595212 471.7877   0.709577903 9.986526e-01
    ## 25 DV1 C D - A F  1.6170825515 0.08059178 530.3134  20.065105275 3.029026e-10
    ## 26 DV1 C D - B F  0.7814590485 0.08059178 530.3134   9.696510584 3.029871e-10
    ## 27 DV1 C D - C F  0.0186299134 0.07595212 471.7877   0.245284963 9.999996e-01
    ## 28 DV1 A E - B E -0.8065857716 0.08230653 463.3477  -9.799778418 7.581824e-12
    ## 29 DV1 A E - C E -1.5529618184 0.08230653 463.3477 -18.868026499 7.498113e-12
    ## 30 DV1 A E - A F  0.0102267857 0.07595212 471.7877   0.134647794 1.000000e+00
    ## 31 DV1 A E - B F -0.8253967173 0.08059178 530.3134 -10.241698553 3.029906e-10
    ## 32 DV1 A E - C F -1.5882258524 0.08059178 530.3134 -19.707045196 3.029026e-10
    ## 33 DV1 B E - C E -0.7463760468 0.08230653 463.3477  -9.068248080 7.581935e-12
    ## 34 DV1 B E - A F  0.8168125573 0.08059178 530.3134  10.135184463 3.029884e-10
    ## 35 DV1 B E - B F -0.0188109457 0.07595212 471.7877  -0.247668469 9.999996e-01
    ## 36 DV1 B E - C F -0.7816400808 0.08059178 530.3134  -9.698756871 3.029869e-10
    ## 37 DV1 C E - A F  1.5631886040 0.08059178 530.3134  19.396377678 3.029026e-10
    ## 38 DV1 C E - B F  0.7275651010 0.08059178 530.3134   9.027782987 3.029840e-10
    ## 39 DV1 C E - C F -0.0352640340 0.07595212 471.7877  -0.464292940 9.999429e-01
    ## 40 DV1 A F - B F -0.8356235030 0.08230653 463.3477 -10.152578261 7.581158e-12
    ## 41 DV1 A F - C F -1.5984526380 0.08230653 463.3477 -19.420726495 7.498113e-12
    ## 42 DV1 B F - C F -0.7628291350 0.08230653 463.3477  -9.268148234 7.585044e-12
    ## 43 DV2     A - B  0.0548366590 0.02771074 158.0000   1.978895800 1.207846e-01
    ## 44 DV2     A - C  0.0316692227 0.02771074 158.0000   1.142850294 4.892467e-01
    ## 45 DV2     B - C -0.0231674363 0.02771074 158.0000  -0.836045506 6.812262e-01
    ## 46 DV2     D - E  0.0261463471 0.02717615 158.0000   0.962106214 6.018729e-01
    ## 47 DV2     D - F -0.0381859469 0.02717615 158.0000  -1.405126942 3.407047e-01
    ## 48 DV2     E - F -0.0643322940 0.02717615 158.0000  -2.367233156 4.984965e-02
    ## 49 DV2 A D - B D -0.0085060223 0.04627095 472.6361  -0.183830709 1.000000e+00
    ## 50 DV2 A D - C D -0.0345753709 0.04627095 472.6361  -0.747237040 9.980496e-01
    ## 51 DV2 A D - A E -0.0684037478 0.04595280 473.4262  -1.488565439 8.606342e-01
    ## 52 DV2 A D - B E  0.0484255967 0.04682933 554.3230   1.034086835 9.824421e-01
    ## 53 DV2 A D - C E  0.0553357992 0.04682933 554.3230   1.181648247 9.601594e-01
    ## 54 DV2 A D - A F -0.0732231270 0.04595280 473.4262  -1.593442166 8.082207e-01
    ## 55 DV2 A D - B F -0.0170364721 0.04682933 554.3230  -0.363799163 9.999913e-01
    ## 56 DV2 A D - C F -0.0673796348 0.04682933 554.3230  -1.438833966 8.823405e-01
    ## 57 DV2 B D - C D -0.0260693486 0.04627095 472.6361  -0.563406330 9.997528e-01
    ## 58 DV2 B D - A E -0.0598977255 0.04682933 554.3230  -1.279064247 9.371544e-01
    ## 59 DV2 B D - B E  0.0569316190 0.04595280 473.4262   1.238915164 9.474620e-01
    ## 60 DV2 B D - C E  0.0638418215 0.04682933 554.3230   1.363287016 9.110215e-01
    ## 61 DV2 B D - A F -0.0647171046 0.04682933 554.3230  -1.381977930 9.043924e-01
    ## 62 DV2 B D - B F -0.0085304498 0.04595280 473.4262  -0.185635043 1.000000e+00
    ## 63 DV2 B D - C F -0.0588736125 0.04682933 554.3230  -1.257195198 9.429678e-01
    ## 64 DV2 C D - A E -0.0338283769 0.04682933 554.3230  -0.722375801 9.984724e-01
    ## 65 DV2 C D - B E  0.0830009676 0.04682933 554.3230   1.772414049 7.004779e-01
    ## 66 DV2 C D - C E  0.0899111701 0.04595280 473.4262   1.956598354 5.745727e-01
    ## 67 DV2 C D - A F -0.0386477560 0.04682933 554.3230  -0.825289484 9.960921e-01
    ## 68 DV2 C D - B F  0.0175388988 0.04682933 554.3230   0.374528051 9.999891e-01
    ## 69 DV2 C D - C F -0.0328042639 0.04595280 473.4262  -0.713868685 9.985930e-01
    ## 70 DV2 A E - B E  0.1168293445 0.04627095 472.6361   2.524895936 2.226703e-01
    ## 71 DV2 A E - C E  0.1237395470 0.04627095 472.6361   2.674238058 1.599260e-01
    ## 72 DV2 A E - A F -0.0048193791 0.04595280 473.4262  -0.104876727 1.000000e+00
    ## 73 DV2 A E - B F  0.0513672757 0.04682933 554.3230   1.096903853 9.745899e-01
    ## 74 DV2 A E - C F  0.0010241130 0.04682933 554.3230   0.021869050 1.000000e+00
    ## 75 DV2 B E - C E  0.0069102025 0.04627095 472.6361   0.149342122 1.000000e+00
    ## 76 DV2 B E - A F -0.1216487236 0.04682933 554.3230  -2.597703533 1.898338e-01
    ## 77 DV2 B E - B F -0.0654620688 0.04595280 473.4262  -1.424550208 8.880545e-01
    ## 78 DV2 B E - C F -0.1158052315 0.04682933 554.3230  -2.472920801 2.475251e-01
    ## 79 DV2 C E - A F -0.1285589261 0.04682933 554.3230  -2.745264946 1.346682e-01
    ## 80 DV2 C E - B F -0.0723722713 0.04682933 554.3230  -1.545447410 8.334126e-01
    ## 81 DV2 C E - C F -0.1227154340 0.04595280 473.4262  -2.670467039 1.613277e-01
    ## 82 DV2 A F - B F  0.0561866548 0.04627095 472.6361   1.214296435 9.531982e-01
    ## 83 DV2 A F - C F  0.0058434921 0.04627095 472.6361   0.126288559 1.000000e+00
    ## 84 DV2 B F - C F -0.0503431627 0.04627095 472.6361  -1.088007876 9.757956e-01
    ## 
    ## $object
    ## $object$DV1
    ## $object$DV1$ANOVA
    ##        Effect DFn DFd          SSn       SSd            F             p p<.05
    ## 1 (Intercept)   1  79 1.033068e+05  8.172377 9.986373e+05 8.512832e-164     *
    ## 2         IV1   2 158 2.967359e+02 51.994548 4.508575e+02  5.057923e-66     *
    ## 3         IV2   2 158 1.220871e-01 32.927608 2.929118e-01  7.464922e-01      
    ## 4     IV1:IV2   4 316 1.340495e-01 76.447415 1.385254e-01  9.678921e-01      
    ## 
    ## $object$DV1$`Mauchly's Test for Sphericity`
    ##    Effect      W[M]      p[M] p<.05[M]
    ## 2     IV1 0.9760229 0.3880964         
    ## 3     IV2 0.9705123 0.3112011         
    ## 4 IV1:IV2 0.9255343 0.7409047         
    ## 
    ## $object$DV1$`Sphericity Corrections`
    ##    Effect       GGe        p[GG] p[GG]<.05       HFe        p[HF] p[HF]<.05
    ## 2     IV1 0.9765843 1.528332e-64         * 1.0010372 5.057923e-66         *
    ## 3     IV2 0.9713569 7.401368e-01           0.9954744 7.455025e-01          
    ## 4 IV1:IV2 0.9624972 9.645320e-01           1.0179609 9.678921e-01          
    ## 
    ## $object$DV1$aov
    ## 
    ## Call:
    ## aov(formula = formula(aov_formula), data = data)
    ## 
    ## Grand Mean: 11.97839
    ## 
    ## Stratum 1: id
    ## 
    ## Terms:
    ##                 Residuals
    ## Sum of Squares   8.172377
    ## Deg. of Freedom        79
    ## 
    ## Residual standard error: 0.321633
    ## 
    ## Stratum 2: id:IV1
    ## 
    ## Terms:
    ##                       IV1 Residuals
    ## Sum of Squares  296.73585  51.99455
    ## Deg. of Freedom         2       158
    ## 
    ## Residual standard error: 0.5736544
    ## Estimated effects may be unbalanced
    ## 
    ## Stratum 3: id:IV2
    ## 
    ## Terms:
    ##                      IV2 Residuals
    ## Sum of Squares   0.12209  32.92761
    ## Deg. of Freedom        2       158
    ## 
    ## Residual standard error: 0.4565113
    ## Estimated effects may be unbalanced
    ## 
    ## Stratum 4: id:IV1:IV2
    ## 
    ## Terms:
    ##                  IV1:IV2 Residuals
    ## Sum of Squares   0.13405  76.44741
    ## Deg. of Freedom        4       316
    ## 
    ## Residual standard error: 0.4918559
    ## Estimated effects may be unbalanced
    ## 
    ## $object$DV1$effect_size
    ##    dv etasq partial.etasq omegasq partial.omegasq epsilonsq cohens.f      group      term   sumsq  df  meansq statistic p.value power
    ## 1 DV1 0.018         0.097  -0.023          -0.067    -0.023    0.327         id Residuals   8.172  79   0.103        NA      NA 0.800
    ## 2 DV1 0.636         0.795   0.635           0.630     0.635    1.970     id:IV1       IV1 296.736   2 148.368   450.858   0.000 1.000
    ## 3 DV1 0.111         0.405   0.030           0.073     0.030    0.825     id:IV1 Residuals  51.995 158   0.329        NA      NA 1.000
    ## 4 DV1 0.000         0.002  -0.001          -0.002    -0.001    0.040     id:IV2       IV2   0.122   2   0.061     0.293   0.746 0.090
    ## 5 DV1 0.071         0.301  -0.011          -0.031    -0.011    0.656     id:IV2 Residuals  32.928 158   0.208        NA      NA 1.000
    ## 6 DV1 0.000         0.002  -0.002          -0.005    -0.002    0.042 id:IV1:IV2   IV1:IV2   0.134   4   0.034     0.139   0.968 0.079
    ## 7 DV1    NA            NA      NA              NA        NA       NA id:IV1:IV2 Residuals  76.447 316   0.242        NA      NA    NA
    ## 
    ## 
    ## $object$DV2
    ## $object$DV2$ANOVA
    ##        Effect DFn DFd          SSn      SSd            F             p p<.05
    ## 1 (Intercept)   1  79 2.884130e+05 10.46396 2.177439e+06 3.618624e-177     *
    ## 2         IV1   2 158 3.637383e-01 14.55910 1.973702e+00  1.423523e-01      
    ## 3         IV2   2 158 5.024354e-01 14.00278 2.834608e+00  6.173293e-02      
    ## 4     IV1:IV2   4 316 6.144287e-01 26.03429 1.864459e+00  1.164553e-01      
    ## 
    ## $object$DV2$`Mauchly's Test for Sphericity`
    ##    Effect      W[M]      p[M] p<.05[M]
    ## 2     IV1 0.9984852 0.9425907         
    ## 3     IV2 0.9921089 0.7342007         
    ## 4 IV1:IV2 0.8436821 0.1556243         
    ## 
    ## $object$DV2$`Sphericity Corrections`
    ##    Effect       GGe      p[GG] p[GG]<.05       HFe      p[HF] p[HF]<.05
    ## 2     IV1 0.9984875 0.14242731           1.0243623 0.14235227          
    ## 3     IV2 0.9921707 0.06218041           1.0176327 0.06173293          
    ## 4 IV1:IV2 0.9308177 0.12164418           0.9825801 0.11774049          
    ## 
    ## $object$DV2$aov
    ## 
    ## Call:
    ## aov(formula = formula(aov_formula), data = data)
    ## 
    ## Grand Mean: 20.01433
    ## 
    ## Stratum 1: id
    ## 
    ## Terms:
    ##                 Residuals
    ## Sum of Squares   10.46396
    ## Deg. of Freedom        79
    ## 
    ## Residual standard error: 0.3639439
    ## 
    ## Stratum 2: id:IV1
    ## 
    ## Terms:
    ##                       IV1 Residuals
    ## Sum of Squares   0.363738 14.559097
    ## Deg. of Freedom         2       158
    ## 
    ## Residual standard error: 0.3035559
    ## Estimated effects may be unbalanced
    ## 
    ## Stratum 3: id:IV2
    ## 
    ## Terms:
    ##                       IV2 Residuals
    ## Sum of Squares   0.502435 14.002782
    ## Deg. of Freedom         2       158
    ## 
    ## Residual standard error: 0.2976999
    ## Estimated effects may be unbalanced
    ## 
    ## Stratum 4: id:IV1:IV2
    ## 
    ## Terms:
    ##                   IV1:IV2 Residuals
    ## Sum of Squares   0.614429 26.034286
    ## Deg. of Freedom         4       316
    ## 
    ## Residual standard error: 0.2870313
    ## Estimated effects may be unbalanced
    ## 
    ## $object$DV2$effect_size
    ##    dv etasq partial.etasq omegasq partial.omegasq epsilonsq cohens.f      group      term  sumsq  df meansq statistic p.value power
    ## 1 DV2 0.157         0.287   0.059           0.063     0.059    0.634         id Residuals 10.464  79  0.132        NA      NA 1.000
    ## 2 DV2 0.005         0.014   0.003           0.003     0.003    0.118     id:IV1       IV1  0.364   2  0.182     1.974   0.142 0.453
    ## 3 DV2 0.219         0.359   0.023           0.025     0.023    0.748     id:IV1 Residuals 14.559 158  0.092        NA      NA 1.000
    ## 4 DV2 0.008         0.019   0.005           0.006     0.005    0.139     id:IV2       IV2  0.502   2  0.251     2.835   0.062 0.591
    ## 5 DV2 0.210         0.350   0.015           0.016     0.015    0.733     id:IV2 Residuals 14.003 158  0.089        NA      NA 1.000
    ## 6 DV2 0.009         0.023   0.004           0.005     0.004    0.154 id:IV1:IV2   IV1:IV2  0.614   4  0.154     1.864   0.116 0.571
    ## 7 DV2    NA            NA      NA              NA        NA       NA id:IV1:IV2 Residuals 26.034 316  0.082        NA      NA    NA

## MANOVA

MANOVA (Multivariate Analysis of Variance) extends ANOVA to situations
where you have multiple dependent variables simultaneously. It tests
whether group means differ across a linear combination of DVs, which can
be more powerful than running separate ANOVAs and controls the
family-wise error rate.

`report_manova` wraps R’s `manova` and returns the multivariate test
statistics (Pillai’s trace, Wilks’ lambda, Hotelling-Lawley trace, Roy’s
greatest root) along with approximate F-values and p-values.

Two models are demonstrated:

- `model_factorial`: a 2 × 2 × 2 between-subjects factorial design on
  the `npk` dataset (nitrogen, phosphate and potassium, each applied or
  not, and their effects on crop yield), with two dependent variables:
  the yield and `foo`, an added column of random noise.
- `model_between`: a 2 × 2 between-subjects design in which the two
  dependent variables are random numbers, unrelated to the two
  groupings, serving as a baseline showing near-null results.

``` r
## Set orthogonal contrasts.
op<-options(contrasts=c("contr.helmert","contr.poly"))
```

``` r
set.seed(12345)
model_factorial<-manova(cbind(yield,foo)~N*P*K,within(npk,foo<-rnorm(24)))
df_random <- data.frame(
  outcome_1 = rnorm(24), outcome_2 = rnorm(24),
  group_1 = gl(2, 12), group_2 = gl(2, 6, 24)
)
model_between <- manova(
  cbind(outcome_1, outcome_2) ~ group_1 * group_2,
  data = df_random
)
report_manova(model=model_factorial)
```

    ## [1] "##################################################"
    ## [1] "Pillai, Wilks, Hotelling-Lawley and Roy statistics, sequential (Type I)"
    ## [1] "##################################################"
    ##          Group Df    Statistic     approx F num Df den Df       Pr(>F)             type
    ## 1  (Intercept)  1 9.940436e-01 1251.6599537      2     15 2.052829e-17           Pillai
    ## 2            N  1 2.884240e-01    3.0399844      2     15 7.792193e-02           Pillai
    ## 3            P  1 8.647181e-02    0.7099273      2     15 5.074750e-01           Pillai
    ## 4            K  1 1.691822e-01    1.5272506      2     15 2.490538e-01           Pillai
    ## 5          N:P  1 6.781649e-02    0.5456262      2     15 5.905553e-01           Pillai
    ## 6          N:K  1 6.833145e-02    0.5500732      2     15 5.881130e-01           Pillai
    ## 7          P:K  1 3.882951e-01    4.7608142      2     15 2.506482e-02           Pillai
    ## 8        N:P:K  1 1.179144e-01    1.0025761      2     15 3.902389e-01           Pillai
    ## 9    Residuals 16           NA           NA     NA     NA           NA           Pillai
    ## 10 (Intercept)  1 5.956352e-03 1251.6599537      2     15 2.052829e-17            Wilks
    ## 11           N  1 7.115760e-01    3.0399844      2     15 7.792193e-02            Wilks
    ## 12           P  1 9.135282e-01    0.7099273      2     15 5.074750e-01            Wilks
    ## 13           K  1 8.308178e-01    1.5272506      2     15 2.490538e-01            Wilks
    ## 14         N:P  1 9.321835e-01    0.5456262      2     15 5.905553e-01            Wilks
    ## 15         N:K  1 9.316686e-01    0.5500732      2     15 5.881130e-01            Wilks
    ## 16         P:K  1 6.117049e-01    4.7608142      2     15 2.506482e-02            Wilks
    ## 17       N:P:K  1 8.820856e-01    1.0025761      2     15 3.902389e-01            Wilks
    ## 18   Residuals 16           NA           NA     NA     NA           NA            Wilks
    ## 19 (Intercept)  1 1.668880e+02 1251.6599537      2     15 2.052829e-17 Hotelling-Lawley
    ## 20           N  1 4.053313e-01    3.0399844      2     15 7.792193e-02 Hotelling-Lawley
    ## 21           P  1 9.465698e-02    0.7099273      2     15 5.074750e-01 Hotelling-Lawley
    ## 22           K  1 2.036334e-01    1.5272506      2     15 2.490538e-01 Hotelling-Lawley
    ## 23         N:P  1 7.275015e-02    0.5456262      2     15 5.905553e-01 Hotelling-Lawley
    ## 24         N:K  1 7.334309e-02    0.5500732      2     15 5.881130e-01 Hotelling-Lawley
    ## 25         P:K  1 6.347752e-01    4.7608142      2     15 2.506482e-02 Hotelling-Lawley
    ## 26       N:P:K  1 1.336768e-01    1.0025761      2     15 3.902389e-01 Hotelling-Lawley
    ## 27   Residuals 16           NA           NA     NA     NA           NA Hotelling-Lawley
    ## 28 (Intercept)  1 1.668880e+02 1251.6599537      2     15 2.052829e-17              Roy
    ## 29           N  1 4.053313e-01    3.0399844      2     15 7.792193e-02              Roy
    ## 30           P  1 9.465698e-02    0.7099273      2     15 5.074750e-01              Roy
    ## 31           K  1 2.036334e-01    1.5272506      2     15 2.490538e-01              Roy
    ## 32         N:P  1 7.275015e-02    0.5456262      2     15 5.905553e-01              Roy
    ## 33         N:K  1 7.334309e-02    0.5500732      2     15 5.881130e-01              Roy
    ## 34         P:K  1 6.347752e-01    4.7608142      2     15 2.506482e-02              Roy
    ## 35       N:P:K  1 1.336768e-01    1.0025761      2     15 3.902389e-01              Roy
    ## 36   Residuals 16           NA           NA     NA     NA           NA              Roy
    ## [1] "##################################################"
    ## [1] "type Three"
    ## [1] "##################################################"
    ## 
    ## Type III MANOVA Tests: Pillai test statistic
    ##             Df test stat approx F num Df den Df  Pr(>F)    
    ## (Intercept)  1   0.99404  1251.66      2     15 < 2e-16 ***
    ## N            1   0.28842     3.04      2     15 0.07792 .  
    ## P            1   0.08647     0.71      2     15 0.50747    
    ## K            1   0.16918     1.53      2     15 0.24905    
    ## N:P          1   0.06782     0.55      2     15 0.59056    
    ## N:K          1   0.06833     0.55      2     15 0.58811    
    ## P:K          1   0.38830     4.76      2     15 0.02506 *  
    ## N:P:K        1   0.11791     1.00      2     15 0.39024    
    ## ---
    ## Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

``` r
report_manova(model=model_between)
```

    ## [1] "##################################################"
    ## [1] "Pillai, Wilks, Hotelling-Lawley and Roy statistics, sequential (Type I)"
    ## [1] "##################################################"
    ##              Group Df  Statistic  approx F num Df den Df     Pr(>F)             type
    ## 1      (Intercept)  1 0.32978062 4.6744634      2     19 0.02233888           Pillai
    ## 2          group_1  1 0.09784956 1.0303945      2     19 0.37596738           Pillai
    ## 3          group_2  1 0.02226826 0.2163666      2     19 0.80739727           Pillai
    ## 4  group_1:group_2  1 0.08762153 0.9123457      2     19 0.41846848           Pillai
    ## 5        Residuals 20         NA        NA     NA     NA         NA           Pillai
    ## 6      (Intercept)  1 0.67021938 4.6744634      2     19 0.02233888            Wilks
    ## 7          group_1  1 0.90215044 1.0303945      2     19 0.37596738            Wilks
    ## 8          group_2  1 0.97773174 0.2163666      2     19 0.80739727            Wilks
    ## 9  group_1:group_2  1 0.91237847 0.9123457      2     19 0.41846848            Wilks
    ## 10       Residuals 20         NA        NA     NA     NA         NA            Wilks
    ## 11     (Intercept)  1 0.49204878 4.6744634      2     19 0.02233888 Hotelling-Lawley
    ## 12         group_1  1 0.10846258 1.0303945      2     19 0.37596738 Hotelling-Lawley
    ## 13         group_2  1 0.02277543 0.2163666      2     19 0.80739727 Hotelling-Lawley
    ## 14 group_1:group_2  1 0.09603639 0.9123457      2     19 0.41846848 Hotelling-Lawley
    ## 15       Residuals 20         NA        NA     NA     NA         NA Hotelling-Lawley
    ## 16     (Intercept)  1 0.49204878 4.6744634      2     19 0.02233888              Roy
    ## 17         group_1  1 0.10846258 1.0303945      2     19 0.37596738              Roy
    ## 18         group_2  1 0.02277543 0.2163666      2     19 0.80739727              Roy
    ## 19 group_1:group_2  1 0.09603639 0.9123457      2     19 0.41846848              Roy
    ## 20       Residuals 20         NA        NA     NA     NA         NA              Roy
    ## [1] "##################################################"
    ## [1] "type Three"
    ## [1] "##################################################"
    ## 
    ## Type III MANOVA Tests: Pillai test statistic
    ##                 Df test stat approx F num Df den Df  Pr(>F)  
    ## (Intercept)      1   0.32978   4.6745      2     19 0.02234 *
    ## group_1          1   0.09785   1.0304      2     19 0.37597  
    ## group_2          1   0.02227   0.2164      2     19 0.80740  
    ## group_1:group_2  1   0.08762   0.9123      2     19 0.41847  
    ## ---
    ## Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

## Effect Size

`compute_aov_es` calculates ANOVA effect sizes — **eta-squared (η²)**,
**partial eta-squared (η²p)**, and **omega-squared (ω²)** — from a
fitted `aov` model. It supports all three sums-of-squares types (I, II,
III), which differ in how they partition variance when factors are
unbalanced or correlated.

- **Type I (sequential SS)**: each factor is adjusted only for factors
  listed before it — order matters.
- **Type II**: each factor is adjusted for all other main effects but
  not interactions — recommended for main effects when no significant
  interaction is present.
- **Type III**: each term is adjusted for all other terms including
  interactions — required when testing main effects in the presence of
  interactions.

Results are compared against
[`sjstats::anova_stats`](https://strengejacke.github.io/sjstats/reference/anova_stats.html)
using the `CO2` dataset, with `uptake` as the outcome. Both one-way
(`Treatment`) and factorial (`Treatment × Type`) models are shown. For
Type III,
[`sjstats::anova_stats`](https://strengejacke.github.io/sjstats/reference/anova_stats.html)
takes the table of `car::Anova(type = 3)`, which needs contrasts that
sum to zero: the Helmert contrasts set in the MANOVA section above.
`CO2` is balanced, with 21 rows in each Treatment × Type cell, so the
three types give the same sums of squares here; they differ when the
cells have different numbers of rows.

``` r
form<-formula(uptake~Treatment)
one_way_between<-aov(form,CO2)
factorial_between<-aov(uptake~Treatment*Type,CO2)
compute_aov_es(model=one_way_between,ss="I")
```

    ##                 call ss comparisons Df    Sum Sq  Mean Sq  F value      Pr(>F)     etasq partial_etasq    omegasq partial_omegasq  epsilonsq  cohens_f
    ## 1 uptake ~ Treatment  I   Treatment  1  988.1144 988.1144 9.293115 0.003095733 0.1017943     0.1017943 0.08985627      0.08985627 0.09084053 0.3366462
    ## 2 uptake ~ Treatment  I   Residuals 82 8718.8612 106.3276       NA          NA        NA            NA         NA              NA         NA        NA

``` r
sjstats::anova_stats(one_way_between,digits=10)
```

    ## etasq | partial.etasq | omegasq | partial.omegasq | epsilonsq | cohens.f |      term |    sumsq | df |  meansq | statistic | p.value | power
    ## --------------------------------------------------------------------------------------------------------------------------------------------
    ## 0.102 |         0.102 |   0.090 |           0.090 |     0.091 |    0.337 | Treatment |  988.114 |  1 | 988.114 |     9.293 |   0.003 | 0.862
    ##       |               |         |                 |           |          | Residuals | 8718.861 | 82 | 106.328 |           |         |

``` r
compute_aov_es(model=one_way_between,ss="II")
```

    ##                 call ss comparisons Df    Sum Sq  Mean Sq  F value      Pr(>F)     etasq partial_etasq    omegasq partial_omegasq  epsilonsq  cohens_f
    ## 1 uptake ~ Treatment II   Treatment  1  988.1144 988.1144 9.293115 0.003095733 0.1017943     0.1017943 0.08985627      0.08985627 0.09084053 0.3366462
    ## 2 uptake ~ Treatment II   Residuals 82 8718.8612 106.3276       NA          NA        NA            NA         NA              NA         NA        NA

``` r
sjstats::anova_stats(one_way_between,digits=10)
```

    ## etasq | partial.etasq | omegasq | partial.omegasq | epsilonsq | cohens.f |      term |    sumsq | df |  meansq | statistic | p.value | power
    ## --------------------------------------------------------------------------------------------------------------------------------------------
    ## 0.102 |         0.102 |   0.090 |           0.090 |     0.091 |    0.337 | Treatment |  988.114 |  1 | 988.114 |     9.293 |   0.003 | 0.862
    ##       |               |         |                 |           |          | Residuals | 8718.861 | 82 | 106.328 |           |         |

``` r
compute_aov_es(model=one_way_between,ss="III")
```

    ##                 call  ss comparisons Df     Sum Sq    Mean Sq    F value       Pr(>F)     etasq partial_etasq    omegasq partial_omegasq  epsilonsq  cohens_f
    ## 1 uptake ~ Treatment III   Treatment  1   988.1144   988.1144   9.293115 3.095733e-03 0.1017943     0.1017943 0.08985627      0.08985627 0.09084053 0.3366462
    ## 2 uptake ~ Treatment III (Intercept)  1 62206.4144 62206.4144 585.044981 4.440975e-39        NA            NA         NA              NA         NA        NA
    ## 3 uptake ~ Treatment III   Residuals 82  8718.8612   106.3276         NA           NA        NA            NA         NA              NA         NA        NA

``` r
sjstats::anova_stats(one_way_between,digits=10)
```

    ## etasq | partial.etasq | omegasq | partial.omegasq | epsilonsq | cohens.f |      term |    sumsq | df |  meansq | statistic | p.value | power
    ## --------------------------------------------------------------------------------------------------------------------------------------------
    ## 0.102 |         0.102 |   0.090 |           0.090 |     0.091 |    0.337 | Treatment |  988.114 |  1 | 988.114 |     9.293 |   0.003 | 0.862
    ##       |               |         |                 |           |          | Residuals | 8718.861 | 82 | 106.328 |           |         |

``` r
compute_aov_es(model=factorial_between,ss="I")
```

    ##                        call ss    comparisons Df    Sum Sq    Mean Sq  F value       Pr(>F)      etasq partial_etasq    omegasq partial_omegasq  epsilonsq  cohens_f
    ## 1 uptake ~ Treatment * Type  I      Treatment  1  988.1144  988.11440 15.41641 1.817080e-04 0.10179426    0.16156982 0.09456686      0.14648382 0.09519128 0.4389820
    ## 2 uptake ~ Treatment * Type  I           Type  1 3365.5344 3365.53440 52.50856 2.377680e-10 0.34671298    0.39626543 0.33787899      0.38011297 0.34011000 0.8101586
    ## 3 uptake ~ Treatment * Type  I Treatment:Type  1  225.7296  225.72964  3.52180 6.421283e-02 0.02325437    0.04216624 0.01654217      0.02914641 0.01665139 0.2098154
    ## 4 uptake ~ Treatment * Type  I      Residuals 80 5127.5971   64.09496       NA           NA         NA            NA         NA              NA         NA        NA

``` r
sjstats::anova_stats(factorial_between,digits=10)
```

    ## etasq | partial.etasq | omegasq | partial.omegasq | epsilonsq | cohens.f |           term |    sumsq | df |   meansq | statistic | p.value | power
    ## --------------------------------------------------------------------------------------------------------------------------------------------------
    ## 0.102 |         0.162 |   0.095 |           0.146 |     0.095 |    0.439 |      Treatment |  988.114 |  1 |  988.114 |    15.416 |  < .001 | 0.975
    ## 0.347 |         0.396 |   0.338 |           0.380 |     0.340 |    0.810 |           Type | 3365.534 |  1 | 3365.534 |    52.509 |  < .001 | 1.000
    ## 0.023 |         0.042 |   0.017 |           0.029 |     0.017 |    0.210 | Treatment:Type |  225.730 |  1 |  225.730 |     3.522 |   0.064 | 0.467
    ##       |               |         |                 |           |          |      Residuals | 5127.597 | 80 |   64.095 |           |         |

``` r
compute_aov_es(model=factorial_between,ss="II")
```

    ##                        call ss    comparisons Df    Sum Sq    Mean Sq  F value       Pr(>F)      etasq partial_etasq    omegasq partial_omegasq  epsilonsq  cohens_f
    ## 1 uptake ~ Treatment * Type II      Treatment  1  988.1144  988.11440 15.41641 1.817080e-04 0.10179426    0.16156982 0.09456686      0.14648382 0.09519128 0.4389820
    ## 2 uptake ~ Treatment * Type II           Type  1 3365.5344 3365.53440 52.50856 2.377680e-10 0.34671298    0.39626543 0.33787899      0.38011297 0.34011000 0.8101586
    ## 3 uptake ~ Treatment * Type II Treatment:Type  1  225.7296  225.72964  3.52180 6.421283e-02 0.02325437    0.04216624 0.01654217      0.02914641 0.01665139 0.2098154
    ## 4 uptake ~ Treatment * Type II      Residuals 80 5127.5971   64.09496       NA           NA         NA            NA         NA              NA         NA        NA

``` r
sjstats::anova_stats(factorial_between,digits=10)
```

    ## etasq | partial.etasq | omegasq | partial.omegasq | epsilonsq | cohens.f |           term |    sumsq | df |   meansq | statistic | p.value | power
    ## --------------------------------------------------------------------------------------------------------------------------------------------------
    ## 0.102 |         0.162 |   0.095 |           0.146 |     0.095 |    0.439 |      Treatment |  988.114 |  1 |  988.114 |    15.416 |  < .001 | 0.975
    ## 0.347 |         0.396 |   0.338 |           0.380 |     0.340 |    0.810 |           Type | 3365.534 |  1 | 3365.534 |    52.509 |  < .001 | 1.000
    ## 0.023 |         0.042 |   0.017 |           0.029 |     0.017 |    0.210 | Treatment:Type |  225.730 |  1 |  225.730 |     3.522 |   0.064 | 0.467
    ##       |               |         |                 |           |          |      Residuals | 5127.597 | 80 |   64.095 |           |         |

``` r
compute_aov_es(model=factorial_between,ss="III")
```

    ##                        call  ss    comparisons Df     Sum Sq     Mean Sq   F value       Pr(>F)      etasq partial_etasq    omegasq partial_omegasq  epsilonsq  cohens_f
    ## 1 uptake ~ Treatment * Type III      Treatment  1   988.1144   988.11440  15.41641 1.817080e-04 0.10179426    0.16156982 0.09456686      0.14648382 0.09519128 0.4389820
    ## 2 uptake ~ Treatment * Type III           Type  1  3365.5344  3365.53440  52.50856 2.377680e-10 0.34671298    0.39626543 0.33787899      0.38011297 0.34011000 0.8101586
    ## 3 uptake ~ Treatment * Type III Treatment:Type  1   225.7296   225.72964   3.52180 6.421283e-02 0.02325437    0.04216624 0.01654217      0.02914641 0.01665139 0.2098154
    ## 4 uptake ~ Treatment * Type III    (Intercept)  1 62206.4144 62206.41440 970.53513 1.709930e-46         NA            NA         NA              NA         NA        NA
    ## 5 uptake ~ Treatment * Type III      Residuals 80  5127.5971    64.09496        NA           NA         NA            NA         NA              NA         NA        NA

``` r
sjstats::anova_stats(car::Anova(factorial_between,type=3),digits=10)
```

    ## etasq | partial.etasq | omegasq | partial.omegasq | epsilonsq | cohens.f |           term |    sumsq | df |   meansq | statistic | p.value | power
    ## --------------------------------------------------------------------------------------------------------------------------------------------------
    ## 0.102 |         0.162 |   0.095 |           0.146 |     0.095 |    0.439 |      Treatment |  988.114 |  1 |  988.114 |    15.416 |  < .001 | 0.975
    ## 0.347 |         0.396 |   0.338 |           0.380 |     0.340 |    0.810 |           Type | 3365.534 |  1 | 3365.534 |    52.509 |  < .001 | 1.000
    ## 0.023 |         0.042 |   0.017 |           0.029 |     0.017 |    0.210 | Treatment:Type |  225.730 |  1 |  225.730 |     3.522 |   0.064 | 0.467
    ##       |               |         |                 |           |          |      Residuals | 5127.597 | 80 |   64.095 |           |         |

## Post Hoc

Post hoc tests are run after a significant ANOVA F-test to identify
*which* group pairs actually differ. `compute_posthoc` takes a numeric
outcome vector and a grouping vector, then runs pairwise comparisons
with p-value adjustment for multiple comparisons.

Here, column 6 (`wt`, car weight) is compared across the groups defined
by column 10 (`gear`, number of gears) in `mtcars`.

``` r
compute_posthoc(mtcars[,6],mtcars[,10])
```

    ## $input
    ## $input$x
    ##  [1] 4 4 4 3 3 3 3 4 4 4 4 3 3 3 3 3 3 4 4 4 3 3 3 3 3 4 5 5 5 5 5 4
    ## 
    ## $input$y
    ##  [1] 2.620 2.875 2.320 3.215 3.440 3.460 3.570 3.190 3.150 3.440 3.440 4.070 3.730 3.780 5.250 5.424 5.345 2.200 1.615 1.835 2.465 3.520 3.435 3.840 3.845 1.935 2.140 1.513 3.170 2.770 3.570 2.780
    ## 
    ## 
    ## $output
    ## $output$tukey
    ##              t df            p
    ## 3:4 4.32841883 29 0.0004656723
    ## 3:5 3.20577548 29 0.0088998876
    ## 4:5 0.03932826 29 0.9991476445
    ## 
    ## $output$games.howell
    ##              t        df            p
    ## 3:4 4.52202013 24.955198 0.0003678293
    ## 3:5 2.96666733  6.997059 0.0485710651
    ## 4:5 0.03893324  6.099698 0.9991647643
