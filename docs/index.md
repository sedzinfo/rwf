# rwf

[Help pages](https://sedzinfo.github.io/rwf/reference/)

## What it does

`rwf` is an R package designed to streamline **statistical reporting**
and enhance **visualizations** for commonly used methodologies in
psychology. By automating code-heavy tasks using well-known R packages,
`rwf` helps researchers and data scientists save time and reduce coding
complexity.

## Features

- Statistical reporting for ANOVA, regression, t-tests, and more.
- Intuitive visualizations: ROC curves, histograms, scatterplots, and
  interaction plots.
- Support for advanced modeling: CFA, IRT models, Thurstonian scales.
- Example data sets for practice and demonstration, some real and some
  simulated.

## Installation

### 1. Install R

Download R 3.5 or newer from [CRAN](https://cran.r-project.org/), for
Windows, macOS or Linux, and run the installer.

### 2. Install RStudio or Positron

An editor makes R easier to use. It is optional, and both are free, from
Posit:

- [RStudio Desktop](https://posit.co/download/rstudio-desktop/)
- [Positron](https://positron.posit.co/download.html), which also runs
  Python

### 3. Install rwf

Run one of these in RStudio, Positron or the R console. Each one also
installs the packages rwf needs.

#### From R-universe (recommended)

``` r
install.packages(
  "rwf",
  repos = c("https://sedzinfo.r-universe.dev", "https://cloud.r-project.org")
)
```

[R-universe](https://sedzinfo.r-universe.dev/rwf) builds rwf from this
repository after every change, ready to install on Windows, macOS and
Linux, and CRAN provides the packages it needs.

#### From GitHub

``` r
install.packages("pak")   # once
pak::pak("sedzinfo/rwf/rwf")
```

#### From the release tarball

The [latest
release](https://github.com/sedzinfo/rwf/releases/tag/latest) has the
source tarball and the PDF manual, rebuilt from `main` on every change:

``` r
install.packages("pak")   # once
pak::pak("url::https://github.com/sedzinfo/rwf/releases/download/latest/rwf_0.1.0.tar.gz")
```

#### From a clone of the repository

Use this path when you want the whole repository, including the files
outside the package, such as the raw data in `data/` and the archived
packages in `working_functions/PACKAGES/`.

**1. Install [Git](https://git-scm.com/downloads)**, once per computer.

**2. Clone the repository:**

``` bash
git clone https://github.com/sedzinfo/rwf.git
```

**3. Install the package from the clone:**

``` r
install.packages("pak")   # once
pak::local_install("path/to/rwf/rwf")
```

To update it later, run `git pull` in the clone, and install again.

To run the tests, you also need the optional packages, such as pdftools
and testthat. From the root of the clone, run `Rscript dependencies.R`:
it installs every package that rwf and its tests use and reinstalls any
that don’t load.

## Usage

``` r
library(rwf)
x <- df_insurance[, c("age", "bmi", "charges")]
correlations <- report_correlation(x, scatterplot = FALSE)
correlations$r_lower   # also the p values, confidence intervals, sample sizes, ...
report_correlation(x, scatterplot = FALSE, file = "correlations")
# saves the tables in correlations.xlsx and the plot in correlations_corrplot.pdf
```

Most `report_*` functions take a `file` argument in the same way. Every
function has a [help page](https://sedzinfo.github.io/rwf/reference/)
with examples, and the
[articles](https://sedzinfo.github.io/rwf/articles/) work through each
method with its output.

## Acknowledgments

The example data sets come from the people and groups below. The help
page of each data set gives its source and license.

- `df_admission`: the UCLA Statistical Consulting Group, which made up
  these data for its [example of logistic
  regression](https://stats.oarc.ucla.edu/r/dae/logit-regression/).
- `df_automotive_data`: Jeffrey Schlimmer, for the
  [Automobile](https://doi.org/10.24432/C5B01C) data of the UCI Machine
  Learning Repository (CC BY 4.0).
- `df_blood_pressure`: StataCorp, for `bpwide.dta`, fictional data of
  the Stata manuals.
- `df_co2`: Potvin, Lechowicz and Tardif (1990), through R’s
  [`datasets::CO2`](https://rdrr.io/r/datasets/zCO2.html).
- `df_crop_yield` and `df_responses_state`: Corey Bryant, who made them
  up. Nine of the data sets were downloaded from his
  [Data-sets](https://github.com/Corey-Bryant/Data-sets) repository.
- `df_difficile`: Andy Field, Jeremy Miles and Zoë Field, for the Viagra
  example of *Discovering Statistics Using R* (2012), also in Andy
  Field’s [discovr](https://github.com/profandyfield/discovr) package
  (GPL-3).
- `df_insurance`: Brett Lantz, for the simulated data of *Machine
  Learning with R* (2013).
- `df_ocean` and `df_sexual_comp`: the [Open-Source Psychometrics
  Project](https://openpsychometrics.org/_rawdata/), and for the items
  of `df_ocean`, the [International Personality Item
  Pool](https://ipip.ori.org/).
- `df_personality`: Ken Butler, for the data of his book [Problems and
  Solutions in Applied Statistics](https://nxskok.github.io/pasias/),
  and Oliver P. John, for the Big Five Inventory.
- `df_responses`: Miroslav Sabo, for the [Young People
  Survey](https://www.kaggle.com/datasets/miroslavsabo/young-people-survey)
  (CC0).
- `df_titanic`: Thomas E. Cason, for titanic3. Data obtained from
  <http://hbiostat.org/data> courtesy of the Vanderbilt University
  Department of Biostatistics.

Some working examples outside the package adapt the code of others:

- `working_examples/illustrations/ILLUSIONS.R`: Kohske Takahashi’s
  [Illusions in R](https://rpubs.com/kohske/R-de-illusion), with
  illusions designed by [Akiyoshi
  Kitaoka](https://www.ritsumei.ac.jp/~akitaoka/index-e.html), and the
  lilac chaser example of Yihui Xie’s
  [animation](https://cran.r-project.org/package=animation) package.
- `working_examples/illustrations/COLOR PALETTES.R`: Earl F. Glynn’s
  [ColorChart.R](https://github.com/EarlGlynn/colorchart).
- `working_examples/ROCINFO.R`: Ethen Liu’s ROC code from
  [machine-learning](https://github.com/ethen8181/machine-learning) (MIT
  license).

------------------------------------------------------------------------

[![R-universe](https://sedzinfo.r-universe.dev/rwf/badges/version)](https://sedzinfo.r-universe.dev/rwf)
![Stars](https://img.shields.io/github/stars/sedzinfo/rwf)![Watchers](https://img.shields.io/github/watchers/sedzinfo/rwf)![Repo
Size](https://img.shields.io/github/repo-size/sedzinfo/rwf)![Open
Issues](https://img.shields.io/github/issues/sedzinfo/rwf)![Forks](https://img.shields.io/github/forks/sedzinfo/rwf)![Last
Commit](https://img.shields.io/github/last-commit/sedzinfo/rwf)![Contributors](https://img.shields.io/github/contributors/sedzinfo/rwf)![License](https://img.shields.io/github/license/sedzinfo/rwf)![Workflow
Status](https://img.shields.io/github/actions/workflow/status/sedzinfo/rwf/build-tarball.yml)![R-CMD-check](https://github.com/sedzinfo/rwf/actions/workflows/r.yml/badge.svg)
