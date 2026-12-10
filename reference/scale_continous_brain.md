# Deprecated spelling of `scale_continuous_brain()`

**\[deprecated\]**

Released as `scale_continous_brain()`, missing the second "u". Use
[`scale_continuous_brain()`](https://ggsegverse.github.io/ggseg/reference/scale_continuous_brain.md).

## Usage

``` r
scale_continous_brain(
  atlas = dk(),
  position = "dispersed",
  aesthetics = c("y", "x")
)
```

## Arguments

- atlas:

  A `ggseg_atlas` object or data.frame containing atlas data.

- position:

  Layout style: `"dispersed"` (default) or `"stacked"`.

- aesthetics:

  Which axis to scale: `"x"`, `"y"`, or `"labs"`.

## Value

A ggplot2 scale object.

## Examples

``` r
scale_continuous_brain()
#> <ScaleContinuousPosition>
#>  Range:  
#>  Limits:    0 --    1
```
