# Invert a title grob horizontally

Helper used by `plot_duplicate_y_axis` to mirror a grob's width layout
and text alignment so it renders correctly on the right-hand side of a
plot.

## Usage

``` r
plot_hinvert_title_grob(grob)
```

## Arguments

- grob:

  A grob object (titleGrob or similar) to invert.

## Value

The modified grob.

## Examples

``` r
p <- ggplot(mtcars, aes(x = wt, y = mpg)) +
  geom_point()
g <- ggplot2::ggplotGrob(p)
ylab <- g$grobs[[which(g$layout$name == "ylab-l")]]
rwf:::plot_hinvert_title_grob(grob = ylab)
#> titleGrob[axis.title.y.left..titleGrob.1348] 
```
