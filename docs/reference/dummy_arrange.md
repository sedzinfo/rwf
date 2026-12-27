# Dummy-code multiple responses

Splits comma-separated multiple responses into a data frame with one
column per response, holding 1 where the response was selected and 0
where it was not.

## Usage

``` r
dummy_arrange(vector)
```

## Arguments

- vector:

  character or numeric vector, one element per respondent, holding one
  response or several separated by commas, such as the answers to a
  multiple choice question

## Value

data frame with one row per element of `vector` and one column per
response, in alphabetical order, with 1 for selected and 0 for not
selected

## See also

[`generate_multiple_response_vector`](https://sedzinfo.github.io/rwf/reference/generate_multiple_response_vector.md)

## Examples

``` r
vector1 <- generate_multiple_response_vector(
  responses = c("Agree", "Hi", "All"),
  responded = 1:3,
  length = 10
)
vector1 <- gsub(pattern = " ", replacement = "", x = vector1, fixed = TRUE)
vector2 <- generate_multiple_response_vector(
  responses = 1:4,
  responded = 1:4,
  length = 10
)
vector2 <- gsub(pattern = " ", replacement = "", x = vector2, fixed = TRUE)
vector3 <- sample(x = 1:4, size = 10, replace = TRUE)
vector4 <- sample(x = LETTERS[1:3], size = 10, replace = TRUE)
dummy_arrange(vector = vector1)
#>    Agree All Hi
#> 1      1   1  1
#> 2      1   1  1
#> 3      1   0  0
#> 4      1   0  1
#> 5      0   1  1
#> 6      1   1  1
#> 7      0   1  1
#> 8      1   1  1
#> 9      1   1  1
#> 10     1   1  1
dummy_arrange(vector = vector2)
#>    1 2 3 4
#> 1  0 1 0 0
#> 2  1 1 1 1
#> 3  1 1 1 1
#> 4  0 0 0 1
#> 5  0 0 0 1
#> 6  1 1 0 1
#> 7  0 0 0 1
#> 8  0 1 1 0
#> 9  0 0 1 1
#> 10 1 1 1 1
dummy_arrange(vector = vector3)
#>    1 2 3 4
#> 1  1 0 0 0
#> 2  1 0 0 0
#> 3  1 0 0 0
#> 4  0 1 0 0
#> 5  0 0 1 0
#> 6  0 0 0 1
#> 7  1 0 0 0
#> 8  0 1 0 0
#> 9  1 0 0 0
#> 10 0 1 0 0
dummy_arrange(vector = vector4)
#>    A B C
#> 1  0 1 0
#> 2  1 0 0
#> 3  0 1 0
#> 4  1 0 0
#> 5  0 1 0
#> 6  0 0 1
#> 7  0 1 0
#> 8  1 0 0
#> 9  0 1 0
#> 10 1 0 0
```
