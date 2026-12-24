# Sexual Compulsivity Scale Data

Responses from 3,376 participants to the Sexual Compulsivity Scale of
Kalichman and Rompa (1995), a 10-item questionnaire, in its online
version on openpsychometrics.org. Only the takers who said their answers
were accurate and could be used for research were kept (79%). The
wording of the items is in the codebook of the original data (see
Source).

## Usage

``` r
df_sexual_comp
```

## Format

A data frame with 3376 rows and 13 variables. Q1-Q10 are rated from 1
(not at all like me) to 4 (very much like me). The codebook has no 0,
but the data have 195 zeros (in 133 rows), most likely unanswered items.
`score` is the sum of Q1-Q10, zeros included (10-40 when all ten items
are answered). Age was entered as text, and ages under 14 were removed;
999, 123 and 100 are not plausible ages.

- Q1:

  Sexual compulsivity item 1 (1-4; 0 most likely not answered)

- Q2:

  Sexual compulsivity item 2 (1-4; 0 most likely not answered)

- Q3:

  Sexual compulsivity item 3 (1-4; 0 most likely not answered)

- Q4:

  Sexual compulsivity item 4 (1-4; 0 most likely not answered)

- Q5:

  Sexual compulsivity item 5 (1-4; 0 most likely not answered)

- Q6:

  Sexual compulsivity item 6 (1-4; 0 most likely not answered)

- Q7:

  Sexual compulsivity item 7 (1-4; 0 most likely not answered)

- Q8:

  Sexual compulsivity item 8 (1-4; 0 most likely not answered)

- Q9:

  Sexual compulsivity item 9 (1-4; 0 most likely not answered)

- Q10:

  Sexual compulsivity item 10 (1-4; 0 most likely not answered)

- score:

  Total scale score (sum of Q1-Q10)

- gender:

  Gender (1=Male, 2=Female, 3=Other, 0=Not answered)

- age:

  Age in years (999, 123 and 100 are not plausible)

## Source

Open-Source Psychometrics Project, Answers to the Sexual Compulsivity
Scale (updated 2012), <https://openpsychometrics.org/_rawdata/>, file
SCS.zip with the data and the codebook. rwf downloaded it from Corey
Bryant's [Data-sets
repository](https://github.com/Corey-Bryant/Data-sets) (researchpy).
License: none stated.

## References

Kalichman, S. C., & Rompa, D. (1995). Sexual sensation seeking and
Sexual Compulsivity Scales: Validity, and predicting HIV risk behavior.
*Journal of Personality Assessment*, 65(3), 586-601.
<https://doi.org/10.1207/s15327752jpa6503_16>

## Examples

``` r
data(df_sexual_comp)
head(df_sexual_comp)
#>   Q1 Q2 Q3 Q4 Q5 Q6 Q7 Q8 Q9 Q10 score gender age
#> 1  1  1  2  1  1  4  2  3  3   1    19      1  41
#> 2  2  1  1  1  1  2  1  2  1   2    14      1  50
#> 3  2  1  1  1  1  4  1  1  1   2    15      1  23
#> 4  2  1  1  1  1  4  1  1  1   4    17      1  42
#> 5  1  1  1  1  1  2  1  1  1   1    11      2  36
#> 6  2  3  2  1  2  4  1  4  4   1    24      1  29
```
