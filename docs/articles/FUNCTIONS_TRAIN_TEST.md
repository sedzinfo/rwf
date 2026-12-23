# Training and testing models

## Description

This shows the output of useful functions for training and testing from
the package rwf. The functions include plotting ROC curves, confusion
matrices, separability plots, and evaluating confusion matrix
performance at different cut-off points. Additionally, it demonstrates
k-fold and k-sample cross-validation procedures, scaling data, and
calculating confusion matrix statistics.

Installation instructions for rwf can be found
[here](https://github.com/sedzinfo/rwf)

The code can be found
[here](https://github.com/sedzinfo/rwf/blob/main/rwf/R/FUNCTIONS_TRAIN_TEST.R)

## Plot Receiver Operating Characteristic ROC Curve

`# Observed vector binary`` ``observed`` ``<-`` `[`rbinom`](https://rdrr.io/r/stats/Binomial.html)`(``n ``=`` ``100``, size ``=`` ``1``, prob ``=`` ``0.5``)`` ``# Predicted vector continuous`` ``predicted`` ``<-`` `[`runif`](https://rdrr.io/r/stats/Uniform.html)`(``n ``=`` ``100``)`` `[`plot_roc`](https://sedzinfo.github.io/rwf/reference/plot_roc.md)`(``observed``=``observed``,predicted``=``predicted``)`

![ROC curve of random predictions, sensitivity against specificity, with
control level 1: the curve stays close to the diagonal line of
chance.](FUNCTIONS_TRAIN_TEST_files/figure-html/plot_roc-1.png)![ROC
curve of the same random predictions with control level 0: the curve
again stays close to the
diagonal.](FUNCTIONS_TRAIN_TEST_files/figure-html/plot_roc-2.png)

`# An example with a good prediction`` ``df1``<-`[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`[`matrix`](https://rdrr.io/r/base/matrix.html)`(``.999``,ncol``=``2``,nrow``=``2``)``)`` ``correlation_matrix``<-`[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``df1``)`` `[`diag`](https://rdrr.io/r/base/diag.html)`(``correlation_matrix``)``<-``1`` ``df1``<-`[`generate_correlation_matrix`](https://sedzinfo.github.io/rwf/reference/generate_correlation_matrix.md)`(``correlation_matrix``,nrows``=``1000``)`` ``df1``$``X1``<-`[`ifelse`](https://rdrr.io/r/base/ifelse.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``df1``$``X1``)``<``1``,``0``,``1``)`` ``df1``$``X2``<-`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``df1``$``X2``)`` ``df1``$``X2``<-``(``df1``$``X2``-`[`min`](https://rdrr.io/r/base/Extremes.html)`(``df1``$``X2``)``)``/``(`[`max`](https://rdrr.io/r/base/Extremes.html)`(``df1``$``X2``)``-`[`min`](https://rdrr.io/r/base/Extremes.html)`(``df1``$``X2``)``)`` `[`plot_roc`](https://sedzinfo.github.io/rwf/reference/plot_roc.md)`(``observed``=`[`round`](https://rdrr.io/r/base/Round.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``df1``$``X1``)``,``0``)``,predicted``=`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``df1``$``X2``)``)`

![ROC curve of strongly related predictions with control level 1: the
curve rises straight to the top left corner, far above the diagonal,
with an AUC near
100%.](FUNCTIONS_TRAIN_TEST_files/figure-html/plot_roc-3.png)![ROC curve
of the same predictions with control level 0: again close to the top
left corner, with an AUC near
100%.](FUNCTIONS_TRAIN_TEST_files/figure-html/plot_roc-4.png)

## Plot Confusion Matrix

[`plot_confusion`](https://sedzinfo.github.io/rwf/reference/plot_confusion.md)`(``observed``=`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``2``,``3``,``1``,``2``,``3``)``,predicted``=`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``2``,``3``,``1``,``2``,``3``)``)`

![Confusion matrix heatmap of 6 observations in 3 classes: 2 in each
diagonal cell and 0 elsewhere, with accuracy and kappa equal to 1 in the
caption.](FUNCTIONS_TRAIN_TEST_files/figure-html/plot_confusion-1.png)

`observed``<-`[`c`](https://rdrr.io/r/base/c.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(``"male"``,``10``)``,`[`rep`](https://rdrr.io/r/base/rep.html)`(``"female"``,``10``)``,``"male"``,``"male"``)`` ``predicted``<-`[`c`](https://rdrr.io/r/base/c.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(``"male"``,``10``)``,`[`rep`](https://rdrr.io/r/base/rep.html)`(``"female"``,``10``)``,``"female"``,``"female"``)`` `[`plot_confusion`](https://sedzinfo.github.io/rwf/reference/plot_confusion.md)`(``observed``=``observed``,predicted``=``predicted``)`

![Confusion matrix heatmap of male and female: 10 correct in each
diagonal cell and 2 males predicted as female, with accuracy 0.91 in the
caption.](FUNCTIONS_TRAIN_TEST_files/figure-html/plot_confusion-2.png)

## Plot Separability

This function generates a separability plot using ggplot2. It shows the
density distribution of predicted probabilities for different observed
categories. The plot helps to visualize how well the predicted
probabilities separate the different observed categories.

`df1``<-`[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`[`matrix`](https://rdrr.io/r/base/matrix.html)`(``.999``,ncol``=``2``,nrow``=``2``)``)`` ``correlation_matrix``<-`[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``df1``)`` `[`diag`](https://rdrr.io/r/base/diag.html)`(``correlation_matrix``)``<-``1`` ``df1``<-`[`generate_correlation_matrix`](https://sedzinfo.github.io/rwf/reference/generate_correlation_matrix.md)`(``correlation_matrix``,nrows``=``1000``)`` ``df1``$``X1``<-`[`ifelse`](https://rdrr.io/r/base/ifelse.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``df1``$``X1``)``<``1``,``0``,``1``)`` ``df1``$``X2``<-`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``df1``$``X2``)`` ``df1``$``X2``<-``(``df1``$``X2``-`[`min`](https://rdrr.io/r/base/Extremes.html)`(``df1``$``X2``)``)``/``(`[`max`](https://rdrr.io/r/base/Extremes.html)`(``df1``$``X2``)``-`[`min`](https://rdrr.io/r/base/Extremes.html)`(``df1``$``X2``)``)`` `[`plot_separability`](https://sedzinfo.github.io/rwf/reference/plot_separability.md)`(``observed``=`[`round`](https://rdrr.io/r/base/Round.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``df1``$``X1``)``,``0``)``,predicted``=`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``df1``$``X2``)``)`

![Density curves of the predicted probabilities for observed 0 and
observed 1: the curve for 0 lies mostly below 0.3 and the curve for 1
mostly above it, with little
overlap.](FUNCTIONS_TRAIN_TEST_files/figure-html/plot_separability-1.png)

## Plot Confusion Matrix Performance

This function evaluates the performance of a confusion matrix at
different cut-off points. It iterates through a range of cut-off points,
calculates the confusion matrix, and evaluates the proportion of correct
classifications for each cut-off.

`df``<-`[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`[`matrix`](https://rdrr.io/r/base/matrix.html)`(``.999``,ncol``=``2``,nrow``=``2``)``)`` ``correlation_matrix``<-`[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``df``)`` `[`diag`](https://rdrr.io/r/base/diag.html)`(``correlation_matrix``)``<-``1`` ``df``<-`[`generate_correlation_matrix`](https://sedzinfo.github.io/rwf/reference/generate_correlation_matrix.md)`(``correlation_matrix``,nrows``=``1000``)`` ``df``$``X1``<-`[`ifelse`](https://rdrr.io/r/base/ifelse.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``df``$``X1``)``<``1``,``0``,``1``)`` ``df``$``X2``<-`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``df``$``X2``)`` ``df``$``X2``<-``(``df``$``X2``-`[`min`](https://rdrr.io/r/base/Extremes.html)`(``df``$``X2``)``)``/``(`[`max`](https://rdrr.io/r/base/Extremes.html)`(``df``$``X2``)``-`[`min`](https://rdrr.io/r/base/Extremes.html)`(``df``$``X2``)``)`` `[`result_confusion_performance`](https://sedzinfo.github.io/rwf/reference/result_confusion_performance.md)`(``observed``=`[`round`](https://rdrr.io/r/base/Round.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``df``$``X1``)``,``0``)``,`` `` predicted``=`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``df``$``X2``)``,`` `` step``=``.01``)`

    ## $plot_performance

![Proportion correct against cut point from 0 to 1 for the overall rate
and for each observed column and predicted row: the overall line peaks
near 1 at the cut point marked by a vertical
line.](FUNCTIONS_TRAIN_TEST_files/figure-html/plot_confusion_performance-1.png)

    ## 
    ## $cut_performance
    ##     cut_point Overall Column_Observed.1 Column_Observed.2 Row_Predicted.1 Row_Predicted.2 Mean_proportion
    ## 1        0.00    0.31              1.00              0.31            0.00            1.00          0.5775
    ## 2        0.01    0.32              1.00              0.31            0.02            1.00          0.5825
    ## 3        0.02    0.34              1.00              0.32            0.05            1.00          0.5925
    ## 4        0.03    0.37              1.00              0.33            0.09            1.00          0.6050
    ## 5        0.04    0.40              1.00              0.34            0.13            1.00          0.6175
    ## 6        0.05    0.43              1.00              0.35            0.18            1.00          0.6325
    ## 7        0.06    0.45              1.00              0.36            0.21            1.00          0.6425
    ## 8        0.07    0.47              1.00              0.37            0.24            1.00          0.6525
    ## 9        0.08    0.49              1.00              0.37            0.27            1.00          0.6600
    ## 10       0.09    0.51              1.00              0.38            0.30            1.00          0.6700
    ## 11       0.10    0.53              1.00              0.39            0.32            1.00          0.6775
    ## 12       0.11    0.55              1.00              0.40            0.35            1.00          0.6875
    ## 13       0.12    0.58              1.00              0.42            0.40            1.00          0.7050
    ## 14       0.13    0.60              1.00              0.43            0.43            1.00          0.7150
    ## 15       0.14    0.63              1.00              0.45            0.47            1.00          0.7300
    ## 16       0.15    0.65              1.00              0.46            0.49            1.00          0.7375
    ## 17       0.16    0.67              1.00              0.48            0.52            1.00          0.7500
    ## 18       0.17    0.70              1.00              0.50            0.56            1.00          0.7650
    ## 19       0.18    0.72              1.00              0.52            0.59            1.00          0.7775
    ## 20       0.19    0.74              1.00              0.54            0.62            1.00          0.7900
    ## 21       0.20    0.76              1.00              0.56            0.66            1.00          0.8050
    ## 22       0.21    0.78              1.00              0.59            0.69            1.00          0.8200
    ## 23       0.22    0.81              1.00              0.61            0.72            1.00          0.8325
    ## 24       0.23    0.83              1.00              0.64            0.75            1.00          0.8475
    ## 25       0.24    0.86              1.00              0.68            0.79            1.00          0.8675
    ## 26       0.25    0.87              1.00              0.70            0.81            1.00          0.8775
    ## 27       0.26    0.89              1.00              0.74            0.84            1.00          0.8950
    ## 28       0.27    0.90              1.00              0.76            0.86            1.00          0.9050
    ## 29       0.28    0.93              1.00              0.80            0.89            1.00          0.9225
    ## 30       0.29    0.94              1.00              0.85            0.92            1.00          0.9425
    ## 31       0.30    0.96              1.00              0.89            0.95            1.00          0.9600
    ## 32       0.31    0.97              1.00              0.92            0.96            0.99          0.9675
    ## 33       0.32    0.99              0.99              0.98            0.99            0.98          0.9850
    ## 34       0.33    0.98              0.98              1.00            1.00            0.95          0.9825
    ## 35       0.34    0.98              0.97              1.00            1.00            0.92          0.9725
    ## 36       0.35    0.96              0.95              1.00            1.00            0.88          0.9575
    ## 37       0.36    0.94              0.93              1.00            1.00            0.82          0.9375
    ## 38       0.37    0.93              0.91              1.00            1.00            0.78          0.9225
    ## 39       0.38    0.93              0.90              1.00            1.00            0.76          0.9150
    ## 40       0.39    0.91              0.89              1.00            1.00            0.71          0.9000
    ## 41       0.40    0.90              0.88              1.00            1.00            0.68          0.8900
    ## 42       0.41    0.89              0.87              1.00            1.00            0.65          0.8800
    ## 43       0.42    0.89              0.86              1.00            1.00            0.63          0.8725
    ## 44       0.43    0.88              0.85              1.00            1.00            0.59          0.8600
    ## 45       0.44    0.86              0.83              1.00            1.00            0.53          0.8400
    ## 46       0.45    0.85              0.82              1.00            1.00            0.51          0.8325
    ## 47       0.46    0.84              0.82              1.00            1.00            0.49          0.8275
    ## 48       0.47    0.84              0.81              1.00            1.00            0.46          0.8175
    ## 49       0.48    0.83              0.80              1.00            1.00            0.44          0.8100
    ## 50       0.49    0.82              0.80              1.00            1.00            0.43          0.8075
    ## 51       0.50    0.82              0.79              1.00            1.00            0.40          0.7975
    ## 52       0.51    0.81              0.79              1.00            1.00            0.38          0.7925
    ## 53       0.52    0.80              0.78              1.00            1.00            0.36          0.7850
    ## 54       0.53    0.79              0.77              1.00            1.00            0.32          0.7725
    ## 55       0.54    0.79              0.77              1.00            1.00            0.30          0.7675
    ## 56       0.55    0.78              0.76              1.00            1.00            0.29          0.7625
    ## 57       0.56    0.78              0.76              1.00            1.00            0.27          0.7575
    ## 58       0.57    0.77              0.75              1.00            1.00            0.24          0.7475
    ## 59       0.58    0.76              0.75              1.00            1.00            0.23          0.7450
    ## 60       0.59    0.76              0.74              1.00            1.00            0.22          0.7400
    ## 61       0.60    0.76              0.74              1.00            1.00            0.20          0.7350
    ## 62       0.61    0.75              0.74              1.00            1.00            0.18          0.7300
    ## 63       0.62    0.75              0.73              1.00            1.00            0.18          0.7275
    ## 64       0.63    0.75              0.73              1.00            1.00            0.17          0.7250
    ## 65       0.64    0.74              0.73              1.00            1.00            0.15          0.7200
    ## 66       0.65    0.74              0.73              1.00            1.00            0.14          0.7175
    ## 67       0.66    0.73              0.72              1.00            1.00            0.12          0.7100
    ## 68       0.67    0.73              0.72              1.00            1.00            0.12          0.7100
    ## 69       0.68    0.72              0.72              1.00            1.00            0.10          0.7050
    ## 70       0.69    0.72              0.72              1.00            1.00            0.09          0.7025
    ## 71       0.70    0.72              0.71              1.00            1.00            0.09          0.7000
    ## 72       0.71    0.72              0.71              1.00            1.00            0.08          0.6975
    ## 73       0.72    0.72              0.71              1.00            1.00            0.08          0.6975
    ## 74       0.73    0.72              0.71              1.00            1.00            0.08          0.6975
    ## 75       0.74    0.72              0.71              1.00            1.00            0.07          0.6950
    ## 76       0.75    0.71              0.71              1.00            1.00            0.06          0.6925
    ## 77       0.76    0.71              0.71              1.00            1.00            0.06          0.6925
    ## 78       0.77    0.71              0.70              1.00            1.00            0.04          0.6850
    ## 79       0.78    0.71              0.70              1.00            1.00            0.04          0.6850
    ## 80       0.79    0.70              0.70              1.00            1.00            0.03          0.6825
    ## 81       0.80    0.70              0.70              1.00            1.00            0.03          0.6825
    ## 82       0.81    0.70              0.70              1.00            1.00            0.03          0.6825
    ## 83       0.82    0.70              0.70              1.00            1.00            0.03          0.6825
    ## 84       0.83    0.70              0.70              1.00            1.00            0.03          0.6825
    ## 85       0.84    0.70              0.70              1.00            1.00            0.03          0.6825
    ## 86       0.85    0.70              0.70              1.00            1.00            0.02          0.6800
    ## 87       0.86    0.70              0.70              1.00            1.00            0.02          0.6800
    ## 88       0.87    0.70              0.70              1.00            1.00            0.02          0.6800
    ## 89       0.88    0.70              0.70              1.00            1.00            0.02          0.6800
    ## 90       0.89    0.70              0.70              1.00            1.00            0.02          0.6800
    ## 91       0.90    0.70              0.70              1.00            1.00            0.02          0.6800
    ## 92       0.91    0.70              0.70              1.00            1.00            0.01          0.6775
    ## 93       0.92    0.70              0.70              1.00            1.00            0.01          0.6775
    ## 94       0.93    0.70              0.70              1.00            1.00            0.01          0.6775
    ## 95       0.94    0.70              0.70              1.00            1.00            0.01          0.6775
    ## 96       0.95    0.70              0.70              1.00            1.00            0.01          0.6775
    ## 97       0.96    0.70              0.70              1.00            1.00            0.01          0.6775
    ## 98       0.97    0.70              0.70              1.00            1.00            0.01          0.6775
    ## 99       0.98    0.70              0.70              1.00            1.00            0.01          0.6775
    ## 100      0.99    0.70              0.70              1.00            1.00            0.01          0.6775
    ## 101      1.00    0.70              0.70              0.00            1.00            0.00          0.4250
    ## 
    ## $cut
    ## [1] 0.32
    ## 
    ## $confusion_matrix
    ##          0      1     sum    p
    ## 0   688.00   5.00  693.00 0.99
    ## 1     7.00 300.00  307.00 0.98
    ## sum 695.00 305.00 1000.00 1.00
    ## p     0.99   0.98    1.00 0.99

[`result_confusion_performance`](https://sedzinfo.github.io/rwf/reference/result_confusion_performance.md)`(``observed``=`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``2``,``3``,``1``,``2``,``3``)``,predicted``=`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``6``,``0``,sd``=``.1``)``)``)`

    ## $plot_performance

![The same plot for 6 observations in 3 classes with small random
predictions, over a short range of cut
points.](FUNCTIONS_TRAIN_TEST_files/figure-html/plot_confusion_performance-2.png)

    ## 
    ## $cut_performance
    ##    cut_point Overall Column_Observed.1 Column_Observed.2 Column_Observed.3 Column_Observed.4 Row_Predicted.1 Row_Predicted.2 Row_Predicted.3 Row_Predicted.4 Mean_proportion
    ## 1 0.03758764    0.33                 0               0.4                 0                 0               0             1.0               0               0          0.1750
    ## 2 0.13758764    0.17                 0               1.0                 0                 0               0             0.5               0               0          0.1875
    ## 
    ## $cut
    ## [1] 0.1375876
    ## 
    ## $confusion_matrix
    ##        0    1    2    3  sum    p
    ## 0   0.00 1.00 2.00 2.00 5.00 0.00
    ## 1   0.00 1.00 0.00 0.00 1.00 1.00
    ## 2   0.00 0.00 0.00 0.00 0.00 0.00
    ## 3   0.00 0.00 0.00 0.00 0.00 0.00
    ## sum 0.00 2.00 2.00 2.00 6.00 1.00
    ## p   0.00 0.50 0.00 0.00 1.00 0.17

## KFOLD

Sample data for train test validation procedures

`infert_formula``<-`[`as.formula`](https://rdrr.io/r/stats/formula.html)`(`[`factor`](https://rdrr.io/r/base/factor.html)`(``case``)``~``age``+``parity``+``education``+``spontaneous``+``induced``)`` ``result``<-`[`k_fold`](https://sedzinfo.github.io/rwf/reference/k_fold.md)`(``infert``,k``=``10``,model_formula``=``infert_formula``)`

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

`model_formula``<-`[`as.formula`](https://rdrr.io/r/stats/formula.html)`(``mpg``~``cyl``+``disp``+``hp``+``drat``+``wt``+``qsec``+``vs``+``am``+``gear``+``carb``)`` ``result``<-`[`k_fold`](https://sedzinfo.github.io/rwf/reference/k_fold.md)`(``mtcars``,k``=``2``,model_formula``=``model_formula``)`

    ## Fold Cases: 1 Train: 16 Test: 16 Total: 32 Unique Train: 16 Unique Test: 16 
    ## Fold Cases: 2 Train: 16 Test: 16 Total: 32 Unique Train: 16 Unique Test: 16

## KSAMPLE

Sample data for train test validation procedures

`infert_formula``<-`[`as.formula`](https://rdrr.io/r/stats/formula.html)`(`[`factor`](https://rdrr.io/r/base/factor.html)`(``case``)``~``age``+``parity``+``education``+``spontaneous``+``induced``)`` ``result``<-`[`k_sample`](https://sedzinfo.github.io/rwf/reference/k_sample.md)`(``df``=``infert``,k``=``10``,model_formula``=``infert_formula``)`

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

`model_formula``<-`[`as.formula`](https://rdrr.io/r/stats/formula.html)`(``mpg``~``cyl``+``disp``+``hp``+``drat``+``wt``+``qsec``+``vs``+``am``+``gear``+``carb``)`` ``result``<-`[`k_sample`](https://sedzinfo.github.io/rwf/reference/k_sample.md)`(``df``=``mtcars``,k``=``10``,model_formula``=``model_formula``)`

    ## Fold Cases: 1 Train: 2 Test: 1 Validation: 1 Total: 4 Unique Train: 2 Unique Test: 1 Unique Validation: 1 
    ## Fold Cases: 2 Train: 1 Test: 1 Validation: 1 Total: 3 Unique Train: 1 Unique Test: 1 Unique Validation: 1 
    ## Fold Cases: 3 Train: 1 Test: 1 Validation: 1 Total: 3 Unique Train: 1 Unique Test: 1 Unique Validation: 1 
    ## Fold Cases: 4 Train: 1 Test: 1 Validation: 1 Total: 3 Unique Train: 1 Unique Test: 1 Unique Validation: 1 
    ## Fold Cases: 5 Train: 1 Test: 1 Validation: 1 Total: 3 Unique Train: 1 Unique Test: 1 Unique Validation: 1 
    ## Fold Cases: 6 Train: 1 Test: 1 Validation: 1 Total: 3 Unique Train: 1 Unique Test: 1 Unique Validation: 1 
    ## Fold Cases: 7 Train: 1 Test: 1 Validation: 1 Total: 3 Unique Train: 1 Unique Test: 1 Unique Validation: 1 
    ## Fold Cases: 8 Train: 1 Test: 1 Validation: 1 Total: 3 Unique Train: 1 Unique Test: 1 Unique Validation: 1 
    ## Fold Cases: 9 Train: 1 Test: 1 Validation: 1 Total: 3 Unique Train: 1 Unique Test: 1 Unique Validation: 1 
    ## Fold Cases: 10 Train: 2 Test: 1 Validation: 1 Total: 4 Unique Train: 2 Unique Test: 1 Unique Validation: 1

## Scaling

Scale all data between 0 and 1

`result``<-`[`recode_scale_dummy`](https://sedzinfo.github.io/rwf/reference/recode_scale_dummy.md)`(``infert``)`` `[`head`](https://rdrr.io/r/utils/head.html)`(``result``)`

    ##   X6.11yrs X12..yrs X0.5yrs       age parity induced case spontaneous    stratum pooled.stratum
    ## 1        0        0       1 0.2173913    1.0     0.5    1         1.0 0.00000000     0.03225806
    ## 2        0        0       1 0.9130435    0.0     0.5    1         0.0 0.01219512     0.00000000
    ## 3        0        0       1 0.7826087    1.0     1.0    1         0.0 0.02439024     0.04838710
    ## 4        0        0       1 0.5652174    0.6     1.0    1         0.0 0.03658537     0.01612903
    ## 5        1        0       0 0.6086957    0.4     0.5    1         0.5 0.04878049     0.50000000
    ## 6        1        0       0 0.6521739    0.6     1.0    1         0.5 0.06097561     0.56451613

## Confusion Matrix

[`confusion`](https://sedzinfo.github.io/rwf/reference/confusion.md)`(``observed``=`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``2``,``3``,``4``,``5``,``10``)``,predicted``=`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``2``,``3``,``4``,``5``,``11``)``)`

    ##          observed
    ## predicted 1 2 3 4 5 10 11
    ##        1  1 0 0 0 0  0  0
    ##        2  0 1 0 0 0  0  0
    ##        3  0 0 1 0 0  0  0
    ##        4  0 0 0 1 0  0  0
    ##        5  0 0 0 0 1  0  0
    ##        10 0 0 0 0 0  0  0
    ##        11 0 0 0 0 0  1  0

[`confusion`](https://sedzinfo.github.io/rwf/reference/confusion.md)`(``observed``=`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``2``,``2``,``2``,``2``)``,predicted``=`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``1``,``2``,``2``,``2``)``)`

    ##          observed
    ## predicted 1 2
    ##         1 1 1
    ##         2 0 3

## Proportion Accurate

[`compute_proportion_accurate`](https://sedzinfo.github.io/rwf/reference/compute_proportion_accurate.md)`(``observed``=`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``2``,``3``,``4``,``5``,``10``)``,predicted``=`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``2``,``3``,``4``,``5``,``11``)``)`

    ##   cm_diagonal cm_off_diagonal kappa_unweighted kappa_linear kappa_squared
    ## 1   0.8333333               1        0.8064516    0.9285714     0.9801325

## Confusion Matrix Percent

`observed``<-`[`factor`](https://rdrr.io/r/base/factor.html)`(`[`round`](https://rdrr.io/r/base/Round.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``10000``,m``=``10``,sd``=``1``)``)``)`` ``predicted``<-`[`factor`](https://rdrr.io/r/base/factor.html)`(`[`round`](https://rdrr.io/r/base/Round.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``10000``,m``=``10``,sd``=``1``)``)``)`` `[`confusion_matrix_percent`](https://sedzinfo.github.io/rwf/reference/confusion_matrix_percent.md)`(``observed``,``predicted``)`

    ##        6     7      8       9      10      11     12    13   14      sum    p
    ## 6   0.00  0.00   1.00    1.00    2.00    1.00   0.00  0.00 0.00     5.00 0.00
    ## 7   0.00  0.00   2.00   14.00   24.00   16.00   2.00  0.00 0.00    58.00 0.00
    ## 8   0.00  2.00  30.00  154.00  246.00  131.00  33.00  1.00 0.00   597.00 0.05
    ## 9   0.00 13.00 160.00  606.00  905.00  587.00 150.00 12.00 0.00  2433.00 0.25
    ## 10  0.00 35.00 241.00  958.00 1403.00  938.00 212.00 25.00 0.00  3812.00 0.37
    ## 11  0.00 10.00 157.00  608.00  929.00  565.00 124.00 18.00 1.00  2412.00 0.23
    ## 12  0.00  4.00  30.00  164.00  246.00  154.00  29.00  4.00 0.00   631.00 0.05
    ## 13  0.00  0.00   4.00   17.00   19.00    8.00   1.00  3.00 0.00    52.00 0.06
    ## 14  0.00  0.00   0.00    0.00    0.00    0.00   0.00  0.00 0.00     0.00 0.00
    ## sum 0.00 64.00 625.00 2522.00 3774.00 2400.00 551.00 63.00 1.00 10000.00 1.00
    ## p   0.00  0.00   0.05    0.24    0.37    0.24   0.05  0.05 0.00     1.00 0.26

## Plot Confusion Extended

[`plot_confusion_extended`](https://sedzinfo.github.io/rwf/reference/plot_confusion_extended.md)`(``observed``=`[`c`](https://rdrr.io/r/base/c.html)`(``0``,``0``,``0``,``1``,``1``,``1``)``,predicted``=`[`c`](https://rdrr.io/r/base/c.html)`(``0``,``0``,``0``,``1``,``1``,``1``)``)`

![A 2 by 2 confusion matrix with 3 true positives and 3 true negatives
and no errors, with a margin of statistics: precision, negative
predictive value, sensitivity, specificity and accuracy all
100%.](FUNCTIONS_TRAIN_TEST_files/figure-html/confusion_extended-1.png)
