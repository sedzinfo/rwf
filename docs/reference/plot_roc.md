# Plot ROC curves

Plots the receiver operating characteristic (ROC) curve of predicted
probabilities for a binary outcome, once with each class as the case.

## Usage

``` r
plot_roc(observed, predicted, base_size = 10, title = "")
```

## Arguments

- observed:

  vector of observed outcomes with two classes

- predicted:

  vector of predicted probabilities of the class that comes last when
  the classes are sorted, such as 1 of 0 and 1, or the second level of a
  factor

- base_size:

  base font size of the plots

- title:

  text added after "ROC" in the titles of the plots

## Value

list of two ggplot objects named "control, case" by their classes, one
with each class as the case; they are printed, and the list is returned
invisibly

## Details

The ROC curve plots the true positive rate (sensitivity) against the
false positive rate (1 - specificity) at each cut point \\t\\ of the
predicted probabilities \\\hat{p}\\. With the class that `predicted` is
for as the case: \$\$TPR(t) = P(\hat{p} \ge t \mid case), \quad FPR(t) =
P(\hat{p} \ge t \mid control)\$\$ The area under the curve (AUC) is the
probability that a case gets a higher prediction than a control, ties
counting half. With \\n_1\\ cases \\i\\ and \\n_0\\ controls \\j\\:
\$\$AUC = \frac{1}{n_1 n_0} \sum\_{i=1}^{n_1} \sum\_{j=1}^{n_0}
\psi(\hat{p}\_i, \hat{p}\_j)\$\$ where \\\psi(a, b)\\ is 1 when \\a \>
b\\, 1/2 when \\a = b\\ and 0 when \\a \< b\\. The 95% confidence
interval of the AUC is DeLong's, as
[`pROC::ci.auc()`](https://rdrr.io/pkg/pROC/man/ci.auc.html) computes
it: \$\$AUC \pm z\_{0.975} \sqrt{\frac{S_1}{n_1} + \frac{S_0}{n_0}}\$\$
\$\$S_1 = \frac{1}{n_1 - 1} \sum\_{i=1}^{n_1} (V_i - AUC)^2, \quad V_i =
\frac{1}{n_0} \sum\_{j=1}^{n_0} \psi(\hat{p}\_i, \hat{p}\_j)\$\$ \$\$S_0
= \frac{1}{n_0 - 1} \sum\_{j=1}^{n_0} (V_j - AUC)^2, \quad V_j =
\frac{1}{n_1} \sum\_{i=1}^{n_1} \psi(\hat{p}\_i, \hat{p}\_j)\$\$ Its
limits are kept between 0 and 1. With one case or one control there is
no interval (NA).

The direction follows from `predicted`: with the class that comes last
as the case, the cases should get the higher predictions (direction
"\<"); with the other class as the case, the controls should (direction
"\>"). Both plots show the same AUC, and their curves are mirror images.
Predictions that point the wrong way show an AUC below 50%; the
automatic direction of
[`pROC::roc()`](https://rdrr.io/pkg/pROC/man/roc.html) would turn them
around and show more than 50%.

Rows where `observed` or `predicted` is missing are left out, and
Observations in the caption counts the others.

## Examples

``` r
# Example with random observed and predicted values
observed <- rbinom(n = 100, size = 1, prob = 0.5)
predicted <- runif(n = 100)
plot_roc(observed = observed, predicted = predicted)



# Example with generated correlation matrix
df1 <- data.frame(matrix(0.999, ncol = 2, nrow = 2))
correlation_matrix <- as.matrix(df1)
diag(correlation_matrix) <- 1
df1 <- generate_correlation_matrix(correlation_matrix = correlation_matrix, nrows = 1000)
df1$X1 <- ifelse(abs(df1$X1) < 1, 0, 1)
df1$X2 <- abs(df1$X2)
df1$X2 <- (df1$X2 - min(df1$X2)) / (max(df1$X2) - min(df1$X2))
plot_roc(observed = round(abs(df1$X1), 0), predicted = abs(df1$X2))



# The same predictions turned around: the AUC is below one half
plot_roc(observed = round(abs(df1$X1), 0), predicted = 1 - abs(df1$X2))

```
