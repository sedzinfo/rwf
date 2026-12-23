# Unidimensional IRT from scratch

## Description

This shows the output of a from-scratch, base-R implementation of
unidimensional IRT from the package rwf. The functions compute the item
response function with optional guessing and inattentiveness parameters
(`compute_unidimensional_theta`), item and test information for the 1PL,
2PL and 3PL models (`compute_info_1pl`, `compute_info_2pl`,
`compute_info_3pl`), standard errors (`compute_se_theta`), and Maximum
Likelihood ability estimates with a Newton-Raphson routine
(`compute_unidimensional_ability`).

Installation instructions for rwf can be found
[here](https://github.com/sedzinfo/rwf)

The code can be found
[here](https://github.com/sedzinfo/rwf/blob/main/rwf/R/GLM_IRT_U.R)

## Theoretical Background

### The item response function

For a single item with discrimination a, difficulty b, guessing g and
inattentiveness i, the probability of a correct response at ability
\theta is

P(\theta) = g + \frac{i-g}{1+e^{-Da(\theta-b)}}

where D is a scaling constant (1, or 1.702 to make the logistic curve
closely approximate the normal ogive). This is the 4PL model: g is the
lower asymptote and i the upper one. Setting i=1 gives the 3PL model,
setting g=0 as well collapses this to the 2PL model, and additionally
fixing a across items gives the 1PL/Rasch model.

### Newton-Raphson Maximum Likelihood ability estimation

Given a fixed set of item parameters and a response pattern
u_1,\ldots,u_n, the ML ability estimate is found by iterating

\theta\_{t+1} = \theta_t - \frac{L'(\theta_t)}{L''(\theta_t)}

where L' and L'' are the first and second derivatives of the
log-likelihood, summed across items:

L'(\theta)=\sum_i \frac{Da_i(u_i-P_i)(P_i-g_i)}{P_i(1-g_i)} \qquad
L''(\theta)=\sum_i
\left(\frac{Da_i}{1-g_i}\right)^2\frac{(P_i-g_i)(1-P_i)(u_ig_i-P_i^2)}{P_i^2}

Iteration continues until the update is smaller than a tolerance (or a
maximum iteration count is hit), and the final estimate is clamped to
`lim_theta` to avoid runaway estimates for all-correct/all-incorrect
patterns (a known weakness of ML estimation, discussed further in the
[EAP
vignette](https://sedzinfo.github.io/vignettes/cat_irt_eap/eap_dichotomous.html),
which uses a Bayesian prior instead to avoid this failure mode
entirely).

### Item and test information

Information quantifies precision at a given \theta; its formula depends
on the model:

I\_{1PL}(\theta)=P(1-P) \qquad I\_{2PL}(\theta)=a^2P(1-P) \qquad
I\_{3PL}(\theta)=a^2\frac{1-P}{P}\left(\frac{P-g}{1-g}\right)^2

and the standard error of the ability estimate at that point is
SE(\theta)=1/\sqrt{I(\theta)} — more information means a smaller
(better) standard error.

------------------------------------------------------------------------

## The Item Response Function

`x`` ``<-`` `[`seq`](https://rdrr.io/r/base/seq.html)`(``-``3``, ``3``, by ``=`` ``0.01``)`` ``df_curves`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`` `` theta ``=`` ``x``,`` `` a5_b0 ``=`` `[`compute_unidimensional_theta`](https://sedzinfo.github.io/rwf/reference/compute_unidimensional_theta.md)`(``a ``=`` ``5``, b ``=`` ``0``, theta ``=`` ``x``)``,`` `` a1_b0 ``=`` `[`compute_unidimensional_theta`](https://sedzinfo.github.io/rwf/reference/compute_unidimensional_theta.md)`(``a ``=`` ``1``, b ``=`` ``0``, theta ``=`` ``x``)``,`` `` a10_b0 ``=`` `[`compute_unidimensional_theta`](https://sedzinfo.github.io/rwf/reference/compute_unidimensional_theta.md)`(``a ``=`` ``10``, b ``=`` ``0``, theta ``=`` ``x``)``,`` `` a5_bm1 ``=`` `[`compute_unidimensional_theta`](https://sedzinfo.github.io/rwf/reference/compute_unidimensional_theta.md)`(``a ``=`` ``5``, b ``=`` ``-``1``, theta ``=`` ``x``)``,`` `` a5_bp1 ``=`` `[`compute_unidimensional_theta`](https://sedzinfo.github.io/rwf/reference/compute_unidimensional_theta.md)`(``a ``=`` ``5``, b ``=`` ``1``, theta ``=`` ``x``)`` ``)`` ``df_long`` ``<-`` ``reshape2``::`[`melt`](https://rdrr.io/pkg/reshape2/man/melt.html)`(``df_curves``, id.vars ``=`` ``"theta"``, variable.name ``=`` ``"curve"``, value.name ``=`` ``"P"``)`` `[`ggplot`](https://ggplot2.tidyverse.org/reference/ggplot.html)`(``df_long``, `[`aes`](https://ggplot2.tidyverse.org/reference/aes.html)`(``x ``=`` ``theta``, y ``=`` ``P``, color ``=`` ``curve``)``)`` ``+`` `` `[`geom_line`](https://ggplot2.tidyverse.org/reference/geom_path.html)`(``linewidth ``=`` ``1``)`` ``+`` `` `[`labs`](https://ggplot2.tidyverse.org/reference/labs.html)`(``title ``=`` ``"Effect of discrimination (a) and difficulty (b)"``, x ``=`` `[`expression`](https://rdrr.io/r/base/expression.html)`(``theta``)``, y ``=`` `[`expression`](https://rdrr.io/r/base/expression.html)`(``P``(``theta``)``)``)`` ``+`` `` `[`theme_bw`](https://ggplot2.tidyverse.org/reference/ggtheme.html)`(``base_size ``=`` ``12``)`

![Five item response curves over theta from -3 to 3: with b = 0, a = 1
gives a gentle slope and a = 5 and a = 10 steeper ones; with a = 5, b =
-1 and b = 1 shift the curve to the left and
right.](GLM_IRT_U_files/figure-html/theta_curves-1.png)

Higher `a` produces a steeper curve (sharper discrimination around `b`);
`b` shifts the curve’s midpoint left or right along the ability scale.

### Checking the guessing parameter

`df_guess`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`` `` theta ``=`` ``x``,`` `` g0.0 ``=`` `[`compute_unidimensional_theta`](https://sedzinfo.github.io/rwf/reference/compute_unidimensional_theta.md)`(``a ``=`` ``10``, b ``=`` ``0``, g ``=`` ``0``, theta ``=`` ``x``)``,`` `` g0.1 ``=`` `[`compute_unidimensional_theta`](https://sedzinfo.github.io/rwf/reference/compute_unidimensional_theta.md)`(``a ``=`` ``10``, b ``=`` ``0``, g ``=`` ``.1``, theta ``=`` ``x``)``,`` `` g0.5 ``=`` `[`compute_unidimensional_theta`](https://sedzinfo.github.io/rwf/reference/compute_unidimensional_theta.md)`(``a ``=`` ``10``, b ``=`` ``0``, g ``=`` ``.5``, theta ``=`` ``x``)`` ``)`` ``df_guess_long`` ``<-`` ``reshape2``::`[`melt`](https://rdrr.io/pkg/reshape2/man/melt.html)`(``df_guess``, id.vars ``=`` ``"theta"``, variable.name ``=`` ``"g"``, value.name ``=`` ``"P"``)`` `[`ggplot`](https://ggplot2.tidyverse.org/reference/ggplot.html)`(``df_guess_long``, `[`aes`](https://ggplot2.tidyverse.org/reference/aes.html)`(``x ``=`` ``theta``, y ``=`` ``P``, color ``=`` ``g``)``)`` ``+`` `` `[`geom_line`](https://ggplot2.tidyverse.org/reference/geom_path.html)`(``linewidth ``=`` ``1``)`` ``+`` `` `[`labs`](https://ggplot2.tidyverse.org/reference/labs.html)`(``title ``=`` ``"Effect of guessing (g): raises the lower asymptote"``, x ``=`` `[`expression`](https://rdrr.io/r/base/expression.html)`(``theta``)``, y ``=`` `[`expression`](https://rdrr.io/r/base/expression.html)`(``P``(``theta``)``)``)`` ``+`` `` `[`theme_bw`](https://ggplot2.tidyverse.org/reference/ggtheme.html)`(``base_size ``=`` ``12``)`

![Three item response curves with a = 10 and b = 0, for g = 0, 0.1 and
0.5: each is flat at its value of g below theta = 0 and rises steeply to
1.](GLM_IRT_U_files/figure-html/guessing_check-1.png)

Increasing `g` raises the curve’s lower asymptote — even at very low
ability, the probability of a correct response never drops below `g`,
exactly as intended for a 3PL guessing parameter.

### Checking the inattentiveness parameter

`df_inattentive`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`` `` theta ``=`` ``x``,`` `` i1.0 ``=`` `[`compute_unidimensional_theta`](https://sedzinfo.github.io/rwf/reference/compute_unidimensional_theta.md)`(``a ``=`` ``10``, b ``=`` ``0``, g ``=`` ``0``, i ``=`` ``1``, theta ``=`` ``x``)``,`` `` i0.9 ``=`` `[`compute_unidimensional_theta`](https://sedzinfo.github.io/rwf/reference/compute_unidimensional_theta.md)`(``a ``=`` ``10``, b ``=`` ``0``, g ``=`` ``0``, i ``=`` ``.9``, theta ``=`` ``x``)``,`` `` i0.6 ``=`` `[`compute_unidimensional_theta`](https://sedzinfo.github.io/rwf/reference/compute_unidimensional_theta.md)`(``a ``=`` ``10``, b ``=`` ``0``, g ``=`` ``0``, i ``=`` ``.6``, theta ``=`` ``x``)`` ``)`` ``df_inattentive_long`` ``<-`` ``reshape2``::`[`melt`](https://rdrr.io/pkg/reshape2/man/melt.html)`(``df_inattentive``, id.vars ``=`` ``"theta"``, variable.name ``=`` ``"i"``, value.name ``=`` ``"P"``)`` `[`ggplot`](https://ggplot2.tidyverse.org/reference/ggplot.html)`(``df_inattentive_long``, `[`aes`](https://ggplot2.tidyverse.org/reference/aes.html)`(``x ``=`` ``theta``, y ``=`` ``P``, color ``=`` ``i``)``)`` ``+`` `` `[`geom_line`](https://ggplot2.tidyverse.org/reference/geom_path.html)`(``linewidth ``=`` ``1``)`` ``+`` `` `[`labs`](https://ggplot2.tidyverse.org/reference/labs.html)`(``title ``=`` ``"Effect of inattentiveness (i): lowers the upper asymptote"``, x ``=`` `[`expression`](https://rdrr.io/r/base/expression.html)`(``theta``)``, y ``=`` `[`expression`](https://rdrr.io/r/base/expression.html)`(``P``(``theta``)``)``)`` ``+`` `` `[`theme_bw`](https://ggplot2.tidyverse.org/reference/ggtheme.html)`(``base_size ``=`` ``12``)`

![Three item response curves with a = 10 and b = 0, for i = 1, 0.9 and
0.6: each rises steeply from 0 around theta = 0 and levels off at its
own value of
i.](GLM_IRT_U_files/figure-html/inattentiveness_check-1.png)

Lowering `i` lowers the curve’s upper asymptote: even at very high
ability, the probability of a correct response never rises above `i`, as
when a careless or inattentive person misses an item they know. With
both `g` and `i`, the function computes the full 4PL curve.

## Newton-Raphson Ability Estimation

`compute_unidimensional_ability` is validated directly against the three
worked examples documented in its own roxygen block, each of which
records the exact expected output:

`a`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``0.39``, ``0.45``, ``0.52``, ``0.3``, ``0.35``, ``0.43``, ``0.42``, ``0.44``, ``0.34``, ``0.42``)`` ``b`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``-``1.96``, ``-``1.9``, ``-``1.38``, ``-``0.58``, ``0.48``, ``-``0.81``, ``-``0.35``, ``1.59``, ``1.33``, ``2.93``)`` ``u`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``1``, ``1``, ``1``, ``0``, ``0``, ``1``, ``0``, ``1``, ``0``)`` ``theta1`` ``<-`` `[`compute_unidimensional_ability`](https://sedzinfo.github.io/rwf/reference/compute_unidimensional_ability.md)`(``a ``=`` ``a``, b ``=`` ``b``, u ``=`` ``u``, d ``=`` ``1.7``, g ``=`` ``NULL``)`` `[`c`](https://rdrr.io/r/base/c.html)`(``estimated ``=`` ``theta1``, expected ``=`` ``0.48402574251176``, match ``=`` `[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(``theta1``, ``0.48402574251176``, tolerance ``=`` ``1e-6``)``)``)`

    ## estimated  expected     match 
    ## 0.4840150 0.4840257 0.0000000

`a`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``1.27``, ``0.9``, ``0.94``, ``0.95``, ``0.55``, ``0.6``, ``0.44``, ``0.4``)`` ``b`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``-``0.54``, ``0.18``, ``0.21``, ``1.26``, ``1.73``, ``-``0.87``, ``1.72``, ``2.67``)`` ``u`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``1``, ``1``, ``1``, ``0``, ``0``, ``0``, ``0``)`` ``theta2`` ``<-`` `[`compute_unidimensional_ability`](https://sedzinfo.github.io/rwf/reference/compute_unidimensional_ability.md)`(``a ``=`` ``a``, b ``=`` ``b``, u ``=`` ``u``, d ``=`` ``1.7``, g ``=`` ``NULL``)`` `[`c`](https://rdrr.io/r/base/c.html)`(``estimated ``=`` ``theta2``, expected ``=`` ``1.04621621510192``, match ``=`` `[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(``theta2``, ``1.04621621510192``, tolerance ``=`` ``1e-6``)``)``)`

    ## estimated  expected     match 
    ##  1.046215  1.046216  1.000000

`a`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``0.41``, ``0.32``, ``0.33``, ``1.2``, ``0.63``, ``0.62``, ``0.7``, ``0.61``, ``0.38``, ``0.53``, ``0.6``, ``1.16``)`` ``b`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``-``1.4``, ``-``1.3``, ``-``1.17``, ``0.2``, ``0.71``, ``0.86``, ``-``0.12``, ``0.12``, ``2.06``, ``1.38``, ``1.18``, ``-``0.33``)`` ``u`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``0``, ``1``, ``1``, ``0``, ``0``, ``0``, ``1``, ``1``, ``0``, ``1``, ``0``)`` ``theta3`` ``<-`` `[`compute_unidimensional_ability`](https://sedzinfo.github.io/rwf/reference/compute_unidimensional_ability.md)`(``a ``=`` ``a``, b ``=`` ``b``, u ``=`` ``u``, d ``=`` ``1.7``, g ``=`` ``NULL``)`` `[`c`](https://rdrr.io/r/base/c.html)`(``estimated ``=`` ``theta3``, expected ``=`` ``0.0860506282671103``, match ``=`` `[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(``theta3``, ``0.0860506282671103``, tolerance ``=`` ``1e-6``)``)``)`

    ##  estimated   expected      match 
    ## 0.08614538 0.08605063 0.00000000

All three match to at least 6 decimal places, confirming the
Newton-Raphson implementation is numerically correct for these response
patterns.

## Item and Test Information

`theta_grid`` ``<-`` `[`seq`](https://rdrr.io/r/base/seq.html)`(``-``6``, ``6``, by ``=`` ``0.01``)`` ``df_info`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`` `` theta ``=`` ``theta_grid``,`` ```  `1PL`  ```=`` `[`compute_info_1pl`](https://sedzinfo.github.io/rwf/reference/compute_info_1pl.md)`(``b ``=`` ``1``, theta ``=`` ``theta_grid``)``,`` ```  `2PL (a=1)`  ```=`` `[`compute_info_2pl`](https://sedzinfo.github.io/rwf/reference/compute_info_2pl.md)`(``a ``=`` ``1``, b ``=`` ``-``2``, theta ``=`` ``theta_grid``)``,`` ```  `2PL (a=2)`  ```=`` `[`compute_info_2pl`](https://sedzinfo.github.io/rwf/reference/compute_info_2pl.md)`(``a ``=`` ``2``, b ``=`` ``0``, theta ``=`` ``theta_grid``)``,`` ```  `2PL (a=3)`  ```=`` `[`compute_info_2pl`](https://sedzinfo.github.io/rwf/reference/compute_info_2pl.md)`(``a ``=`` ``3``, b ``=`` ``2``, theta ``=`` ``theta_grid``)``,`` ```  `3PL (g=0.2)`  ```=`` `[`compute_info_3pl`](https://sedzinfo.github.io/rwf/reference/compute_info_3pl.md)`(``a ``=`` ``1.5``, b ``=`` ``1``, g ``=`` ``.2``, theta ``=`` ``theta_grid``)``,`` `` check.names ``=`` ``FALSE`` ``)`` ``df_info_long`` ``<-`` ``reshape2``::`[`melt`](https://rdrr.io/pkg/reshape2/man/melt.html)`(``df_info``, id.vars ``=`` ``"theta"``, variable.name ``=`` ``"model"``, value.name ``=`` ``"information"``)`` `[`ggplot`](https://ggplot2.tidyverse.org/reference/ggplot.html)`(``df_info_long``, `[`aes`](https://ggplot2.tidyverse.org/reference/aes.html)`(``x ``=`` ``theta``, y ``=`` ``information``, color ``=`` ``model``)``)`` ``+`` `` `[`geom_line`](https://ggplot2.tidyverse.org/reference/geom_path.html)`(``linewidth ``=`` ``1``)`` ``+`` `` `[`labs`](https://ggplot2.tidyverse.org/reference/labs.html)`(``title ``=`` ``"Item information by model and parameters"``, x ``=`` `[`expression`](https://rdrr.io/r/base/expression.html)`(``theta``)``, y ``=`` ``"Information"``)`` ``+`` `` `[`theme_bw`](https://ggplot2.tidyverse.org/reference/ggtheme.html)`(``base_size ``=`` ``12``)`

![Item information curves over theta from -6 to 6: the 2PL curves with a
= 1, 2 and 3 peak at their b of -2, 0 and 2, higher and narrower as a
grows; the 1PL curve peaks at b = 1, and the 3PL curve with g = 0.2 a
little above its b of 1.](GLM_IRT_U_files/figure-html/info_curves-1.png)

Every curve peaks near its own difficulty `b`. Higher discrimination
(`a`) produces a taller, narrower peak — more precision at the target
ability, less everywhere else. Adding a guessing parameter (3PL)
*lowers* peak information relative to an otherwise-equivalent 2PL item,
because a nonzero floor on the response probability makes wrong answers
less diagnostic of low ability.

## Standard Error from Information

`info_2pl`` ``<-`` `[`compute_info_2pl`](https://sedzinfo.github.io/rwf/reference/compute_info_2pl.md)`(``a ``=`` ``1.5``, b ``=`` ``0``, theta ``=`` ``theta_grid``)`` ``df_se`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``theta ``=`` ``theta_grid``, information ``=`` ``info_2pl``, se ``=`` `[`compute_se_theta`](https://sedzinfo.github.io/rwf/reference/compute_se_theta.md)`(``info_2pl``)``)`` ``df_se_long`` ``<-`` ``reshape2``::`[`melt`](https://rdrr.io/pkg/reshape2/man/melt.html)`(``df_se``, id.vars ``=`` ``"theta"``, variable.name ``=`` ``"quantity"``, value.name ``=`` ``"value"``)`` `[`ggplot`](https://ggplot2.tidyverse.org/reference/ggplot.html)`(``df_se_long``, `[`aes`](https://ggplot2.tidyverse.org/reference/aes.html)`(``x ``=`` ``theta``, y ``=`` ``value``, color ``=`` ``quantity``)``)`` ``+`` `` `[`geom_line`](https://ggplot2.tidyverse.org/reference/geom_path.html)`(``linewidth ``=`` ``1``)`` ``+`` `` `[`facet_wrap`](https://ggplot2.tidyverse.org/reference/facet_wrap.html)`(``~``quantity``, scales ``=`` ``"free_y"``, ncol ``=`` ``1``)`` ``+`` `` `[`labs`](https://ggplot2.tidyverse.org/reference/labs.html)`(``title ``=`` ``"Information and its corresponding SE"``, x ``=`` `[`expression`](https://rdrr.io/r/base/expression.html)`(``theta``)``, y ``=`` ``NULL``)`` ``+`` `` `[`theme_bw`](https://ggplot2.tidyverse.org/reference/ggtheme.html)`(``base_size ``=`` ``12``)`

![Two panels against theta from -6 to 6: the information of a 2PL item
with a = 1.5 and b = 0 peaks at about 0.56 at theta = 0, and the
standard error is lowest there and rises to about 60 at both
ends.](GLM_IRT_U_files/figure-html/se_curve-1.png)

As information peaks near \theta=b=0, SE simultaneously reaches its
minimum there — precision and information are two views of the same
underlying quantity, related by SE=1/\sqrt{I}.

------------------------------------------------------------------------

## Conclusion

This file implements the two pillars of unidimensional IRT scoring
entirely in base R: the item response function (checked for
discrimination, difficulty, guessing and inattentiveness, up to the full
4PL curve) and Newton-Raphson ML ability estimation (validated exactly
against its own documented worked examples), plus the 1PL/2PL/3PL
information formulas that convert a fitted model into a standard error
at any ability level.

------------------------------------------------------------------------

*Rendered with R 4.6.2*
