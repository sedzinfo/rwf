# Training and testing models

## Description

This shows the output of useful functions for training and testing from
the package rwf. The functions include plotting ROC curves, confusion
matrices, separability plots, and evaluating confusion matrix
performance at different cut-off points. Additionally, it demonstrates
splitting data for k-fold cross-validation (`k_fold`) and into random
train, test and validation sets (`k_sample`), scaling data, and
calculating confusion matrix statistics.

Installation instructions for rwf can be found
[here](https://github.com/sedzinfo/rwf)

The code can be found
[here](https://github.com/sedzinfo/rwf/blob/main/rwf/R/FUNCTIONS_TRAIN_TEST.R)

## Plot Receiver Operating Characteristic ROC Curve

``` r
set.seed(1)
# Observed vector binary
observed <- rbinom(n = 100, size = 1, prob = 0.5)
# Predicted vector continuous
predicted <- runif(n = 100)
plot_roc(observed=observed,predicted=predicted)
```

![ROC curve of random predictions, sensitivity against specificity, with
control level 1: the curve stays close to the diagonal line of
chance.](FUNCTIONS_TRAIN_TEST_files/figure-html/plot_roc-1.png)![ROC
curve of the same random predictions with control level 0: the curve
again stays close to the
diagonal.](FUNCTIONS_TRAIN_TEST_files/figure-html/plot_roc-2.png)

``` r
# An example with a good prediction
df1<-data.frame(matrix(.999,ncol=2,nrow=2))
correlation_matrix<-as.matrix(df1)
diag(correlation_matrix)<-1
df1<-generate_correlation_matrix(correlation_matrix,nrows=1000)
df1$X1<-ifelse(abs(df1$X1)<1,0,1)
df1$X2<-abs(df1$X2)
df1$X2<-(df1$X2-min(df1$X2))/(max(df1$X2)-min(df1$X2))
plot_roc(observed=round(abs(df1$X1),0),predicted=abs(df1$X2))
```

![ROC curve of strongly related predictions with control level 1: the
curve rises straight to the top left corner, far above the diagonal,
with an AUC near
100%.](FUNCTIONS_TRAIN_TEST_files/figure-html/plot_roc-3.png)![ROC curve
of the same predictions with control level 0: again close to the top
left corner, with an AUC near
100%.](FUNCTIONS_TRAIN_TEST_files/figure-html/plot_roc-4.png)

## Plot Confusion Matrix

``` r
plot_confusion(observed=c(1,2,3,1,2,3),predicted=c(1,2,3,1,2,3))
```

![Confusion matrix heatmap of 6 observations in 3 classes: 2 in each
diagonal cell and 0 elsewhere, with accuracy and kappa equal to 1 in the
caption.](FUNCTIONS_TRAIN_TEST_files/figure-html/plot_confusion-1.png)

``` r
observed<-c(rep("male",10),rep("female",10),"male","male")
predicted<-c(rep("male",10),rep("female",10),"female","female")
plot_confusion(observed=observed,predicted=predicted)
```

![Confusion matrix heatmap of male and female: 10 correct in each
diagonal cell and 2 males predicted as female, with accuracy 0.91 in the
caption.](FUNCTIONS_TRAIN_TEST_files/figure-html/plot_confusion-2.png)

## Plot Separability

This function generates a separability plot using ggplot2. It shows the
density distribution of predicted probabilities for different observed
categories. The plot helps to visualize how well the predicted
probabilities separate the different observed categories.

``` r
set.seed(1)
df1<-data.frame(matrix(.999,ncol=2,nrow=2))
correlation_matrix<-as.matrix(df1)
diag(correlation_matrix)<-1
df1<-generate_correlation_matrix(correlation_matrix,nrows=1000)
df1$X1<-ifelse(abs(df1$X1)<1,0,1)
df1$X2<-abs(df1$X2)
df1$X2<-(df1$X2-min(df1$X2))/(max(df1$X2)-min(df1$X2))
plot_separability(observed=round(abs(df1$X1),0),predicted=abs(df1$X2))
```

![Density curves of the predicted probabilities for observed 0 and
observed 1: the curve for 0 lies mostly below 0.3 and the curve for 1
mostly above it, with little
overlap.](FUNCTIONS_TRAIN_TEST_files/figure-html/plot_separability-1.png)

## Plot Confusion Matrix Performance

This function evaluates the performance of a confusion matrix at
different cut-off points. It iterates through a range of cut-off points,
predicts 1 above the cut-off and 0 otherwise, and calculates the
confusion matrix. The observed outcome has to be coded 0 and 1. For each
cut-off it gives the proportion of correct classifications (`Overall`),
the precision of the predictions 0 and 1 (`Column_Observed.1` and
`Column_Observed.2`) and the recall of the outcomes 0 and 1
(`Row_Predicted.1` and `Row_Predicted.2`). It picks the cut-off with the
highest `Mean_proportion`, the mean M of these precision and recall
values, each rounded to two decimals:

M=\frac{1}{4}\left(\frac{n\_{00}}{n\_{0+}}+\frac{n\_{11}}{n\_{1+}}+\frac{n\_{00}}{n\_{+0}}+\frac{n\_{11}}{n\_{+1}}\right)

where n\_{ij} is the number of cases predicted as i and observed as j,
and + is the sum over both classes.

``` r
set.seed(1)
df<-data.frame(matrix(.999,ncol=2,nrow=2))
correlation_matrix<-as.matrix(df)
diag(correlation_matrix)<-1
df<-generate_correlation_matrix(correlation_matrix,nrows=1000)
df$X1<-ifelse(abs(df$X1)<1,0,1)
df$X2<-abs(df$X2)
df$X2<-(df$X2-min(df$X2))/(max(df$X2)-min(df$X2))
result_confusion_performance(observed=round(abs(df$X1),0),
                             predicted=abs(df$X2),
                             step=.01)
```

    ## $plot_performance

![Proportion correct against cut point from 0 to 1 for the overall rate
and for the precision and recall of each class: the overall line peaks
near 1 at the cut point 0.26, marked by a vertical
line.](FUNCTIONS_TRAIN_TEST_files/figure-html/plot_confusion_performance-1.png)

    ## 
    ## $cut_performance
    ##     cut_point Overall Column_Observed.1 Column_Observed.2 Row_Predicted.1 Row_Predicted.2 Mean_proportion
    ## 1        0.00    0.35              1.00              0.35            0.00            1.00          0.5875
    ## 2        0.01    0.37              1.00              0.35            0.04            1.00          0.5975
    ## 3        0.02    0.40              1.00              0.36            0.08            1.00          0.6100
    ## 4        0.03    0.43              1.00              0.38            0.12            1.00          0.6250
    ## 5        0.04    0.46              1.00              0.39            0.17            1.00          0.6400
    ## 6        0.05    0.48              1.00              0.40            0.21            1.00          0.6525
    ## 7        0.06    0.51              1.00              0.41            0.26            1.00          0.6675
    ## 8        0.07    0.54              1.00              0.43            0.30            1.00          0.6825
    ## 9        0.08    0.56              1.00              0.44            0.32            1.00          0.6900
    ## 10       0.09    0.59              1.00              0.46            0.37            1.00          0.7075
    ## 11       0.10    0.62              1.00              0.48            0.42            1.00          0.7250
    ## 12       0.11    0.65              1.00              0.50            0.47            1.00          0.7425
    ## 13       0.12    0.67              1.00              0.51            0.50            1.00          0.7525
    ## 14       0.13    0.71              1.00              0.54            0.55            1.00          0.7725
    ## 15       0.14    0.73              1.00              0.56            0.58            1.00          0.7850
    ## 16       0.15    0.76              1.00              0.58            0.63            1.00          0.8025
    ## 17       0.16    0.77              1.00              0.60            0.65            1.00          0.8125
    ## 18       0.17    0.79              1.00              0.62            0.68            1.00          0.8250
    ## 19       0.18    0.82              1.00              0.66            0.73            1.00          0.8475
    ## 20       0.19    0.84              1.00              0.68            0.75            1.00          0.8575
    ## 21       0.20    0.87              1.00              0.72            0.80            1.00          0.8800
    ## 22       0.21    0.88              1.00              0.75            0.82            1.00          0.8925
    ## 23       0.22    0.91              1.00              0.79            0.86            1.00          0.9125
    ## 24       0.23    0.92              1.00              0.82            0.88            1.00          0.9250
    ## 25       0.24    0.94              1.00              0.86            0.92            1.00          0.9450
    ## 26       0.25    0.96              1.00              0.90            0.94            1.00          0.9600
    ## 27       0.26    0.98              0.99              0.95            0.97            0.99          0.9750
    ## 28       0.27    0.97              0.98              0.97            0.98            0.95          0.9700
    ## 29       0.28    0.97              0.96              0.99            0.99            0.92          0.9650
    ## 30       0.29    0.96              0.94              1.00            1.00            0.89          0.9575
    ## 31       0.30    0.94              0.92              1.00            1.00            0.84          0.9400
    ## 32       0.31    0.93              0.91              1.00            1.00            0.81          0.9300
    ## 33       0.32    0.91              0.88              1.00            1.00            0.74          0.9050
    ## 34       0.33    0.90              0.87              1.00            1.00            0.71          0.8950
    ## 35       0.34    0.89              0.85              1.00            1.00            0.68          0.8825
    ## 36       0.35    0.87              0.84              1.00            1.00            0.63          0.8675
    ## 37       0.36    0.86              0.82              1.00            1.00            0.59          0.8525
    ## 38       0.37    0.84              0.81              1.00            1.00            0.55          0.8400
    ## 39       0.38    0.84              0.80              1.00            1.00            0.52          0.8300
    ## 40       0.39    0.83              0.79              1.00            1.00            0.50          0.8225
    ## 41       0.40    0.82              0.78              1.00            1.00            0.47          0.8125
    ## 42       0.41    0.80              0.76              1.00            1.00            0.41          0.7925
    ## 43       0.42    0.79              0.76              1.00            1.00            0.39          0.7875
    ## 44       0.43    0.78              0.75              1.00            1.00            0.36          0.7775
    ## 45       0.44    0.78              0.74              1.00            1.00            0.35          0.7725
    ## 46       0.45    0.76              0.74              1.00            1.00            0.32          0.7650
    ## 47       0.46    0.76              0.73              1.00            1.00            0.30          0.7575
    ## 48       0.47    0.75              0.73              1.00            1.00            0.28          0.7525
    ## 49       0.48    0.74              0.72              1.00            1.00            0.26          0.7450
    ## 50       0.49    0.74              0.72              1.00            1.00            0.25          0.7425
    ## 51       0.50    0.74              0.71              1.00            1.00            0.23          0.7350
    ## 52       0.51    0.73              0.71              1.00            1.00            0.23          0.7350
    ## 53       0.52    0.73              0.71              1.00            1.00            0.21          0.7300
    ## 54       0.53    0.72              0.70              1.00            1.00            0.19          0.7225
    ## 55       0.54    0.71              0.70              1.00            1.00            0.17          0.7175
    ## 56       0.55    0.71              0.69              1.00            1.00            0.15          0.7100
    ## 57       0.56    0.70              0.69              1.00            1.00            0.14          0.7075
    ## 58       0.57    0.70              0.69              1.00            1.00            0.13          0.7050
    ## 59       0.58    0.70              0.68              1.00            1.00            0.12          0.7000
    ## 60       0.59    0.70              0.68              1.00            1.00            0.12          0.7000
    ## 61       0.60    0.69              0.68              1.00            1.00            0.10          0.6950
    ## 62       0.61    0.69              0.68              1.00            1.00            0.10          0.6950
    ## 63       0.62    0.68              0.67              1.00            1.00            0.08          0.6875
    ## 64       0.63    0.68              0.67              1.00            1.00            0.08          0.6875
    ## 65       0.64    0.68              0.67              1.00            1.00            0.06          0.6825
    ## 66       0.65    0.68              0.67              1.00            1.00            0.06          0.6825
    ## 67       0.66    0.67              0.67              1.00            1.00            0.05          0.6800
    ## 68       0.67    0.67              0.66              1.00            1.00            0.04          0.6750
    ## 69       0.68    0.67              0.66              1.00            1.00            0.04          0.6750
    ## 70       0.69    0.67              0.66              1.00            1.00            0.03          0.6725
    ## 71       0.70    0.66              0.66              1.00            1.00            0.03          0.6725
    ## 72       0.71    0.66              0.66              1.00            1.00            0.03          0.6725
    ## 73       0.72    0.66              0.66              1.00            1.00            0.02          0.6700
    ## 74       0.73    0.66              0.66              1.00            1.00            0.02          0.6700
    ## 75       0.74    0.66              0.66              1.00            1.00            0.02          0.6700
    ## 76       0.75    0.66              0.66              1.00            1.00            0.02          0.6700
    ## 77       0.76    0.66              0.66              1.00            1.00            0.02          0.6700
    ## 78       0.77    0.66              0.66              1.00            1.00            0.02          0.6700
    ## 79       0.78    0.66              0.66              1.00            1.00            0.02          0.6700
    ## 80       0.79    0.66              0.66              1.00            1.00            0.02          0.6700
    ## 81       0.80    0.66              0.66              1.00            1.00            0.02          0.6700
    ## 82       0.81    0.66              0.66              1.00            1.00            0.01          0.6675
    ## 83       0.82    0.66              0.66              1.00            1.00            0.01          0.6675
    ## 84       0.83    0.66              0.66              1.00            1.00            0.01          0.6675
    ## 85       0.84    0.66              0.66              1.00            1.00            0.01          0.6675
    ## 86       0.85    0.66              0.66              1.00            1.00            0.01          0.6675
    ## 87       0.86    0.66              0.66              1.00            1.00            0.01          0.6675
    ## 88       0.87    0.66              0.66              1.00            1.00            0.01          0.6675
    ## 89       0.88    0.66              0.66              1.00            1.00            0.01          0.6675
    ## 90       0.89    0.66              0.66              1.00            1.00            0.01          0.6675
    ## 91       0.90    0.66              0.66              1.00            1.00            0.01          0.6675
    ## 92       0.91    0.66              0.66              1.00            1.00            0.01          0.6675
    ## 93       0.92    0.66              0.66              1.00            1.00            0.01          0.6675
    ## 94       0.93    0.66              0.66              1.00            1.00            0.01          0.6675
    ## 95       0.94    0.66              0.66              1.00            1.00            0.01          0.6675
    ## 96       0.95    0.66              0.66              1.00            1.00            0.01          0.6675
    ## 97       0.96    0.66              0.66              1.00            1.00            0.01          0.6675
    ## 98       0.97    0.66              0.66              1.00            1.00            0.00          0.6650
    ## 99       0.98    0.66              0.66              1.00            1.00            0.00          0.6650
    ## 100      0.99    0.66              0.66              1.00            1.00            0.00          0.6650
    ## 101      1.00    0.66              0.66              0.00            1.00            0.00          0.4150
    ## 
    ## $cut
    ## [1] 0.26
    ## 
    ## $confusion_matrix
    ##          0      1     sum    p
    ## 0   636.00   4.00  640.00 0.99
    ## 1    19.00 341.00  360.00 0.95
    ## sum 655.00 345.00 1000.00 1.00
    ## p     0.97   0.99    1.00 0.98

``` r
result_confusion_performance(
  observed = c(0, 0, 0, 0, 1, 0, 1, 1, 1, 1),
  predicted = c(0.05, 0.12, 0.28, 0.38, 0.42, 0.52, 0.58, 0.71, 0.83, 0.96)
)
```

    ## $plot_performance

![The same plot for ten cases, over ten cut points from 0.05 to 0.95:
the overall rate rises to its peak of 0.9 at the cut point 0.55, marked
by a vertical line, and falls after
it.](FUNCTIONS_TRAIN_TEST_files/figure-html/plot_confusion_performance-2.png)

    ## 
    ## $cut_performance
    ##    cut_point Overall Column_Observed.1 Column_Observed.2 Row_Predicted.1 Row_Predicted.2 Mean_proportion
    ## 1       0.05     0.6              1.00              0.56             0.2             1.0          0.6900
    ## 2       0.15     0.7              1.00              0.62             0.4             1.0          0.7550
    ## 3       0.25     0.7              1.00              0.62             0.4             1.0          0.7550
    ## 4       0.35     0.8              1.00              0.71             0.6             1.0          0.8275
    ## 5       0.45     0.8              0.80              0.80             0.8             0.8          0.8000
    ## 6       0.55     0.9              0.83              1.00             1.0             0.8          0.9075
    ## 7       0.65     0.8              0.71              1.00             1.0             0.6          0.8275
    ## 8       0.75     0.7              0.62              1.00             1.0             0.4          0.7550
    ## 9       0.85     0.6              0.56              1.00             1.0             0.2          0.6900
    ## 10      0.95     0.6              0.56              1.00             1.0             0.2          0.6900
    ## 
    ## $cut
    ## [1] 0.55
    ## 
    ## $confusion_matrix
    ##        0    1   sum    p
    ## 0   5.00 1.00  6.00 0.83
    ## 1   0.00 4.00  4.00 1.00
    ## sum 5.00 5.00 10.00 1.00
    ## p   1.00 0.80  1.00 0.90

The second example has ten cases, so its table can be checked by hand.
The best cut-off is 0.55: 9 of the 10 cases are classified correctly,
and `Mean_proportion` is (0.83 + 1 + 1 + 0.80) / 4 = 0.9075.

## KFOLD

`k_fold` puts the rows at random into `k` folds for k-fold
cross-validation: each fold is the test set once, and the other folds
form the train set.

``` r
set.seed(1)
infert_formula <- as.formula(case ~ age + parity + education + spontaneous + induced)
result<-k_fold(infert,k=10,model_formula=infert_formula)
```

    ## Fold Cases: 1 Train: 223 Test: 25 Total: 248 Unique Train: 223 Unique Test: 25 
    ## Fold Cases: 2 Train: 223 Test: 25 Total: 248 Unique Train: 223 Unique Test: 25 
    ## Fold Cases: 3 Train: 223 Test: 25 Total: 248 Unique Train: 223 Unique Test: 25 
    ## Fold Cases: 4 Train: 224 Test: 24 Total: 248 Unique Train: 224 Unique Test: 24 
    ## Fold Cases: 5 Train: 223 Test: 25 Total: 248 Unique Train: 223 Unique Test: 25 
    ## Fold Cases: 6 Train: 223 Test: 25 Total: 248 Unique Train: 223 Unique Test: 25 
    ## Fold Cases: 7 Train: 224 Test: 24 Total: 248 Unique Train: 224 Unique Test: 24 
    ## Fold Cases: 8 Train: 223 Test: 25 Total: 248 Unique Train: 223 Unique Test: 25 
    ## Fold Cases: 9 Train: 223 Test: 25 Total: 248 Unique Train: 223 Unique Test: 25 
    ## Fold Cases: 10 Train: 223 Test: 25 Total: 248 Unique Train: 223 Unique Test: 25

``` r
model_formula<-as.formula(mpg~cyl+disp+hp+drat+wt+qsec+vs+am+gear+carb)
result<-k_fold(mtcars,k=2,model_formula=model_formula)
```

    ## Fold Cases: 1 Train: 16 Test: 16 Total: 32 Unique Train: 16 Unique Test: 16 
    ## Fold Cases: 2 Train: 16 Test: 16 Total: 32 Unique Train: 16 Unique Test: 16

## KSAMPLE

`k_sample` puts the rows at random into `k` folds, and splits each fold
into a train set (half of its rows), a test set (a quarter) and a
validation set (the rest). This is not cross-validation: the folds do
not take turns as the test set.

``` r
set.seed(1)
infert_formula <- as.formula(case ~ age + parity + education + spontaneous + induced)
result<-k_sample(df=infert,k=10,model_formula=infert_formula)
```

    ## Fold Cases: 1 Train: 12 Test: 6 Validation: 7 Total: 25 Unique Train: 12 Unique Test: 6 Unique Validation: 7 
    ## Fold Cases: 2 Train: 12 Test: 6 Validation: 7 Total: 25 Unique Train: 12 Unique Test: 6 Unique Validation: 7 
    ## Fold Cases: 3 Train: 12 Test: 6 Validation: 7 Total: 25 Unique Train: 12 Unique Test: 6 Unique Validation: 7 
    ## Fold Cases: 4 Train: 12 Test: 6 Validation: 6 Total: 24 Unique Train: 12 Unique Test: 6 Unique Validation: 6 
    ## Fold Cases: 5 Train: 12 Test: 6 Validation: 7 Total: 25 Unique Train: 12 Unique Test: 6 Unique Validation: 7 
    ## Fold Cases: 6 Train: 12 Test: 6 Validation: 7 Total: 25 Unique Train: 12 Unique Test: 6 Unique Validation: 7 
    ## Fold Cases: 7 Train: 12 Test: 6 Validation: 6 Total: 24 Unique Train: 12 Unique Test: 6 Unique Validation: 6 
    ## Fold Cases: 8 Train: 12 Test: 6 Validation: 7 Total: 25 Unique Train: 12 Unique Test: 6 Unique Validation: 7 
    ## Fold Cases: 9 Train: 12 Test: 6 Validation: 7 Total: 25 Unique Train: 12 Unique Test: 6 Unique Validation: 7 
    ## Fold Cases: 10 Train: 12 Test: 6 Validation: 7 Total: 25 Unique Train: 12 Unique Test: 6 Unique Validation: 7

``` r
model_formula<-as.formula(mpg~cyl+disp+hp+drat+wt+qsec+vs+am+gear+carb)
result <- k_sample(df = mtcars, k = 2, model_formula = model_formula)
```

    ## Fold Cases: 1 Train: 8 Test: 4 Validation: 4 Total: 16 Unique Train: 8 Unique Test: 4 Unique Validation: 4 
    ## Fold Cases: 2 Train: 8 Test: 4 Validation: 4 Total: 16 Unique Train: 8 Unique Test: 4 Unique Validation: 4

## Scaling

`recode_scale_dummy` scales the numeric variables between 0 and 1:

x_i'=\frac{x_i-\min(x)}{\max(x)-\min(x)}

It dummy codes factors and text: each category becomes a column of 0s
and 1s. Here `education` becomes the first three columns.

``` r
result<-recode_scale_dummy(infert)
head(result)
```

    ##   X6.11yrs X12..yrs X0.5yrs       age parity induced case spontaneous    stratum pooled.stratum
    ## 1        0        0       1 0.2173913    1.0     0.5    1         1.0 0.00000000     0.03225806
    ## 2        0        0       1 0.9130435    0.0     0.5    1         0.0 0.01219512     0.00000000
    ## 3        0        0       1 0.7826087    1.0     1.0    1         0.0 0.02439024     0.04838710
    ## 4        0        0       1 0.5652174    0.6     1.0    1         0.0 0.03658537     0.01612903
    ## 5        1        0       0 0.6086957    0.4     0.5    1         0.5 0.04878049     0.50000000
    ## 6        1        0       0 0.6521739    0.6     1.0    1         0.5 0.06097561     0.56451613

## Confusion Matrix

``` r
confusion(observed=c(1,2,3,4,5,10),predicted=c(1,2,3,4,5,11))
```

    ##          observed
    ## predicted 1 2 3 4 5 10 11
    ##        1  1 0 0 0 0  0  0
    ##        2  0 1 0 0 0  0  0
    ##        3  0 0 1 0 0  0  0
    ##        4  0 0 0 1 0  0  0
    ##        5  0 0 0 0 1  0  0
    ##        10 0 0 0 0 0  0  0
    ##        11 0 0 0 0 0  1  0

``` r
confusion(observed=c(1,2,2,2,2),predicted=c(1,1,2,2,2))
```

    ##          observed
    ## predicted 1 2
    ##         1 1 1
    ##         2 0 3

## Proportion Accurate

`compute_proportion_accurate` returns the proportion of correct
predictions (`cm_diagonal`), the proportion at most one class away from
the observed class (`cm_off_diagonal`), and Cohen’s kappa without
weights, with linear weights and with squared weights. The weighted
kappas depend on the order of the classes, and
[`irr::kappa2`](https://rdrr.io/pkg/irr/man/kappa2.html), which computes
them, sorts the classes as text: here 1, 10, 11, 2, 3, 4, 5. In numeric
order they would be 0.921 and 0.976. Labels of the same length, such as
01, 02 and 10, sort the same way as text and as numbers.

``` r
compute_proportion_accurate(observed=c(1,2,3,4,5,10),predicted=c(1,2,3,4,5,11))
```

    ##   cm_diagonal cm_off_diagonal kappa_unweighted kappa_linear kappa_squared
    ## 1   0.8333333               1        0.8064516    0.9285714     0.9801325

## Confusion Matrix Percent

``` r
set.seed(1)
observed<-factor(round(rnorm(10000,m=10,sd=1)))
predicted<-factor(round(rnorm(10000,m=10,sd=1)))
confusion_matrix_percent(observed,predicted)
```

    ##        6     7      8       9      10      11     12    13   14      sum    p
    ## 6   0.00  0.00   0.00    1.00    1.00    0.00   0.00  0.00 0.00     2.00 0.00
    ## 7   0.00  0.00   3.00    7.00   27.00   12.00   5.00  0.00 0.00    54.00 0.00
    ## 8   0.00  4.00  40.00  118.00  230.00  142.00  28.00  3.00 0.00   565.00 0.07
    ## 9   0.00 21.00 163.00  636.00  921.00  595.00 163.00 11.00 1.00  2511.00 0.25
    ## 10  1.00 34.00 232.00  900.00 1488.00  944.00 242.00 17.00 1.00  3859.00 0.39
    ## 11  1.00 15.00 151.00  569.00  911.00  544.00 140.00 13.00 1.00  2345.00 0.23
    ## 12  0.00  1.00  36.00  147.00  225.00  137.00  51.00  3.00 0.00   600.00 0.09
    ## 13  0.00  0.00   1.00   16.00   30.00   12.00   2.00  0.00 0.00    61.00 0.00
    ## 14  0.00  0.00   0.00    0.00    2.00    1.00   0.00  0.00 0.00     3.00 0.00
    ## sum 2.00 75.00 626.00 2394.00 3835.00 2387.00 631.00 47.00 3.00 10000.00 1.00
    ## p   0.00  0.00   0.06    0.27    0.39    0.23   0.08  0.00 0.00     1.00 0.28

## Plot Confusion Extended

``` r
plot_confusion_extended(observed=c(0,0,0,1,1,1),predicted=c(0,0,0,1,1,1))
```

![A 2 by 2 confusion matrix with 3 true positives and 3 true negatives
and no errors, with a margin of statistics: precision, negative
predictive value, sensitivity, specificity and accuracy all
100%.](FUNCTIONS_TRAIN_TEST_files/figure-html/confusion_extended-1.png)
