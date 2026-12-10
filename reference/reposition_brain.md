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
#>  2 lh_ba… infe… left  banks… banks … temp… (((128.7587 103.8832, 13… dk    cort…
#>  3 lh_en… infe… left  entor… entorh… temp… (((80.22301 56.38881, 81… dk    cort…
#>  4 lh_fr… infe… left  front… fronta… fron… (((2.030076 49.23151, 2.… dk    cort…
#>  5 lh_fu… infe… left  fusif… fusifo… temp… (((178.1015 80.14165, 18… dk    cort…
#>  6 lh_in… infe… left  infer… inferi… pari… (((158.8127 109.6408, 15… dk    cort…
#>  7 lh_in… infe… left  infer… inferi… temp… (((82.07919 72.05256, 83… dk    cort…
#>  8 lh_in… infe… left  insula insula  insu… (((55.14949 81.88148, 58… dk    cort…
#>  9 lh_is… infe… left  isthm… isthmu… cing… (((147.1074 46.26382, 14… dk    cort…
#> 10 lh_la… infe… left  later… latera… occi… (((174.6253 94.42658, 17… dk    cort…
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
#>  2 lh_ba… infe… left  banks… banks … temp… (((128.7587 103.8832, 13… dk    cort…
#>  3 lh_en… infe… left  entor… entorh… temp… (((80.22301 56.38881, 81… dk    cort…
#>  4 lh_fr… infe… left  front… fronta… fron… (((2.030076 49.23151, 2.… dk    cort…
#>  5 lh_fu… infe… left  fusif… fusifo… temp… (((178.1015 80.14165, 18… dk    cort…
#>  6 lh_in… infe… left  infer… inferi… pari… (((158.8127 109.6408, 15… dk    cort…
#>  7 lh_in… infe… left  infer… inferi… temp… (((82.07919 72.05256, 83… dk    cort…
#>  8 lh_in… infe… left  insula insula  insu… (((55.14949 81.88148, 58… dk    cort…
#>  9 lh_is… infe… left  isthm… isthmu… cing… (((147.1074 46.26382, 14… dk    cort…
#> 10 lh_la… infe… left  later… latera… occi… (((174.6253 94.42658, 17… dk    cort…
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
#>  2 lh_ba… infe… left  banks… banks … temp… (((128.7587 103.8832, 13… dk    cort…
#>  3 lh_en… infe… left  entor… entorh… temp… (((80.22301 56.38881, 81… dk    cort…
#>  4 lh_fr… infe… left  front… fronta… fron… (((2.030076 49.23151, 2.… dk    cort…
#>  5 lh_fu… infe… left  fusif… fusifo… temp… (((178.1015 80.14165, 18… dk    cort…
#>  6 lh_in… infe… left  infer… inferi… pari… (((158.8127 109.6408, 15… dk    cort…
#>  7 lh_in… infe… left  infer… inferi… temp… (((82.07919 72.05256, 83… dk    cort…
#>  8 lh_in… infe… left  insula insula  insu… (((55.14949 81.88148, 58… dk    cort…
#>  9 lh_is… infe… left  isthm… isthmu… cing… (((147.1074 46.26382, 14… dk    cort…
#> 10 lh_la… infe… left  later… latera… occi… (((174.6253 94.42658, 17… dk    cort…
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
#>  2 lh_ba… infe… left  banks… banks … temp… (((128.7587 103.8832, 13… dk    cort…
#>  3 lh_en… infe… left  entor… entorh… temp… (((80.22301 56.38881, 81… dk    cort…
#>  4 lh_fr… infe… left  front… fronta… fron… (((2.030076 49.23151, 2.… dk    cort…
#>  5 lh_fu… infe… left  fusif… fusifo… temp… (((178.1015 80.14165, 18… dk    cort…
#>  6 lh_in… infe… left  infer… inferi… pari… (((158.8127 109.6408, 15… dk    cort…
#>  7 lh_in… infe… left  infer… inferi… temp… (((82.07919 72.05256, 83… dk    cort…
#>  8 lh_in… infe… left  insula insula  insu… (((55.14949 81.88148, 58… dk    cort…
#>  9 lh_is… infe… left  isthm… isthmu… cing… (((147.1074 46.26382, 14… dk    cort…
#> 10 lh_la… infe… left  later… latera… occi… (((174.6253 94.42658, 17… dk    cort…
#> # ℹ 176 more rows
#> # ℹ 1 more variable: colour <chr>

# \donttest{
reposition_brain(aseg(), nrow = 2)
#> Simple feature collection with 78 features and 9 fields
#> Geometry type: MULTIPOLYGON
#> Dimension:     XY
#> Bounding box:  xmin: -3.591703 ymin: -3.591703 xmax: 342.523 ymax: 362.762
#> CRS:           NA
#> First 10 features:
#>                  label    view    hemi           region
#> 1               cortex axial_2    <NA>             <NA>
#> 4           Brain-Stem axial_2 midline       brain stem
#> 7          CC_Anterior axial_2 midline      cc anterior
#> 9           CC_Central axial_2 midline       cc central
#> 12     CC_Mid_Anterior axial_2 midline  cc mid anterior
#> 15    CC_Mid_Posterior axial_2 midline cc mid posterior
#> 18        CC_Posterior axial_2 midline     cc posterior
#> 21 Left-Accumbens-area axial_2    left   accumbens area
#> 24       Left-Amygdala axial_2    left         amygdala
#> 27        Left-Caudate axial_2    left          caudate
#>                          display       structure atlas        type  colour
#> 1                           <NA>            <NA>  aseg subcortical    <NA>
#> 4                     brain stem       brainstem  aseg subcortical #779FB0
#> 7       corpus callosum anterior corpus callosum  aseg subcortical #0000FF
#> 9        corpus callosum central corpus callosum  aseg subcortical #0000A0
#> 12  corpus callosum mid-anterior corpus callosum  aseg subcortical #0000D0
#> 15 corpus callosum mid-posterior corpus callosum  aseg subcortical #000070
#> 18     corpus callosum posterior corpus callosum  aseg subcortical #000040
#> 21                     accumbens   basal ganglia  aseg subcortical #FFA500
#> 24                      amygdala          limbic  aseg subcortical #67FFFF
#> 27                       caudate   basal ganglia  aseg subcortical #7ABADC
#>                          geometry
#> 1  MULTIPOLYGON (((50.0625 16....
#> 4  MULTIPOLYGON (((71.51488 63...
#> 7  MULTIPOLYGON (((80.25 136, ...
#> 9  MULTIPOLYGON (((78.5 99.125...
#> 12 MULTIPOLYGON (((79.0625 107...
#> 15 MULTIPOLYGON (((81.375 92, ...
#> 18 MULTIPOLYGON (((84.5 60.187...
#> 21 MULTIPOLYGON (((69.6875 121...
#> 24 MULTIPOLYGON (((53.0625 88,...
#> 27 MULTIPOLYGON (((71.96875 10...
reposition_brain(aseg(), views = c("sagittal_left", "axial_2"))
#> Simple feature collection with 51 features and 9 fields
#> Geometry type: MULTIPOLYGON
#> Dimension:     XY
#> Bounding box:  xmin: -3.459625 ymin: -3.459625 xmax: 349.4221 ymax: 172.3971
#> CRS:           NA
#> First 10 features:
#>                  label          view    hemi           region
#> 3               cortex sagittal_left    <NA>             <NA>
#> 6           Brain-Stem sagittal_left midline       brain stem
#> 8          CC_Anterior sagittal_left midline      cc anterior
#> 11          CC_Central sagittal_left midline       cc central
#> 14     CC_Mid_Anterior sagittal_left midline  cc mid anterior
#> 17    CC_Mid_Posterior sagittal_left midline cc mid posterior
#> 20        CC_Posterior sagittal_left midline     cc posterior
#> 23 Left-Accumbens-area sagittal_left    left   accumbens area
#> 26       Left-Amygdala sagittal_left    left         amygdala
#> 29        Left-Caudate sagittal_left    left          caudate
#>                          display       structure atlas        type  colour
#> 3                           <NA>            <NA>  aseg subcortical    <NA>
#> 6                     brain stem       brainstem  aseg subcortical #779FB0
#> 8       corpus callosum anterior corpus callosum  aseg subcortical #0000FF
#> 11       corpus callosum central corpus callosum  aseg subcortical #0000A0
#> 14  corpus callosum mid-anterior corpus callosum  aseg subcortical #0000D0
#> 17 corpus callosum mid-posterior corpus callosum  aseg subcortical #000070
#> 20     corpus callosum posterior corpus callosum  aseg subcortical #000040
#> 23                     accumbens   basal ganglia  aseg subcortical #FFA500
#> 26                      amygdala          limbic  aseg subcortical #67FFFF
#> 29                       caudate   basal ganglia  aseg subcortical #7ABADC
#>                          geometry
#> 3  MULTIPOLYGON (((34.75 77.07...
#> 6  MULTIPOLYGON (((97.4375 81....
#> 8  MULTIPOLYGON (((44.4375 94....
#> 11 MULTIPOLYGON (((60.03125 10...
#> 14 MULTIPOLYGON (((59.4375 106...
#> 17 MULTIPOLYGON (((83.25 102.4...
#> 20 MULTIPOLYGON (((93.23438 97...
#> 23 MULTIPOLYGON (((53 68.88281...
#> 26 MULTIPOLYGON (((75.5625 67....
#> 29 MULTIPOLYGON (((43.23438 93...
# }
```
