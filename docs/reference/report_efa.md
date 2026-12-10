# Output EFA model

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

  cut point for loadings

- base_size:

  base font size

- scores:

  if TRUE it will output factor scores in excel file

## Value

list of tables: `correlations`, `npobs`, `residual_stats`,
`determinant_test`, `bartlett_test` and `kmo_test`; also `loadings`,
`instruction_loading_critical_values` and `weights` when the model has
eigenvalues, and `scores` when `scores=TRUE`

## Note

Orthogonal=varimax, Oblique=oblimin\
Correlations above .8 between items suggest multicollinearity.

## Examples

``` r
model<-psych::fa(mtcars,nfactors=2,rotate="oblimin",fm="minres",oblique.scores=TRUE)
report_efa(model=model,df=mtcars,file=file.path(tempdir(),"efa"))

#> Error in .Primitive("@")(NULL, properties): no applicable method for `@` applied to an object of class "NULL"
model<-psych::fa(mtcars,nfactors=2,rotate="oblimin",fm="uls",oblique.scores=TRUE)
report_efa(model=model,df=mtcars)

#> Error in .Primitive("@")(NULL, properties): no applicable method for `@` applied to an object of class "NULL"
model<-psych::fa(mtcars,nfactors=2,rotate="oblimin",fm="ols",oblique.scores=TRUE)
report_efa(model=model,df=mtcars)

#> Error in .Primitive("@")(NULL, properties): no applicable method for `@` applied to an object of class "NULL"
model<-psych::fa(mtcars,nfactors=2,rotate="oblimin",fm="wls",oblique.scores=TRUE)
report_efa(model=model,df=mtcars)

#> Error in .Primitive("@")(NULL, properties): no applicable method for `@` applied to an object of class "NULL"
model<-psych::fa(mtcars,nfactors=2,rotate="oblimin",fm="gls",oblique.scores=TRUE)
report_efa(model=model,df=mtcars)

#> Error in .Primitive("@")(NULL, properties): no applicable method for `@` applied to an object of class "NULL"
model<-psych::fa(mtcars,nfactors=2,rotate="oblimin",fm="pa",oblique.scores=TRUE)
report_efa(model=model,df=mtcars)

#> Error in .Primitive("@")(NULL, properties): no applicable method for `@` applied to an object of class "NULL"
model<-psych::fa(mtcars,nfactors=2,rotate="oblimin",fm="ml",oblique.scores=TRUE)
report_efa(model=model,df=mtcars)

#> Error in .Primitive("@")(NULL, properties): no applicable method for `@` applied to an object of class "NULL"
model<-psych::fa(mtcars,nfactors=2,rotate="oblimin",fm="minchi",oblique.scores=TRUE)
report_efa(model=model,df=mtcars)

#> Error in .Primitive("@")(NULL, properties): no applicable method for `@` applied to an object of class "NULL"
model<-psych::fa(mtcars,nfactors=2,rotate="oblimin",fm="minrank",oblique.scores=TRUE)
#> Loading required namespace: Rcsdp
report_efa(model=model,df=mtcars)

#> Error in .Primitive("@")(NULL, properties): no applicable method for `@` applied to an object of class "NULL"
model<-psych::fa(mtcars,nfactors=2,rotate="oblimin",fm="old.min",oblique.scores=TRUE)
report_efa(model=model,df=mtcars)

#> Error in .Primitive("@")(NULL, properties): no applicable method for `@` applied to an object of class "NULL"
model<-psych::fa(mtcars,nfactors=2,rotate="oblimin",fm="alpha",oblique.scores=TRUE)
#report_efa(model=model,df=mtcars)
```
