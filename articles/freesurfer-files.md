# Reading FreeSurfer stats files

FreeSurfer’s `recon-all` produces stats files with region-level measures
– cortical thickness, surface area, volume. The readers below pull those
files directly into data frames shaped for plotting, keeping region
names verbatim so they still match an atlas’s `label` column.

All three live in `ggseg.formats`, and ggseg does not re-export them, so
load that package too. This vignette is about getting those files onto a
brain; for what each reader expects and returns, see
[`vignette("reading-freesurfer", package = "ggseg.formats")`](https://ggsegverse.github.io/ggseg.formats/articles/reading-freesurfer.html).

``` r

library(ggseg)
library(ggseg.formats)
library(ggplot2)
library(dplyr)
```

## Reading a single stats file

After `recon-all` finishes, each subject has a `stats/` folder with
parcellation data.
[`read_freesurfer_stats()`](https://ggsegverse.github.io/ggseg.formats/reference/read_freesurfer_stats.html)
reads one file at a time:

``` r

subjects_dir <- Sys.getenv("SUBJECTS_DIR")
stats_file <- file.path(subjects_dir, "bert/stats/lh.aparc.stats")

data <- read_freesurfer_stats(stats_file)
data
```

The hemisphere is encoded in the filename (`lh.` or `rh.`). To match the
atlas, prepend it to the label column:

``` r

ggplot() +
  geom_brain(
    atlas = dk(),
    data = data |> mutate(label = paste0("lh_", label)),
    mapping = aes(fill = ThickAvg)
  )
```

## Reading stats files across subjects

[`read_atlas_files()`](https://ggsegverse.github.io/ggseg.formats/reference/read_atlas_files.html)
reads all matching stats files from a subjects directory. Pass a regular
expression to select the right files:

``` r

dat <- read_atlas_files(subjects_dir, "aparc.stats$")
dat
```

This reader adds the hemisphere prefixes itself, so the data is ready to
plot as it comes:

``` r

ggplot() +
  geom_brain(atlas = dk(), data = dat, mapping = aes(fill = ThickStd))
```

To show all metrics at once, pivot and facet:

``` r

library(tidyr)

long <- dat |>
  pivot_longer(-c(subject, label), names_to = "stat", values_to = "val")

ggplot() +
  geom_brain(
    atlas = dk(),
    data = group_by(long, stat),
    mapping = aes(fill = val)
  ) +
  facet_wrap(~stat)
```

## Reading FreeSurfer stats tables

FreeSurfer’s `aparcstats2table` and `asegstats2table` commands create
summary tables across subjects. Read these with
[`read_freesurfer_table()`](https://ggsegverse.github.io/ggseg.formats/reference/read_freesurfer_table.html):

``` r

table_path <- "path/to/aparc.volume.table"

read_freesurfer_table(table_path)
```

## Cleaning label suffixes

The labels in these tables carry the measure name as a suffix, which
stops them matching the atlas. `measure` strips it:

``` r

dat <- read_freesurfer_table(table_path, measure = "volume")
dat
```

## Filtering non-region rows

FreeSurfer tables include summary measures (total volume, ICV) that
don’t correspond to atlas regions. Filter them before plotting:

``` r

ggplot() +
  geom_brain(
    atlas = dk(),
    data = dat |> filter(grepl("lh|rh", label)),
    mapping = aes(fill = volume)
  )
```

The `grepl("lh|rh", label)` pattern keeps only hemisphere-specific rows.
