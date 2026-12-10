# Output EFA model

Output EFA model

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

## Note

Orthogonal=varimax, Oblique=oblimin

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
