# Titanic Dataset

A dataset containing information about passengers on the Titanic: the
titanic3 data of the Vanderbilt University Department of Biostatistics,
with 1309 passengers and no crew.

## Usage

``` r
df_titanic
```

## Format

A data frame with 1309 rows and 15 variables. An empty string ("") marks
a missing value in cabin (1014 rows), embarked (2), boat (823) and
home.dest (564), and NA in age (263), fare (1) and body (1188).

- PassengerId:

  Unique identifier for each passenger: the row number, added by rwf

- survived:

  Survival status (0=No, 1=Yes)

- pclass:

  Passenger class (1=1st, 2=2nd, 3=3rd)

- name:

  Name of the passenger

- sex:

  Gender of the passenger

- age:

  Age of the passenger in years (fractional below 1; xx.5 when
  estimated)

- sibsp:

  Number of siblings / spouses aboard the Titanic

- parch:

  Number of parents / children aboard the Titanic

- ticket:

  Ticket number

- fare:

  Passenger fare in pre-1970 British pounds

- cabin:

  Cabin number

- embarked:

  Port of embarkation (C=Cherbourg; Q=Queenstown; S=Southampton)

- boat:

  Lifeboat number or letter

- body:

  Body identification number of a victim whose body was recovered

- home.dest:

  Home destination

## Source

titanic3 (file titanic3.xls), made by Thomas E. Cason (University of
Virginia) from Encyclopedia Titanica,
<https://hbiostat.org/data/repo/titanic.html>. "Data obtained from
<http://hbiostat.org/data> courtesy of the Vanderbilt University
Department of Biostatistics." rwf added PassengerId and put survived
before pclass. License: none named; the site gives "permission ... to
anyone wishing to use the data sets".

## References

Eaton, J. P., & Haas, C. A. (1994). *Titanic: Triumph and tragedy*.
Patrick Stephens. Its passenger list was edited by Michael A. Findlay.

Simonoff, J. S. (1997). The "unusual episode" and a second statistics
course. *Journal of Statistics Education*, 5(1).

## Examples

``` r
data(df_titanic)
head(df_titanic)
#>   PassengerId survived pclass                                            name    sex     age sibsp parch ticket     fare   cabin embarked boat body                       home.dest
#> 1           1        1      1                   Allen, Miss. Elisabeth Walton female 29.0000     0     0  24160 211.3375      B5        S    2   NA                    St Louis, MO
#> 2           2        1      1                  Allison, Master. Hudson Trevor   male  0.9167     1     2 113781 151.5500 C22 C26        S   11   NA Montreal, PQ / Chesterville, ON
#> 3           3        0      1                    Allison, Miss. Helen Loraine female  2.0000     1     2 113781 151.5500 C22 C26        S        NA Montreal, PQ / Chesterville, ON
#> 4           4        0      1            Allison, Mr. Hudson Joshua Creighton   male 30.0000     1     2 113781 151.5500 C22 C26        S       135 Montreal, PQ / Chesterville, ON
#> 5           5        0      1 Allison, Mrs. Hudson J C (Bessie Waldo Daniels) female 25.0000     1     2 113781 151.5500 C22 C26        S        NA Montreal, PQ / Chesterville, ON
#> 6           6        1      1                             Anderson, Mr. Harry   male 48.0000     0     0  19952  26.5500     E12        S    3   NA                    New York, NY
```
