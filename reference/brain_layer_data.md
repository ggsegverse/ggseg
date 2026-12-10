# The drawn data for a brain plot's regions

[`ggplot2::layer_data()`](https://ggplot2.tidyverse.org/reference/ggplot_build.html)
takes a layer by position, and
[`geom_brain()`](https://ggsegverse.github.io/ggseg/reference/ggbrain.md)
adds two: the context backdrop first, so it draws underneath, then the
regions. `layer_data(p)` therefore returns the backdrop. This returns
the regions whatever the layer order, so inspecting a brain plot does
not depend on how many layers it happens to have.

## Usage

``` r
brain_layer_data(plot, context = FALSE)
```

## Arguments

- plot:

  A ggplot built with
  [`geom_brain()`](https://ggsegverse.github.io/ggseg/reference/ggbrain.md)
  or
  [`stat_brain()`](https://ggsegverse.github.io/ggseg/reference/stat_brain.md).

- context:

  When `TRUE`, return the context backdrop's data instead of the
  regions'.

## Value

A data.frame of the drawn data, as
[`ggplot2::layer_data()`](https://ggplot2.tidyverse.org/reference/ggplot_build.html)
returns.

## See also

[`geom_brain()`](https://ggsegverse.github.io/ggseg/reference/ggbrain.md)

## Examples

``` r
library(ggplot2)

p <- ggplot() + geom_brain(atlas = dk())

# the regions, whichever layer they are
head(brain_layer_data(p))
#>   PANEL group         label     view        x        y .group subgroup hemi
#> 1     1     7 lh_precentral inferior 89.11392 113.6705      1        1 left
#> 2     1     7 lh_precentral inferior 87.61784 112.5758      1        1 left
#> 3     1     7 lh_precentral inferior 86.86937 111.1942      1        1 left
#> 4     1     7 lh_precentral inferior 86.58694 107.4434      1        1 left
#> 5     1     7 lh_precentral inferior 87.09743 106.0757      1        1 left
#> 6     1     7 lh_precentral inferior 87.89112 105.5887      1        1 left
#>       region    display    lobe atlas     type .feature_id    fill colour
#> 1 precentral precentral frontal    dk cortical           7 #3C14DC grey35
#> 2 precentral precentral frontal    dk cortical           7 #3C14DC grey35
#> 3 precentral precentral frontal    dk cortical           7 #3C14DC grey35
#> 4 precentral precentral frontal    dk cortical           7 #3C14DC grey35
#> 5 precentral precentral frontal    dk cortical           7 #3C14DC grey35
#> 6 precentral precentral frontal    dk cortical           7 #3C14DC grey35
#>   linewidth linetype alpha
#> 1       0.2        1    NA
#> 2       0.2        1    NA
#> 3       0.2        1    NA
#> 4       0.2        1    NA
#> 5       0.2        1    NA
#> 6       0.2        1    NA

# and the backdrop behind them
head(brain_layer_data(p, context = TRUE))
#>   PANEL group      label     view        x        y .group subgroup hemi region
#> 1     1     1 lh_unknown inferior 60.39396 58.11272      1        1 left   <NA>
#> 2     1     1 lh_unknown inferior 62.17068 57.86255      1        1 left   <NA>
#> 3     1     1 lh_unknown inferior 63.44973 58.28338      1        1 left   <NA>
#> 4     1     1 lh_unknown inferior 64.14505 59.29921      1        1 left   <NA>
#> 5     1     1 lh_unknown inferior 64.36496 61.61740      1        1 left   <NA>
#> 6     1     1 lh_unknown inferior 65.15531 62.68913      1        1 left   <NA>
#>   display lobe atlas     type .feature_id colour fill linewidth linetype alpha
#> 1    <NA> <NA>    dk cortical           1 grey35 grey       0.2        1    NA
#> 2    <NA> <NA>    dk cortical           1 grey35 grey       0.2        1    NA
#> 3    <NA> <NA>    dk cortical           1 grey35 grey       0.2        1    NA
#> 4    <NA> <NA>    dk cortical           1 grey35 grey       0.2        1    NA
#> 5    <NA> <NA>    dk cortical           1 grey35 grey       0.2        1    NA
#> 6    <NA> <NA>    dk cortical           1 grey35 grey       0.2        1    NA
```
