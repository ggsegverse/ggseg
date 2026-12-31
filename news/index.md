# Changelog

## ggseg 2.2.1.9044

- The text geoms and the labelled snapshots follow ggseg.formats’
  title-cased `display` names, and `aseg`’s plots gain back `axial_1`,
  the view its rebuild restored. Requires ggseg.formats \>= 0.0.4.9078

## ggseg 2.2.1.9043

- Re-exports
  [`hippunfold()`](https://ggsegverse.github.io/ggseg.formats/reference/hippunfold.html),
  the HippUnfold hippocampal subfield atlas bundled with ggseg.formats
  0.0.4.9074;
  [`geom_brain()`](https://ggsegverse.github.io/ggseg/reference/ggbrain.md)
  draws it as it draws
  [`suit()`](https://ggsegverse.github.io/ggseg.formats/reference/suit.html).

## ggseg 2.2.1.9042

A major release. Atlas geometry now comes from the re-keyed
`ggseg.formats` atlases, and
[`geom_brain()`](https://ggsegverse.github.io/ggseg/reference/ggbrain.md)
is rebuilt on a `Stat`, so faceting, inherited
`data`/[`aes()`](https://ggplot2.tidyverse.org/reference/aes.html) and
outline aesthetics work the way ggplot2 users expect. Several of these
changes alter existing figures; read the breaking changes before
upgrading.

### Breaking changes

- `region` holds short keys (`"superiorparietal"`) and the spelled-out
  names moved to `display`. Re-key data joined by `region` with
  [`legacy_region_map()`](https://ggsegverse.github.io/ggseg.formats/reference/legacy_region_map.html),
  or join by the schema-stable `label`.
- [`geom_brain()`](https://ggsegverse.github.io/ggseg/reference/ggbrain.md)
  draws the context backdrop as a layer of its own beneath the regions,
  so `p$layers[[1]]` and `layer_data(p)` return the backdrop. Use
  [`brain_layer_data()`](https://ggsegverse.github.io/ggseg/reference/brain_layer_data.md)
  for the region data, and `context_fill` to colour the backdrop.
- `na.value` colours only regions your data has no value for; it no
  longer also sets the backdrop colour.
- `GeomBrain` is now the polygon geom. The sf geom it used to be is
  exported as `GeomBrainSf`.
- [`geom_brain()`](https://ggsegverse.github.io/ggseg/reference/ggbrain.md)
  gained `fun`, positionally before `show.legend`; name `show.legend`
  and `inherit.aes` if you passed them positionally.
- Multiple `data` rows per region are combined with `fun` (default
  `mean`) instead of overplotted, with a warning once per session. Pass
  `fun = dplyr::last` for the old behaviour; non-numeric columns take
  the first value.
- [`aes()`](https://ggplot2.tidyverse.org/reference/aes.html) mappings
  for `x`, `y`, `group` and `subgroup` are ignored with a warning; they
  are derived from the atlas geometry.
- Polygon draw order follows your data’s row order, later rows on top;
  regions with no value stay underneath in atlas order
  ([\#162](https://github.com/ggsegverse/ggseg/issues/162)).
- [`position_brain()`](https://ggsegverse.github.io/ggseg/reference/position_brain.md)
  ignores the `hemi` term for slice-based atlases, with a warning, so
  `hemi ~ view` plots lay out differently.
- [`brain_join()`](https://ggsegverse.github.io/ggseg/reference/brain_join.md)
  auto-detects `by` as `label`, `region` and `hemi` only, not every
  shared column; pass `by =` for any other join
  ([\#217](https://github.com/ggsegverse/ggseg/issues/217)).
- [`geom_brain()`](https://ggsegverse.github.io/ggseg/reference/ggbrain.md),
  [`geom_brain_text()`](https://ggsegverse.github.io/ggseg/reference/geom_brain_text.md)
  and
  [`brain_join()`](https://ggsegverse.github.io/ggseg/reference/brain_join.md)
  key on `label` alone when the data carries it, since it is unique per
  atlas row.
- The atlas type `wm` is renamed `white_matter`, and takes the same axis
  scales as a subcortical atlas, labelled by view.
- [`scale_brain2()`](https://ggsegverse.github.io/ggseg/reference/scale_brain2-deprecated.md),
  [`scale_colour_brain2()`](https://ggsegverse.github.io/ggseg/reference/scale_brain2-deprecated.md)
  and
  [`scale_color_brain2()`](https://ggsegverse.github.io/ggseg/reference/scale_brain2-deprecated.md)
  are defunct and error, naming their `*_manual()` replacement.
  [`scale_fill_brain2()`](https://ggsegverse.github.io/ggseg/reference/scale_brain2-deprecated.md)
  still warns.
- An argument
  [`geom_brain()`](https://ggsegverse.github.io/ggseg/reference/ggbrain.md)
  or
  [`stat_brain()`](https://ggsegverse.github.io/ggseg/reference/stat_brain.md)
  does not take is reported rather than silently dropped.
- Requires R \>= 4.2 and `ggseg.formats (>= 0.0.4.9060)`.

### Deprecations

- Passing an sf-backed atlas to
  [`geom_brain()`](https://ggsegverse.github.io/ggseg/reference/ggbrain.md)
  is deprecated. It still draws, but converts on every build; convert
  once with
  [`ggseg.formats::as_polygon_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/as_polygon_atlas.html),
  or use
  [`ggplot2::geom_sf()`](https://ggplot2.tidyverse.org/reference/ggsf.html).
- [`scale_continous_brain()`](https://ggsegverse.github.io/ggseg/reference/scale_continous_brain.md)
  is renamed
  [`scale_continuous_brain()`](https://ggsegverse.github.io/ggseg/reference/scale_continuous_brain.md);
  the misspelling remains as a deprecated alias.

### New features

- [`geom_brain_text()`](https://ggsegverse.github.io/ggseg/reference/geom_brain_text.md)
  and
  [`geom_brain_label()`](https://ggsegverse.github.io/ggseg/reference/geom_brain_text.md)
  write region names onto a brain, anchored inside the region rather
  than at its centroid. Added after a
  [`geom_brain()`](https://ggsegverse.github.io/ggseg/reference/ggbrain.md)
  layer they inherit its atlas, layout, hemisphere and view; pass `data`
  to name a subset.
- The label geoms take `nudge_x`/`nudge_y` in atlas units, drawing a
  leader line back to the region, tuned with `box.padding`,
  `point.padding` and `min.segment.length`.
- [`stat_brain()`](https://ggsegverse.github.io/ggseg/reference/stat_brain.md)
  and `StatBrain`, the stat-first spelling of
  [`geom_brain()`](https://ggsegverse.github.io/ggseg/reference/ggbrain.md).
- [`geom_brain()`](https://ggsegverse.github.io/ggseg/reference/ggbrain.md)
  and
  [`stat_brain()`](https://ggsegverse.github.io/ggseg/reference/stat_brain.md)
  gain `context_fill`, the colour of the context backdrop (default
  `"grey"`).
- [`brain_layer_data()`](https://ggsegverse.github.io/ggseg/reference/brain_layer_data.md)
  returns a brain plot’s region data whatever the layer order, with
  `context = TRUE` for the backdrop.
- [`brain_test_plot()`](https://ggsegverse.github.io/ggseg/reference/brain_test_plot.md)
  builds a minimal, deterministic atlas plot, the canonical construction
  for `vdiffr` snapshots across the ggsegverse.
- The read-only `ggseg.formats` accessors are re-exported, so
  [`atlas_core()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_core.html),
  [`atlas_regions()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_regions.html),
  [`atlas_labels()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_labels.html),
  [`atlas_display()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_display.html),
  [`atlas_palette()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_palette.html),
  [`atlas_plot_palette()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_plot_palette.html),
  [`atlas_geom()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_geom.html),
  [`atlas_polygons()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_polygons.html),
  [`atlas_sf()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_sf.html),
  [`atlas_vertices()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_vertices.html),
  [`atlas_meshes()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_meshes.html),
  [`atlas_centerlines()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_centerlines.html),
  [`atlas_context()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_context.html),
  [`atlas_undrawn()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_undrawn.html),
  [`atlas_data()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_data.html),
  [`atlas_hemi()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_hemi.html),
  [`atlas_name()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_name.html),
  [`atlas_type()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_type.html),
  [`atlas_geometry_type()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_geometry_type.html),
  [`atlas_space()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_space.html),
  [`atlas_template()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_template.html),
  [`atlas_surface()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_template.html),
  [`atlas_views()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_views.html),
  [`atlas_views_empty()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_views_empty.html),
  [`atlas_provenance()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_provenance.html),
  [`atlas_region_semantics()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_region_semantics.html),
  [`atlas_schema()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_schema_version.html),
  [`atlas_schema_version()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_schema_version.html),
  [`atlas_schema_is_current()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_schema_version.html),
  [`has_atlas_geom()`](https://ggsegverse.github.io/ggseg.formats/reference/has_atlas_geometry.html),
  [`has_atlas_3d()`](https://ggsegverse.github.io/ggseg.formats/reference/has_atlas_geometry.html),
  [`has_atlas_vertices()`](https://ggsegverse.github.io/ggseg.formats/reference/has_atlas_geometry.html),
  [`has_atlas_meshes()`](https://ggsegverse.github.io/ggseg.formats/reference/has_atlas_geometry.html),
  [`has_atlas_centerlines()`](https://ggsegverse.github.io/ggseg.formats/reference/has_atlas_geometry.html),
  [`is_atlas_polygon()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_geometry_type.html),
  [`is_atlas_sf()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_geometry_type.html)
  and
  [`legacy_region_map()`](https://ggsegverse.github.io/ggseg.formats/reference/legacy_region_map.html)
  work after [`library(ggseg)`](https://ggsegverse.github.io/ggseg/)
  alone ([\#183](https://github.com/ggsegverse/ggseg/issues/183)). The
  atlas-editing verbs stay in `ggseg.extra`.
- `views =` accepts a view name in any case, so
  `reposition_brain(aseg(), views = "Sagittal_left")` works.

### Bug fixes

- The unmatched-data warning no longer fires on correct data: the
  context backdrop no longer inherits the plot’s data
  ([\#217](https://github.com/ggsegverse/ggseg/issues/217)).

- [`geom_brain()`](https://ggsegverse.github.io/ggseg/reference/ggbrain.md)
  respects `data` and aesthetics set in the top-level
  [`ggplot()`](https://ggplot2.tidyverse.org/reference/ggplot.html) call
  ([\#158](https://github.com/ggsegverse/ggseg/issues/158)), and maps
  `aes(colour = )` and `aes(linewidth = )` to region outlines
  ([\#160](https://github.com/ggsegverse/ggseg/issues/160)).

- A `label` aesthetic no longer silently loses every value, including
  when `label` is mapped to another column
  ([\#217](https://github.com/ggsegverse/ggseg/issues/217)).

- `facet_wrap(~hemi)` on a slice atlas keeps the brain outline behind
  every panel instead of filing it into an unlabelled `NA` panel
  ([\#217](https://github.com/ggsegverse/ggseg/issues/217)).

- Faceting no longer needs
  [`dplyr::group_by()`](https://dplyr.tidyverse.org/reference/group_by.html);
  the geometry is recomputed per panel by `StatBrain`.

- Filtering on `hemi` no longer deletes an atlas’s backdrop, and
  `geom_brain(hemi = )` draws the medial wall again
  ([\#210](https://github.com/ggsegverse/ggseg/issues/210)).

- A mapped `fill` no longer paints the context backdrop as one parcel
  ([\#182](https://github.com/ggsegverse/ggseg/issues/182)).

- [`geom_brain()`](https://ggsegverse.github.io/ggseg/reference/ggbrain.md)
  draws context behind structures whatever order the atlas stores its
  geometry in ([\#181](https://github.com/ggsegverse/ggseg/issues/181)).

- Colour is resolved at draw time from
  [`atlas_plot_palette()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_plot_palette.html),
  keyed on `label`, so an atlas shipping no palette no longer draws
  every region in the same ink, and a top-level `aes(fill = )` wins over
  the default.

- A zero-row `data` draws the bare atlas instead of erroring on the
  mapped column
  ([\#217](https://github.com/ggsegverse/ggseg/issues/217)).

- [`geom_brain()`](https://ggsegverse.github.io/ggseg/reference/ggbrain.md)
  warns on rows of your `data` that match no region
  ([\#121](https://github.com/ggsegverse/ggseg/issues/121)), naming the
  unmatched keys and ignoring rows excluded by `hemi =` or `view =`.
  [`brain_join()`](https://ggsegverse.github.io/ggseg/reference/brain_join.md)’s
  warning carries the same `"ggseg_unmatched_data"` class.

- [`scale_x_brain()`](https://ggsegverse.github.io/ggseg/reference/scale_continuous_brain.md),
  [`scale_y_brain()`](https://ggsegverse.github.io/ggseg/reference/scale_continuous_brain.md),
  [`scale_labs_brain()`](https://ggsegverse.github.io/ggseg/reference/scale_continuous_brain.md)
  and
  [`annotate_brain()`](https://ggsegverse.github.io/ggseg/reference/annotate_brain.md)
  no longer require the optional `sf`; breaks and labels are unchanged.

- `geom_brain(position = )` applies a layout string or formula;
  previously anything but a
  [`position_brain()`](https://ggsegverse.github.io/ggseg/reference/position_brain.md)
  spec was silently dropped.

- Axis scales work for cerebellar atlases such as
  [`suit()`](https://ggsegverse.github.io/ggseg.formats/reference/suit.html);
  unsupported types error rather than producing empty scales.

- [`scale_continous_brain()`](https://ggsegverse.github.io/ggseg/reference/scale_continous_brain.md)
  returns a scale with breaks at its default `aesthetics`.

- `position_brain(views = )` and `reposition_brain(views = )` error with
  the atlas’s available views when none exist, and warn on individual
  missing views. `position_brain(zoom = )` warns on missing regions and
  resolves `zoom = TRUE` from `label` before `region`.

- `position_brain(hemi ~ view, nrow = 2)` errors instead of discarding
  the formula; `nrow`/`ncol` must be positive whole numbers and give
  each hemisphere/view pair its own cell.

- A layout formula variable containing a dot (e.g. `my.col ~ view`) is
  no longer dropped.

- [`scale_brain()`](https://ggsegverse.github.io/ggseg/reference/scale_brain.md)
  and friends error with the available atlas names when `name` is not an
  atlas.

- The deprecated `scale_*_brain()` scales warn at build time when no
  mapped value is a palette key.

- Laying out a data frame that mixes atlas types errors with an
  explanation. \# ggseg 2.2.1

- The test suite now builds its `sf` fixtures through the public atlas
  accessors instead of reaching into atlas internals, so tests no longer
  break when the internal atlas layout changes.

## ggseg 2.2.0

CRAN release: 2026-06-22

This release makes the **`sf` package optional**. ggseg now draws brains
from a lightweight polygon representation by default, so it installs and
plots even on systems where `sf` (and its GDAL / GEOS / PROJ system
libraries) is unavailable — including WebAssembly and air-gapped setups.

### sf is now optional

- **Your plotting code keeps working, without sf.**
  [`geom_brain()`](https://ggsegverse.github.io/ggseg/reference/ggbrain.md),
  [`position_brain()`](https://ggsegverse.github.io/ggseg/reference/position_brain.md),
  and
  [`annotate_brain()`](https://ggsegverse.github.io/ggseg/reference/annotate_brain.md)
  produce the same figures as before, now drawn without `sf`. `sf` has
  moved from Imports to Suggests.
- **Need the full sf toolkit?** To add region labels with
  [`geom_sf_label()`](https://ggplot2.tidyverse.org/reference/ggsf.html),
  layer other sf geoms, or wrangle the geometry directly, convert an
  atlas with
  [`as_sf_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/as_sf_atlas.html)
  and use
  [`ggplot2::geom_sf()`](https://ggplot2.tidyverse.org/reference/ggsf.html).
  See
  [`vignette("geom-sf")`](https://ggsegverse.github.io/ggseg/articles/geom-sf.md).
- The sf-backed
  [`geom_brain_sf()`](https://ggsegverse.github.io/ggseg/reference/geom_brain_sf.md)
  and
  [`position_brain_sf()`](https://ggsegverse.github.io/ggseg/reference/position_brain_sf.md)
  remain for a transition period but are deprecated and will be removed
  in a future release.

### New plotting features

- **Zoom in on regions of interest.** `position_brain(zoom = ...)` crops
  each view onto the regions you’re highlighting so they fill the panel,
  with the surrounding brain reduced to a tidy grey frame. Use
  `zoom = TRUE` to follow the regions in your data, or name them
  explicitly; `zoom_pad` sets the margin. Especially handy for focus
  atlases where only a few structures carry values.
- **Readable view labels.**
  [`annotate_brain()`](https://ggsegverse.github.io/ggseg/reference/annotate_brain.md)
  now places labels clear of the brain instead of on top of it. The new
  `padding` argument (5% of the plot height by default) controls the
  gap.
- **One annotation function.**
  [`annotate_brain()`](https://ggsegverse.github.io/ggseg/reference/annotate_brain.md)
  works with whichever `position` you gave the geom — there’s no
  separate labelling function to remember.
- **Hide context regions.** `geom_brain(context = FALSE)` drops the
  grey, unlabelled regions and tightens the layout around the regions
  you’re plotting.
- **Faceting.** Group your data with
  [`dplyr::group_by()`](https://dplyr.tidyverse.org/reference/group_by.html)
  and
  [`facet_wrap()`](https://ggplot2.tidyverse.org/reference/facet_wrap.html)
  /
  [`facet_grid()`](https://ggplot2.tidyverse.org/reference/facet_grid.html)
  draw the full atlas in every panel.
- **FreeSurfer labels.** Data keyed by `label` (e.g. `"lh_bankssts"`)
  now joins to the atlas directly, in addition to `region`.

### Other changes

- When no `fill` is mapped,
  [`geom_brain()`](https://ggsegverse.github.io/ggseg/reference/ggbrain.md)
  fills regions with the atlas’s own colours, and the stray “No shared
  levels” warning that appeared when filtering by hemisphere or view is
  gone.
- New
  [`coord_brain()`](https://ggsegverse.github.io/ggseg/reference/coord_brain.md)
  keeps brain proportions undistorted;
  [`geom_brain()`](https://ggsegverse.github.io/ggseg/reference/ggbrain.md)
  applies it automatically, so you rarely need to add it yourself.
- The deprecated
  [`scale_brain()`](https://ggsegverse.github.io/ggseg/reference/scale_brain.md)
  family keeps working with the current `ggseg.formats`.
- The `suit` cerebellar atlas is re-exported alongside
  [`dk()`](https://ggsegverse.github.io/ggseg.formats/reference/dk.html),
  [`aseg()`](https://ggsegverse.github.io/ggseg.formats/reference/aseg.html),
  and
  [`tracula()`](https://ggsegverse.github.io/ggseg.formats/reference/tracula.html).

## ggseg 2.1.1

CRAN release: 2026-04-16

- Fix minor bug with ggproto

## ggseg 2.1.0

CRAN release: 2026-04-03

- Support cerebellar atlas type in 2D view stacking. Cerebellar atlases
  now use the same stacking layout as subcortical atlases in
  [`position_brain()`](https://ggsegverse.github.io/ggseg/reference/position_brain.md).

## ggseg 2.0.0

CRAN release: 2026-02-19

This is a major release that simplifies the package architecture by
moving atlas data structures and utilities to the
[ggseg.formats](https://github.com/ggsegverse/ggseg.formats) package.

### Breaking changes

- [`ggseg()`](https://ggsegverse.github.io/ggseg/reference/ggseg.md) is
  now defunct and errors immediately. Use `ggplot() + geom_brain()`
  instead.

- Atlas data (`dk`, `aseg`) is no longer bundled in ggseg. Atlases are
  now provided by ggseg.formats and re-exported as functions:
  [`dk()`](https://ggsegverse.github.io/ggseg.formats/reference/dk.html),
  [`aseg()`](https://ggsegverse.github.io/ggseg.formats/reference/aseg.html),
  [`tracula()`](https://ggsegverse.github.io/ggseg.formats/reference/tracula.html).
  Code using the bare objects (e.g., `atlas = dk`) must be updated to
  `atlas = dk()`.

- The following functions have been removed and are now in
  ggseg.formats:
  [`as_brain_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/as_ggseg_atlas.html),
  [`is_brain_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/is_ggseg_atlas.html),
  [`brain_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_atlas.html),
  [`brain_regions()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_regions.html),
  [`brain_labels()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_labels.html),
  `brain_pal()`, `brain_pals_info()`,
  [`ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_atlas.html),
  [`as_ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/as_ggseg_atlas.html),
  [`is_ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/is_ggseg_atlas.html),
  [`read_freesurfer_stats()`](https://ggsegverse.github.io/ggseg.formats/reference/read_freesurfer_stats.html),
  [`read_freesurfer_table()`](https://ggsegverse.github.io/ggseg.formats/reference/read_freesurfer_table.html),
  [`read_atlas_files()`](https://ggsegverse.github.io/ggseg.formats/reference/read_atlas_files.html).

- [`scale_brain2()`](https://ggsegverse.github.io/ggseg/reference/scale_brain2-deprecated.md),
  [`scale_fill_brain2()`](https://ggsegverse.github.io/ggseg/reference/scale_brain2-deprecated.md),
  [`scale_colour_brain2()`](https://ggsegverse.github.io/ggseg/reference/scale_brain2-deprecated.md),
  and
  [`scale_color_brain2()`](https://ggsegverse.github.io/ggseg/reference/scale_brain2-deprecated.md)
  are deprecated in favour of
  [`scale_brain_manual()`](https://ggsegverse.github.io/ggseg/reference/scale_brain_manual.md),
  [`scale_fill_brain_manual()`](https://ggsegverse.github.io/ggseg/reference/scale_brain_manual.md),
  [`scale_colour_brain_manual()`](https://ggsegverse.github.io/ggseg/reference/scale_brain_manual.md),
  and
  [`scale_color_brain_manual()`](https://ggsegverse.github.io/ggseg/reference/scale_brain_manual.md).

- [`scale_brain()`](https://ggsegverse.github.io/ggseg/reference/scale_brain.md),
  [`scale_fill_brain()`](https://ggsegverse.github.io/ggseg/reference/scale_brain.md),
  [`scale_colour_brain()`](https://ggsegverse.github.io/ggseg/reference/scale_brain.md),
  and
  [`scale_color_brain()`](https://ggsegverse.github.io/ggseg/reference/scale_brain.md)
  are deprecated. Atlas palettes are now applied automatically by
  [`geom_brain()`](https://ggsegverse.github.io/ggseg/reference/ggbrain.md).

- The `side` argument in
  [`geom_brain()`](https://ggsegverse.github.io/ggseg/reference/ggbrain.md)
  and
  [`position_brain()`](https://ggsegverse.github.io/ggseg/reference/position_brain.md)
  has been renamed to `view`.

### New features

- New
  [`annotate_brain()`](https://ggsegverse.github.io/ggseg/reference/annotate_brain.md)
  function adds view labels (e.g., “left lateral”) to brain plots,
  respecting the layout from
  [`position_brain()`](https://ggsegverse.github.io/ggseg/reference/position_brain.md).

- New
  [`scale_brain_manual()`](https://ggsegverse.github.io/ggseg/reference/scale_brain_manual.md)
  family for applying custom named colour palettes to brain plots.

- [`position_brain()`](https://ggsegverse.github.io/ggseg/reference/position_brain.md)
  gains `nrow`, `ncol`, and `views` arguments for grid-based layout
  control of subcortical and tract atlases.

- `adapt_scales()` now accepts atlas objects directly (not just
  pre-converted coordinate data frames), and handles `"tract"` atlas
  types alongside subcortical.

- [`geom_brain()`](https://ggsegverse.github.io/ggseg/reference/ggbrain.md)
  now automatically applies the atlas colour palette when no `fill`
  aesthetic is mapped.

### Improvements

- Messaging uses cli for all user-facing output
  ([`brain_join()`](https://ggsegverse.github.io/ggseg/reference/brain_join.md)
  warnings and info messages).

- Rewrote and reorganised all vignettes with updated examples and
  renamed files for cleaner URLs.

- Added tracula (white matter tract) atlas as a re-export from
  ggseg.formats.

- Improved documentation throughout with updated roxygen2 docs.

## ggseg 1.6

#### ggseg 1.6.8

- Increased C++ standard to C++17 to comply with CRAN policies

### ggseg 1.6.7

- Fixed testthat issues with latest version of testthat
- Fixed vignette build issues on CRAN
- removed sf minimum version requirement

### ggseg 1.6.5

- Bump version to 1.6.5
- rm freesurfer dep
- rm old remnants
- update readme img
- switch cerebellum labels for wm, gm, fix
  [\#80](https://github.com/ggsegverse/ggseg/issues/80)
- fix aseg labels to original, fix
  [\#78](https://github.com/ggsegverse/ggseg/issues/78)
- add vis as categorical. fix
  [\#76](https://github.com/ggsegverse/ggseg/issues/76)
- change aseg data class , fix
  [\#56](https://github.com/ggsegverse/ggseg/issues/56)
- bump version, small CRAN fixes
- add sysreq
- fix axial to coronal in vignette
- change axial to coronal in aseg data
- re-add ggplot2 depends

### 1.6.4

- Added options `hemi` and `side` to geom
- improved
  [`position_brain()`](https://ggsegverse.github.io/ggseg/reference/position_brain.md)
  to accept character vector, and also support subcortical atlases
- Altered axial to coronal in aseg atlas

### 1.6.3.01

- fixed broken geom after changes to ggplot2 internals
- fixed spelling mistakes in docs

### ggseg 1.6.3

- removed function to display ggseg palettes
- preparations for CRAN submission
  - added examples to more functions
  - updated links

### ggseg 1.6.02

- bug fixes in atlas objects and method internals
- tests in vdiffr
- vctrs class for polygon ggseg data

### ggseg 1.6.02

- No longer depends on ggplot2, but imports it.
  - as is advised practice
  - users must explicitly load ggplot2 to access further ggplot2
    functions

### ggseg 1.6.01

- fixed installation issues by making sure package depends on R\>3.3 for
  polygon holes.

### ggseg 1.6.00

New large update, many new features. Of particular note is the
introduction of the brain sf geom, which improved speed, and
adaptability of the plots.

- [`ggseg()`](https://ggsegverse.github.io/ggseg/reference/ggseg.md)
  will stay for a while, but is superseded by a simple features geom
- `geom_brain` introduced as a new function to plot the atlas data
  - an sf geom provides a lot of new features to the package
  - more control over display of the slices through
    [`position_brain()`](https://ggsegverse.github.io/ggseg/reference/position_brain.md)
  - improved capabilities for atlases with regions that have holes
- new atlas class `brain_atlas` which contains simple features data
- new functions to allow compatibility between sf and polygon data
- utility functions to use on the atlas data for easy access to
  information
  - [`plot()`](https://rdrr.io/r/graphics/plot.default.html) functions
    for ggseg_atlas and brain_atlas classes for a quick look at atlases
  - `brain_regions` functions to easily extract the unique names of
    regions for an atlas
  - improved `print` method for atlases classes ggseg_atlas and
    brain_atlas

## ggseg 1.5

### ggseg 1.5.5

- dk atlas regions renamed to better reflect correct naming
  - pre central and post central are precentral and postcentral
- dk atlas now also includes the corpus callosum, as the original atlas
  contains

## ggseg 1.5

## ggseg 1.5.4

- dkt renamed to dk
  - the dkt (Desikan-Killiany-Tourville) atlas is not yet available
- atlas columns `area` renamed to `region`
  - to avoid confusion with the calculation of cortical/surface area
- dk atlas region name “medial orbito frontal” changed to “medial
  orbitofrontal”

### ggseg 1.5.3

- Split ggseg, and ggseg3d into two different packages

### ggseg 1.5.2

- Adapted to work with dplyr 0.8.1

### ggseg 1.5.1

- Changed ggseg_atlas-class to have nested columns for easier viewing
  and wrangling

### ggseg 1.5

- Changed atlas.info to function `atlas_info()`

- Changed brain.pal to function `brain_pal()`

- Changed atlas.info to function `atlas_info()`

- Reduced code necessary for `brain_pals_info`

- Simplified `display_brain_pal()`

- Moved palettes of ggsegExtra atlases to ggsegExtra package

- Added a `NEWS.md` file to track changes to the package.

&nbsp;

- Added compatibility with `grouped` data.frames
- Reduced internal atlases, to improve CRAN compatibility
- Added function to install extra atlases from github easily
- Changes vignettes to comply with new functionality
