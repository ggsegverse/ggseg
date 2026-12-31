# Reposition brain slices

Repositions pre-joined sf atlas data (i.e. data and atlas already joined
to a single sf data frame) for control over final plot layout. For even
more detailed control, convert the "hemi" and "view" columns into
factors ordered by wanted order of appearance.

## Usage

``` r
reposition_brain(
  data,
  position = "horizontal",
  nrow = NULL,
  ncol = NULL,
  views = NULL
)
```

## Arguments

- data:

  sf-data.frame of joined brain atlas and data

- position:

  Position formula for slices. For cortical atlases, use formulas like
  `hemi ~ view`. For subcortical/tract atlases, use "horizontal",
  "vertical", or `type ~ .` for type-based layout.

- nrow:

  Number of rows for grid layout; cannot be combined with a `position`
  formula.

- ncol:

  Number of columns for grid layout; cannot be combined with a
  `position` formula.

- views:

  Character vector specifying view order. Names the data does not have
  are dropped with a warning.

## Value

sf-data.frame with re-positioned slices

## Details

This is the sf layout helper. It requires the `sf` package (an optional
dependency); for the sf-free default, build a layout with
[`position_brain()`](https://ggsegverse.github.io/ggseg/reference/position_brain.md)
and pass it to
[`geom_brain()`](https://ggsegverse.github.io/ggseg/reference/ggbrain.md).

## Examples

``` r
reposition_brain(dk(), hemi ~ view)
#> Simple feature collection with 186 features and 9 fields
#> Geometry type: MULTIPOLYGON
#> Dimension:     XY
#> Bounding box:  xmin: -9.862373 ymin: -9.862373 xmax: 996.0997 ymax: 330.184
#> CRS:           NA
#> # A tibble: 186 × 10
#>    label  view  hemi  region display lobe                   geometry atlas type 
#>  * <chr>  <chr> <chr> <chr>  <chr>   <chr>            <MULTIPOLYGON> <chr> <chr>
#>  1 lh_un… infe… left  NA     NA      NA    (((60.39396 58.11272, 62… dk    cort…
#>  2 lh_ba… infe… left  banks… Banks … temp… (((128.7587 103.8832, 13… dk    cort…
#>  3 lh_en… infe… left  entor… Entorh… temp… (((80.22301 56.38881, 81… dk    cort…
#>  4 lh_fr… infe… left  front… Fronta… fron… (((2.030076 49.23151, 2.… dk    cort…
#>  5 lh_fu… infe… left  fusif… Fusifo… temp… (((178.1015 80.14165, 18… dk    cort…
#>  6 lh_in… infe… left  infer… Inferi… pari… (((158.8127 109.6408, 15… dk    cort…
#>  7 lh_in… infe… left  infer… Inferi… temp… (((82.07919 72.05256, 83… dk    cort…
#>  8 lh_in… infe… left  insula Insula  insu… (((55.14949 81.88148, 58… dk    cort…
#>  9 lh_is… infe… left  isthm… Isthmu… cing… (((147.1074 46.26382, 14… dk    cort…
#> 10 lh_la… infe… left  later… Latera… occi… (((174.6253 94.42658, 17… dk    cort…
#> # ℹ 176 more rows
#> # ℹ 1 more variable: colour <chr>
reposition_brain(dk(), view ~ hemi)
#> Simple feature collection with 186 features and 9 fields
#> Geometry type: MULTIPOLYGON
#> Dimension:     XY
#> Bounding box:  xmin: -6.492108 ymin: -6.492108 xmax: 478.0366 ymax: 655.7029
#> CRS:           NA
#> # A tibble: 186 × 10
#>    label  view  hemi  region display lobe                   geometry atlas type 
#>  * <chr>  <chr> <chr> <chr>  <chr>   <chr>            <MULTIPOLYGON> <chr> <chr>
#>  1 lh_un… infe… left  NA     NA      NA    (((60.39396 58.11272, 62… dk    cort…
#>  2 lh_ba… infe… left  banks… Banks … temp… (((128.7587 103.8832, 13… dk    cort…
#>  3 lh_en… infe… left  entor… Entorh… temp… (((80.22301 56.38881, 81… dk    cort…
#>  4 lh_fr… infe… left  front… Fronta… fron… (((2.030076 49.23151, 2.… dk    cort…
#>  5 lh_fu… infe… left  fusif… Fusifo… temp… (((178.1015 80.14165, 18… dk    cort…
#>  6 lh_in… infe… left  infer… Inferi… pari… (((158.8127 109.6408, 15… dk    cort…
#>  7 lh_in… infe… left  infer… Inferi… temp… (((82.07919 72.05256, 83… dk    cort…
#>  8 lh_in… infe… left  insula Insula  insu… (((55.14949 81.88148, 58… dk    cort…
#>  9 lh_is… infe… left  isthm… Isthmu… cing… (((147.1074 46.26382, 14… dk    cort…
#> 10 lh_la… infe… left  later… Latera… occi… (((174.6253 94.42658, 17… dk    cort…
#> # ℹ 176 more rows
#> # ℹ 1 more variable: colour <chr>
reposition_brain(dk(), hemi + view ~ .)
#> Simple feature collection with 186 features and 9 fields
#> Geometry type: MULTIPOLYGON
#> Dimension:     XY
#> Bounding box:  xmin: -13.48094 ymin: -13.48094 xmax: 227.9312 ymax: 1361.575
#> CRS:           NA
#> # A tibble: 186 × 10
#>    label  view  hemi  region display lobe                   geometry atlas type 
#>  * <chr>  <chr> <chr> <chr>  <chr>   <chr>            <MULTIPOLYGON> <chr> <chr>
#>  1 lh_un… infe… left  NA     NA      NA    (((60.39396 58.11272, 62… dk    cort…
#>  2 lh_ba… infe… left  banks… Banks … temp… (((128.7587 103.8832, 13… dk    cort…
#>  3 lh_en… infe… left  entor… Entorh… temp… (((80.22301 56.38881, 81… dk    cort…
#>  4 lh_fr… infe… left  front… Fronta… fron… (((2.030076 49.23151, 2.… dk    cort…
#>  5 lh_fu… infe… left  fusif… Fusifo… temp… (((178.1015 80.14165, 18… dk    cort…
#>  6 lh_in… infe… left  infer… Inferi… pari… (((158.8127 109.6408, 15… dk    cort…
#>  7 lh_in… infe… left  infer… Inferi… temp… (((82.07919 72.05256, 83… dk    cort…
#>  8 lh_in… infe… left  insula Insula  insu… (((55.14949 81.88148, 58… dk    cort…
#>  9 lh_is… infe… left  isthm… Isthmu… cing… (((147.1074 46.26382, 14… dk    cort…
#> 10 lh_la… infe… left  later… Latera… occi… (((174.6253 94.42658, 17… dk    cort…
#> # ℹ 176 more rows
#> # ℹ 1 more variable: colour <chr>
reposition_brain(dk(), . ~ hemi + view)
#> Simple feature collection with 186 features and 9 fields
#> Geometry type: MULTIPOLYGON
#> Dimension:     XY
#> Bounding box:  xmin: -20.15408 ymin: -20.15408 xmax: 2035.562 ymax: 165.7548
#> CRS:           NA
#> # A tibble: 186 × 10
#>    label  view  hemi  region display lobe                   geometry atlas type 
#>  * <chr>  <chr> <chr> <chr>  <chr>   <chr>            <MULTIPOLYGON> <chr> <chr>
#>  1 lh_un… infe… left  NA     NA      NA    (((60.39396 58.11272, 62… dk    cort…
#>  2 lh_ba… infe… left  banks… Banks … temp… (((128.7587 103.8832, 13… dk    cort…
#>  3 lh_en… infe… left  entor… Entorh… temp… (((80.22301 56.38881, 81… dk    cort…
#>  4 lh_fr… infe… left  front… Fronta… fron… (((2.030076 49.23151, 2.… dk    cort…
#>  5 lh_fu… infe… left  fusif… Fusifo… temp… (((178.1015 80.14165, 18… dk    cort…
#>  6 lh_in… infe… left  infer… Inferi… pari… (((158.8127 109.6408, 15… dk    cort…
#>  7 lh_in… infe… left  infer… Inferi… temp… (((82.07919 72.05256, 83… dk    cort…
#>  8 lh_in… infe… left  insula Insula  insu… (((55.14949 81.88148, 58… dk    cort…
#>  9 lh_is… infe… left  isthm… Isthmu… cing… (((147.1074 46.26382, 14… dk    cort…
#> 10 lh_la… infe… left  later… Latera… occi… (((174.6253 94.42658, 17… dk    cort…
#> # ℹ 176 more rows
#> # ℹ 1 more variable: colour <chr>

# \donttest{
reposition_brain(aseg(), nrow = 2)
#> Simple feature collection with 86 features and 9 fields
#> Geometry type: MULTIPOLYGON
#> Dimension:     XY
#> Bounding box:  xmin: -3.591703 ymin: -3.591703 xmax: 357.5167 ymax: 362.762
#> CRS:           NA
#> First 10 features:
#>                      label    view    hemi            region           display
#> 1                   cortex axial_1    <NA>              <NA>              <NA>
#> 5               Brain-Stem axial_1 midline        brain stem        Brain Stem
#> 26           Left-Amygdala axial_1    left          amygdala          Amygdala
#> 33  Left-Cerebellum-Cortex axial_1    left cerebellum cortex Cerebellum Cortex
#> 36        Left-Hippocampus axial_1    left       hippocampus       Hippocampus
#> 63          Right-Amygdala axial_1   right          amygdala          Amygdala
#> 68 Right-Cerebellum-Cortex axial_1   right cerebellum cortex Cerebellum Cortex
#> 71       Right-Hippocampus axial_1   right       hippocampus       Hippocampus
#> 2                   cortex axial_2    <NA>              <NA>              <NA>
#> 6               Brain-Stem axial_2 midline        brain stem        Brain Stem
#>     structure atlas        type  colour                       geometry
#> 1        <NA>  aseg subcortical    <NA> MULTIPOLYGON (((31.28125 67...
#> 5   brainstem  aseg subcortical #779FB0 MULTIPOLYGON (((73.46875 87...
#> 26     limbic  aseg subcortical #67FFFF MULTIPOLYGON (((61.90625 93...
#> 33 cerebellum  aseg subcortical #E69422 MULTIPOLYGON (((79.75 51.39...
#> 36     limbic  aseg subcortical #DCD814 MULTIPOLYGON (((64.71875 93...
#> 63     limbic  aseg subcortical #67FFFF MULTIPOLYGON (((95.2106 93....
#> 68 cerebellum  aseg subcortical #E69422 MULTIPOLYGON (((79.75 50.58...
#> 71     limbic  aseg subcortical #DCD814 MULTIPOLYGON (((97.40625 93...
#> 2        <NA>  aseg subcortical    <NA> MULTIPOLYGON (((244.3312 15...
#> 6   brainstem  aseg subcortical #779FB0 MULTIPOLYGON (((270.6204 61...
reposition_brain(aseg(), views = c("sagittal_left", "axial_2"))
#> Simple feature collection with 51 features and 9 fields
#> Geometry type: MULTIPOLYGON
#> Dimension:     XY
#> Bounding box:  xmin: -3.424562 ymin: -3.424562 xmax: 345.8808 ymax: 172.3621
#> CRS:           NA
#> First 10 features:
#>                  label          view    hemi           region
#> 4               cortex sagittal_left    <NA>             <NA>
#> 8           Brain-Stem sagittal_left midline       brain stem
#> 10         CC_Anterior sagittal_left midline      cc anterior
#> 13          CC_Central sagittal_left midline       cc central
#> 16     CC_Mid_Anterior sagittal_left midline  cc mid anterior
#> 19    CC_Mid_Posterior sagittal_left midline cc mid posterior
#> 22        CC_Posterior sagittal_left midline     cc posterior
#> 25 Left-Accumbens-area sagittal_left    left   accumbens area
#> 29       Left-Amygdala sagittal_left    left         amygdala
#> 32        Left-Caudate sagittal_left    left          caudate
#>                          display       structure atlas        type  colour
#> 4                           <NA>            <NA>  aseg subcortical    <NA>
#> 8                     Brain Stem       brainstem  aseg subcortical #779FB0
#> 10      Corpus Callosum Anterior corpus callosum  aseg subcortical #0000FF
#> 13       Corpus Callosum Central corpus callosum  aseg subcortical #0000A0
#> 16  Corpus Callosum Mid-Anterior corpus callosum  aseg subcortical #0000D0
#> 19 Corpus Callosum Mid-Posterior corpus callosum  aseg subcortical #000070
#> 22     Corpus Callosum Posterior corpus callosum  aseg subcortical #000040
#> 25                     Accumbens   basal ganglia  aseg subcortical #FFA500
#> 29                      Amygdala          limbic  aseg subcortical #67FFFF
#> 32                       Caudate   basal ganglia  aseg subcortical #7ABADC
#>                          geometry
#> 4  MULTIPOLYGON (((41.625 70.4...
#> 8  MULTIPOLYGON (((97.4375 81....
#> 10 MULTIPOLYGON (((44.4375 94....
#> 13 MULTIPOLYGON (((60.03125 10...
#> 16 MULTIPOLYGON (((59.4375 106...
#> 19 MULTIPOLYGON (((83.25 102.4...
#> 22 MULTIPOLYGON (((93.23438 97...
#> 25 MULTIPOLYGON (((53 68.88281...
#> 29 MULTIPOLYGON (((75.5625 67....
#> 32 MULTIPOLYGON (((44.4375 94....
# }
```
