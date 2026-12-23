# Plotting means, interactions and ANOVA diagnostics

## Description

This shows the output of plotting functions from the package rwf for
visualizing group means, interactions, and ANOVA model diagnostics. The
plots accompany ANOVA results: they show what the model found (means
plots, interaction plots) and whether its assumptions hold (diagnostic
plots).

Two datasets are used throughout:

- **`df_blood_pressure`**: a repeated-measures dataset recording blood
  pressure under different treatments, with grouping variables for
  patient, sex, and age group.
- **`df_crop_yield`**: a factorial dataset recording crop yield under
  different fertilizer and irrigation conditions.

Installation instructions for rwf can be found
[here](https://github.com/sedzinfo/rwf)

The code can be found
[here](https://github.com/sedzinfo/rwf/blob/main/rwf/R/GLM_ANOVA_PLOT.R)

## Plot Oneway

`plot_oneway` plots group means with error bars for one or more
dependent variables against one or more independent variables. The
`type` argument controls what the error bars represent:

- **`"se"`** — standard error of the mean: shows the precision of the
  mean estimate. Narrower bars indicate more stable estimates.
- **`"ci"`** — 95% confidence interval: wider than SE bars; a rough
  guide is that non-overlapping CIs suggest a significant difference,
  though this is not a formal test.
- **`"sd"`** — standard deviation: shows the spread of raw scores around
  the mean, not the precision of the mean itself. Useful for
  communicating variability in the data rather than uncertainty in the
  estimate.

The four calls demonstrate the key combinations:

- Melted long-format data with a single DV and two IVs, SE bars — the
  most common use case for repeated-measures designs.
- Wide-format data with a single DV and one IV, CI bars.
- Wide-format data with multiple DVs and one IV, SD bars — produces one
  panel per DV.
- Multiple DVs and multiple IVs without specifying `type` (uses the
  default) — shows how the function handles a fully crossed design.

The `df_blood_pressure` data is first reshaped from wide to long format
using [`reshape2::melt`](https://rdrr.io/pkg/reshape2/man/melt.html), so
that the two measurements, `bp_before` and `bp_after` the treatment,
become the levels of a single `treatment` factor, and their values a
single `blood_pressure` column, rather than separate columns.

`df_blood_pressure_melt``<-``reshape2``::`[`melt`](https://rdrr.io/pkg/reshape2/man/melt.html)`(``df_blood_pressure``,`` `` variable.name``=``"treatment"``,`` `` value.name``=``"blood_pressure"``,`` `` id.vars``=`[`c`](https://rdrr.io/r/base/c.html)`(``"patient"``,``"sex"``,``"agegrp"``)``)`` `[`plot_oneway`](https://sedzinfo.github.io/rwf/reference/plot_oneway.md)`(``df``=``df_blood_pressure_melt``,dv``=``5``,iv``=``3``:``4``,type``=``"se"``)`

![Mean blood pressure with standard error bars by age group: about 148
for 30-45, 153 for 46-59 and 161 for
60+.](GLM_PLOT_ANOVA_files/figure-html/plot_oneway-1.png)![Mean blood
pressure with standard error bars by treatment: about 156.5 before and
151.4 after.](GLM_PLOT_ANOVA_files/figure-html/plot_oneway-2.png)

[`plot_oneway`](https://sedzinfo.github.io/rwf/reference/plot_oneway.md)`(``df``=``df_blood_pressure``,dv``=``5``,iv``=``2``,type``=``"ci"``)`

![Mean bp_after with confidence intervals by sex: about 147 for females
and 155.5 for
males.](GLM_PLOT_ANOVA_files/figure-html/plot_oneway-3.png)

[`plot_oneway`](https://sedzinfo.github.io/rwf/reference/plot_oneway.md)`(``df``=``df_blood_pressure``,dv``=``4``:``5``,iv``=``2``,type``=``"sd"``)`

![Mean bp_before with standard deviation bars by sex: about 154 for
females and 159 for males, with wide, overlapping
bars.](GLM_PLOT_ANOVA_files/figure-html/plot_oneway-4.png)![Mean
bp_after with standard deviation bars by sex: about 147 for females and
155.5 for males, with wide, overlapping
bars.](GLM_PLOT_ANOVA_files/figure-html/plot_oneway-5.png)

[`plot_oneway`](https://sedzinfo.github.io/rwf/reference/plot_oneway.md)`(``df``=``df_blood_pressure``,dv``=``4``:``5``,iv``=``2``:``3``)`

![Mean bp_before with standard error bars by sex: about 154 for females
and 159 for
males.](GLM_PLOT_ANOVA_files/figure-html/plot_oneway-6.png)![Mean
bp_before with standard error bars by age group: about 152 for 30-45,
155 for 46-59 and 163 for
60+.](GLM_PLOT_ANOVA_files/figure-html/plot_oneway-7.png)![Mean bp_after
with standard error bars by sex: about 147 for females and 155.5 for
males.](GLM_PLOT_ANOVA_files/figure-html/plot_oneway-8.png)![Mean
bp_after with standard error bars by age group: about 144 for 30-45, 151
for 46-59 and 159 for
60+.](GLM_PLOT_ANOVA_files/figure-html/plot_oneway-9.png)

## Plot Interactions

`plot_interaction` plots interaction profiles — lines connecting group
means across levels of one factor, drawn separately for each level of a
second factor. An interaction is present when the lines are not
parallel: the effect of one factor changes depending on the level of the
other.

- **Parallel lines**: no interaction — the factors act independently.
- **Crossing or converging lines**: an interaction — you cannot
  interpret the main effects in isolation.

The two calls demonstrate different contexts:

- **Blood pressure data** (three IVs: `sex`, `agegrp`, `treatment`): a
  three-way interaction plot using the melted long-format data. With
  `base_size = 20` the text is scaled up for readability. This is useful
  when presenting findings where the treatment effect differs across sex
  and age groups.
- **Crop yield data** (two IVs: fertilizer, irrigation):
  `order_factor = TRUE` reorders factor levels by their mean, which can
  make patterns in the interaction easier to read when factor levels
  have no natural order.

[`plot_interaction`](https://sedzinfo.github.io/rwf/reference/plot_interaction.md)`(``df``=``df_blood_pressure_melt``,`` `` dv``=``5``,iv``=``2``:``4``,base_size``=``20``,title``=``""``,type``=``"se"``)`

![Interaction plot of mean blood pressure with standard error bars by
age group, one line for each sex: the means rise with age for both, and
males are higher in every age
group.](GLM_PLOT_ANOVA_files/figure-html/plot_interactions-1.png)![Mean
blood pressure by treatment, one line for each sex: lower after than
before for both sexes, and higher for
males.](GLM_PLOT_ANOVA_files/figure-html/plot_interactions-2.png)![Mean
blood pressure by sex, one line for each age group: males are higher in
every age group, most of all in the 46-59
group.](GLM_PLOT_ANOVA_files/figure-html/plot_interactions-3.png)![Mean
blood pressure by treatment, one line for each age group: lower after
than before in every age group, and higher in the older
groups.](GLM_PLOT_ANOVA_files/figure-html/plot_interactions-4.png)![Mean
blood pressure by sex, one line for each treatment: males are higher,
and before is higher than after for both
sexes.](GLM_PLOT_ANOVA_files/figure-html/plot_interactions-5.png)![Mean
blood pressure by age group, one line for each treatment: the means rise
with age, and before is above after in every age
group.](GLM_PLOT_ANOVA_files/figure-html/plot_interactions-6.png)

[`plot_interaction`](https://sedzinfo.github.io/rwf/reference/plot_interaction.md)`(``df``=``df_crop_yield``,dv``=``3``,iv``=``1``:``2``,type``=``"se"``,order_factor``=``TRUE``)`

![Mean crop yield by water, one line for each fertilizer: with
fertilizer B the yield rises from about 24.5 with low water to 30 with
high water, with A only from 30 to 32, so the lines are not
parallel.](GLM_PLOT_ANOVA_files/figure-html/plot_interactions-7.png)![The
same interaction by fertilizer, one line for each water level: low water
lowers the yield much more with fertilizer B than with
A.](GLM_PLOT_ANOVA_files/figure-html/plot_interactions-8.png)

## Plot ANOVA Diagnostics

`plot_oneway_diagnostics` produces a panel of diagnostic plots for
checking whether the assumptions of ANOVA are met. These should always
be inspected before trusting ANOVA results.

The key plots produced are:

- **Residuals vs. fitted**: checks the linearity and homoscedasticity
  (equal variance) assumption. Residuals should be scattered randomly
  around zero with no systematic pattern. A funnel shape indicates
  heteroscedasticity.
- **Q-Q plot of residuals**: checks the normality assumption. Points
  should fall approximately on the diagonal line. Systematic S-curves or
  heavy tails suggest non-normality.
- **Scale-location plot**: another view of homoscedasticity — the square
  root of standardized residuals against fitted values. A flat line with
  randomly scattered points is ideal.
- **Residuals vs. factor levels**: shows whether residual spread differs
  across groups, directly testing the equal-variance assumption.

Here the blood pressure data is used in long format with blood pressure
as the DV and sex, age group, and treatment as IVs, allowing diagnostics
to be assessed across all three grouping factors simultaneously.

[`plot_oneway_diagnostics`](https://sedzinfo.github.io/rwf/reference/plot_oneway_diagnostics.md)`(``df``=``df_blood_pressure_melt``,dv``=``5``,iv``=``2``:``4``,base_size``=``15``)`

![Six diagnostic panels for blood pressure by sex: residuals against
fitted values, normal Q-Q plot, scale-location, Cook's distance by
observation, residuals by factor level, and Cook's distance against
leverage.](GLM_PLOT_ANOVA_files/figure-html/plot_anova_diagnostics-1.png)![The
same six diagnostic panels for blood pressure by age
group.](GLM_PLOT_ANOVA_files/figure-html/plot_anova_diagnostics-2.png)![The
same six diagnostic panels for blood pressure by
treatment.](GLM_PLOT_ANOVA_files/figure-html/plot_anova_diagnostics-3.png)
