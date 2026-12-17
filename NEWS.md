# ggseg 2.2.1.9041

- `atlas_template()` is re-exported. ggseg imports
  ggseg.formats rather than attaching it, so only the deprecated
  `atlas_surface()` was reachable and following its advice gave
  `could not find function "atlas_template"`.

# ggseg (development version)

- An argument `geom_brain()` and `stat_brain()` do not take is reported
  rather than dropped in silence. `geom_brain(atlas = dk(), hemi = "left")`
  --- or any typo --- used to draw a figure that ignored it and say nothing.
  The layer now reports it the way every other ggplot2 geom does.

- Spelling failures fail `R CMD check`. `tests/spelling.R` ran with
  `error = FALSE` and this package has no `spelling.Rout.save`, so a
  misspelling was printed and the test passed.
- `Language` is en-GB, which is what the prose is. Declaring it drops 29
  words from `inst/WORDLIST` that an en-US dictionary had made necessary.
- The `geom_sf` vignette reaches the geometry through `atlas_sf()`. It used
  `atlas_geom()` and called the result a standard sf object; that accessor
  returns `brain_polygons`, which sf-compatible tools do not accept.
- `scale_continuous_brain()` is the correct spelling of what shipped as
  `scale_continous_brain()`, missing the second "u". The misspelling was the
  `@rdname` owner for `scale_x_brain()`, `scale_y_brain()` and
  `scale_labs_brain()`, so it had spread to four help pages. It stays as a
  deprecated alias, since it is on CRAN.
- `stat_brain()` carries the same guards as `geom_brain()`. They are a
  geom/stat pair in the ggplot2 sense -- one layer, two doors -- but the
  deprecated `side=` shim and the sf-atlas warning sat on `geom_brain()` only,
  so `stat_brain(side = "lateral")` silently drew all views instead of one and
  an sf atlas passed through it unremarked. Both now reach those guards
  through the shared constructor.
- The FreeSurfer vignette no longer claims ggseg re-exports the stats
  readers. It does not -- `read_freesurfer_stats()`, `read_atlas_files()` and
  `read_freesurfer_table()` live in ggseg.formats and are not reachable after
  `library(ggseg)` alone, which the vignette hid by running with
  `eval = FALSE`. It now loads ggseg.formats too.
- Removed `tests/testthat/test-read_freesurfer_stats.R` and the fixtures only
  it used. It was a stale copy of the ggseg.formats suite, testing three of
  that package's exports from this one and passing only because a helper
  attaches ggseg.formats when installed.
- The FreeSurfer vignette now covers only the plotting. What each reader
  expects and returns moved to
  `vignette("reading-freesurfer", package = "ggseg.formats")`, next to the
  code it describes.

- Regenerated the 24 vdiffr snapshots that the rebuilt bundled atlases moved
  (ggseg.formats 0.0.4.9051). Geometry only: no region, label, palette entry or
  view name changed. One exception worth knowing when reading the diff --
  `tracula`'s layout fixture keeps the first two labels per view and hemisphere
  by sorted label, and now that `rh.ar.bbr.prep` is drawn in the coronal view it
  takes a slot from `rh.fx.bbr.prep`, which appeared nowhere else. So a tract
  disappears from the five tracula layout snapshots and none replaces it.

- `atlas_surface()` is re-exported, so it is reachable after
  `library(ggseg)` like the other ggseg.formats accessors.

- The polygon layer reports an unmatched data row with
  `ggseg.formats::warn_unmatched_atlas_data()` rather than its own copy of
  the warning, so its wording changes and it names the unmatched keys. It
  no longer counts a row the layer was told not to draw, with `hemi=` or
  `view=`, as one the atlas lacks.
- `brain_join()`'s unmatched-row warning carries the
  `"ggseg_unmatched_data"` class, as the layer's already did, so it can be
  caught with `tryCatch()` or silenced on its own.

- `atlas_space()` is re-exported, so it is reachable after `library(ggseg)`
  like the other ggseg.formats accessors.

- The private `order_context_first()` is gone; the draw-order rule now comes
  from `ggseg.formats::draw_context_first()`, so context is decided in one
  place for the whole ecosystem.

- The private `has_sf()`/`require_sf()` pair is gone; the sf guard now comes
  from `ggseg.formats::require_sf()`, which takes the "use this instead"
  pointer as an argument so each package keeps naming its own route.

- `geom_brain()`, `geom_brain_text()` and `brain_join()` resolve their join
  keys with `ggseg.formats::resolve_join_keys()`, the same rule ggseg3d uses,
  so the three cannot drift apart. `label` is now taken on its own when the
  data carries it: it is unique per atlas row, so a `region` beside it could
  only remove matches, and a row with the right label and a stale region
  matched nothing and was dropped silently.

- `scale_brain2()`, `scale_colour_brain2()` and `scale_color_brain2()` are
  defunct and now error, naming their `*_manual()` replacement. They have
  warned since 1.7.0 and nothing in the ecosystem calls them.
  `scale_fill_brain2()` still warns: ten atlas build scripts use it.

- `views =` accepts a view name in any case, as the ggseg.formats atlas verbs
  already did. `reposition_brain(aseg(), views = "Sagittal_left")` aborted with
  "None of the requested views are in the atlas" while
  `atlas_view_keep(aseg(), "SAGITTAL_LEFT")` succeeded.

- Follows ggseg.formats in renaming the atlas type `wm` to `white_matter`,
  and reads the slice-drawn types from `atlas_types()` rather than listing
  them, so a future type is drawn rather than refused.
- `geom_brain_text()` keys on every join key the data carries, as
  `geom_brain()` does. Data keyed on `region` and `hemi` matched on `region`
  alone, so a left-hemisphere row's text was also drawn on the right.
- The row aggregation behind `geom_brain()` is now `ggseg.formats`'
  `aggregate_brain_values()` rather than a private copy of it, so `ggseg` and
  `ggseg3d` collapse duplicate rows the same way.
- `geom_brain()` joins `label`-keyed data even when `label` is mapped to
  something else, e.g. `aes(fill = v, label = txt)`. The join keys now travel
  under internal aesthetic names, so the mapping and the atlas key no longer
  compete for one column; the warning that case used to raise is gone with it.
  A facet variable a mapping points elsewhere still warns
  (`ggseg_shadowed_facet_column`), because panels are resolved by column name.

A major release. The atlas geometry now comes from the re-keyed
`ggseg.formats` atlases (`>= 0.0.4.9008`), and `geom_brain()` has been rebuilt
on a `Stat` so that faceting, inherited `data`/`aes()`, and outline aesthetics
work the way ggplot2 users expect. Several of those fixes change existing
figures, so read the breaking changes before upgrading.

## Breaking changes

- `brain_join()` auto-detects `by` as the atlas join keys (`label`, `region`,
  `hemi`) only, not every shared column name, matching `geom_brain()`. Data
  keyed on another shared column -- `dk()` carries `lobe` -- now errors rather
  than joining; pass `by = "lobe"` to keep that join (#217).

- Passing an sf-backed atlas to `geom_brain()` is deprecated. It still draws:
  `geom_brain()` converts it with `atlas_polygons()`, but it does so on every
  build of the plot. Convert once with `ggseg.formats::as_polygon_atlas()`, or
  use `ggplot2::geom_sf()` directly for an sf workflow.

- **`geom_brain()` adds two layers.** The context backdrop is drawn by a layer
  of its own, underneath the regions, so a mapped `fill` cannot reach it and it
  claims no legend key (#182). `layer_data(p)` and `p$layers[[1]]` therefore
  return the backdrop; use `brain_layer_data()` for the regions.

- **`na.value` no longer sets the backdrop colour.** It now means what it says
  on a fill scale -- the colour of regions your data has no value for -- and
  the backdrop takes `context_fill` instead. Previously one setting did both,
  so reddening `na.value` to find your data's gaps also reddened the whole
  silhouette. Code that set `na.value` to style the backdrop wants
  `context_fill`.

- **Region keys changed.** The `region` column now holds short keys (e.g.
  `"superiorparietal"`) and the spelled-out names moved to `display`. **Any
  user data joined by `region` must be re-keyed**; `geom_brain()` warns that
  the rows were not merged. Use `ggseg.formats::legacy_region_map()` to
  translate, or join by the schema-stable `label` instead. Requires
  `ggseg.formats (>= 0.0.4.9008)`.

- **`GeomBrain` is a different object**: the polygon geom backing the default
  `geom_brain()`. The sf geom it used to be is now `GeomBrainSf`, which this
  release exports as a migration target. The export name did not change, so
  extension code reaching for `GeomBrain` fails as a rendering error rather
  than an object-not-found error.

- **`geom_brain()` gained `fun`, positionally before `show.legend`.** Callers
  passing `show.legend` or `inherit.aes` positionally shift by one -- name
  those arguments.

- **Multiple `data` rows per region are combined, not overplotted.** `fun`
  (default `mean`) reduces them within each panel; it used to be last-wins.
  `geom_brain()` warns once per session when `fun` collapses rows. Pass
  `fun = dplyr::last` for the old numeric behaviour. Non-numeric columns
  take the first value regardless of `fun`.

- **`aes()` mappings for `x`, `y`, `group` and `subgroup` are ignored, with a
  warning.** They are derived from the atlas geometry, so mapping them
  corrupted the rendering silently.

- **Polygon draw order follows your data's row order** (later rows on top);
  regions you supply no value for stay underneath in atlas order. `arrange()`
  your data to control layering. Visual-only, but it restacks overlapping
  outlines (#162).

- **`position_brain()` ignores the `hemi` term for slice-based atlases**
  (subcortical, cerebellar, tract), with a warning. Those views are whole
  slices containing both hemispheres. Plots using `hemi ~ view` lay out
  differently.

- A `"wm"` atlas gets the same axis scales as a subcortical one, labelled by
  view rather than hemisphere.

## New features

- `geom_brain_text()` and `geom_brain_label()` write region names onto a
  brain, working out where each one goes. The anchor is the middle of the
  widest run of region a horizontal line crosses, not the centroid: a crescent
  region has its centroid outside itself, which would print the name on a
  neighbour, and that is 9% of `dk`'s shapes and 41% of `tracula`'s. Name the
  regions a figure is about by handing the layer `data` holding them, keyed on
  `label` or `region`, as any other ggplot2 layer takes a subset. Added after
  a `geom_brain()` layer it takes that layer's atlas, layout, hemisphere and
  view, so `ggplot() + geom_brain(atlas = dk()) + geom_brain_text()` names
  every region it drew.

- The label geoms gain `nudge_x`/`nudge_y`, in atlas units, for a region too
  small for its name. A nudged label keeps a leader line back to its region
  and turns to face away from it; a label left where it is draws no line. The
  line's gaps are `box.padding` and `point.padding`, and `min.segment.length`
  is the length below which it is not drawn.

- `geom_brain()` and `stat_brain()` gain `context_fill`, the colour of the
  context backdrop (default `"grey"`).

- New `brain_layer_data()` returns a brain plot's region data whatever the
  layer order, with `context = TRUE` for the backdrop.

- The read-only atlas accessors from `ggseg.formats` are re-exported, so
  `atlas_palette()`, `atlas_regions()` and their siblings work after
  `library(ggseg)` without attaching `ggseg.formats`. The atlas-editing verbs
  stay in `ggseg.extra`. Requires `ggseg.formats (>= 0.0.4.9015)` (#183).

- `stat_brain()` and `StatBrain`: the stat-first spelling of `geom_brain()`.

- `brain_test_plot()` builds a minimal, deterministic atlas plot -- the
  canonical construction for `vdiffr` snapshots across the ggsegverse.

- `GeomBrainSf` is exported.

## Bug fixes

- A `label` aesthetic no longer silently loses every value. `label` is both a
  ggplot2 aesthetic and the atlas join key; the keys are now resolved once and
  handed to the stat (#217).

- `facet_wrap(~hemi)` on a slice atlas (`aseg`, `suit`, `tracula`) keeps the
  brain outline behind every panel instead of filing it into an unlabelled
  `NA` panel (#217).

- The unmatched-data warning no longer fires on correct data: the context
  backdrop no longer inherits the plot's data (#217).

- A zero-row `data` draws the bare atlas instead of failing on the mapped
  column (#217).


- Filtering on `hemi` no longer deletes an atlas's backdrop. Context geometry
  belongs to no hemisphere, so `aseg` and `tracula` lost their whole-brain
  silhouette entirely, and a cortical atlas kept its medial wall only by the
  `lh_`/`rh_` naming convention.

- Requires R >= 4.2, which is the floor of `S7`, and so of `ggseg.formats`.
  The package advertised an older R than its own dependency could install on.

- `geom_brain(hemi = ...)` draws the medial wall again. The hemisphere was
  inferred from the `lh_`/`rh_` label prefix only after the filter had run, so
  contextual geometry -- which carries no `core` row and so no `hemi` -- was
  dropped before it could be assigned one (#210).

- A mapped `fill` no longer colours the context backdrop. `aes(fill = label)`
  used to paint the whole silhouette as one enormous parcel, because context
  rows carry a `label` but no `region` (#182).

- `geom_brain()` draws an atlas's context behind its structures, whatever
  order the atlas stores its geometry in. An atlas built with its context
  last hid every structure under a grey silhouette (#181).

- Colour is resolved when the atlas is drawn, not read from what it stores,
  via `ggseg.formats::atlas_plot_palette()`. An atlas shipping no palette
  drew every region in the same ink.

- A bare `geom_brain()` colours the atlas by its palette, keyed on `label`.
  The default is installed at build time, so a top-level `aes(fill = value)`
  wins instead of erroring.

- Faceting no longer needs `dplyr::group_by()`: the geometry is drawn by
  `StatBrain`, which ggplot2 recomputes per panel.

- `geom_brain()` respects `data` and aesthetics set in the top-level
  `ggplot()` call (#158), maps `aes(colour = )` and `aes(linewidth = )` to
  region outlines (#160), and warns when rows of your `data` match no region
  (#121).

- `scale_x_brain()`, `scale_y_brain()` and `scale_labs_brain()` no longer
  require the optional `sf`; they read coordinates from the polygon
  representation. Breaks and labels are unchanged.

- `geom_brain(position = )` applies a layout string or formula; previously
  only a `position_brain()` spec took effect and anything else was silently
  dropped.

- Axis scales work for cerebellar atlases such as `suit()`; unsupported types
  now error rather than producing empty scales.

- `scale_continous_brain()` returns a scale with breaks at its default
  `aesthetics`.

- `position_brain(views = )` and `reposition_brain(views = )` error with the
  atlas's available views when none of the requested views exist, and warn
  on individual views the atlas lacks. `position_brain(zoom = )` warns on
  regions the atlas lacks; `zoom = TRUE` resolves its focus from `label`
  before `region`.

- `position_brain(hemi ~ view, nrow = 2)` errors instead of silently
  discarding the formula, and `nrow`/`ncol` must be positive whole numbers. A
  `nrow`/`ncol` grid on a cortical atlas gives each hemisphere/view pair its
  own cell.

- A layout formula variable containing a dot (e.g. `my.col ~ view`) is no
  longer dropped.

- `annotate_brain()` accepts a layout string or formula without requiring
  `sf`.

- `scale_brain()` and friends error with the available atlas names when
  `name` is not an atlas.

- The deprecated `scale_*_brain()` scales warn at build time when no mapped
  value is a palette key.

- `brain_test_plot()` reports why an atlas it rejects is invalid.

- Laying out a data frame that mixes atlas types errors with an explanation.

## Documentation and internals

- Roxygen documentation uses markdown.

- Tests, examples and vignettes resolve region names through
  `ggseg.formats::atlas_regions()` and the schema-stable `label` rather than
  hard-coding them; `positioning-views.Rmd` no longer uses names no atlas
  has.

- `vdiffr` snapshots are keyed by atlas schema through testthat's `variant`
  mechanism.

- The test helpers no longer attach Suggests packages unconditionally, so the
  suite degrades to skips under `_R_CHECK_DEPENDS_ONLY_=true`.

# ggseg 2.2.1

- The test suite now builds its `sf` fixtures through the public atlas
  accessors instead of reaching into atlas internals, so tests no longer
  break when the internal atlas layout changes.

# ggseg 2.2.0

This release makes the **`sf` package optional**. ggseg now draws brains from a
lightweight polygon representation by default, so it installs and plots even on
systems where `sf` (and its GDAL / GEOS / PROJ system libraries) is unavailable
— including WebAssembly and air-gapped setups.

## sf is now optional

- **Your plotting code keeps working, without sf.** `geom_brain()`,
  `position_brain()`, and `annotate_brain()` produce the same figures as
  before, now drawn without `sf`. `sf` has moved from Imports to Suggests.
- **Need the full sf toolkit?** To add region labels with `geom_sf_label()`,
  layer other sf geoms, or wrangle the geometry directly, convert an atlas
  with `as_sf_atlas()` and use `ggplot2::geom_sf()`. See `vignette("geom-sf")`.
- The sf-backed `geom_brain_sf()` and `position_brain_sf()` remain for a
  transition period but are deprecated and will be removed in a future
  release.

## New plotting features

- **Zoom in on regions of interest.** `position_brain(zoom = ...)` crops each
  view onto the regions you're highlighting so they fill the panel, with the
  surrounding brain reduced to a tidy grey frame. Use `zoom = TRUE` to follow
  the regions in your data, or name them explicitly; `zoom_pad` sets the
  margin. Especially handy for focus atlases where only a few structures
  carry values.
- **Readable view labels.** `annotate_brain()` now places labels clear of the
  brain instead of on top of it. The new `padding` argument (5% of the plot
  height by default) controls the gap.
- **One annotation function.** `annotate_brain()` works with whichever
  `position` you gave the geom — there's no separate labelling function to
  remember.
- **Hide context regions.** `geom_brain(context = FALSE)` drops the grey,
  unlabelled regions and tightens the layout around the regions you're
  plotting.
- **Faceting.** Group your data with `dplyr::group_by()` and `facet_wrap()` /
  `facet_grid()` draw the full atlas in every panel.
- **FreeSurfer labels.** Data keyed by `label` (e.g. `"lh_bankssts"`) now joins
  to the atlas directly, in addition to `region`.

## Other changes

- When no `fill` is mapped, `geom_brain()` fills regions with the atlas's own
  colours, and the stray "No shared levels" warning that appeared when
  filtering by hemisphere or view is gone.
- New `coord_brain()` keeps brain proportions undistorted; `geom_brain()`
  applies it automatically, so you rarely need to add it yourself.
- The deprecated `scale_brain()` family keeps working with the current
  `ggseg.formats`.
- The `suit` cerebellar atlas is re-exported alongside `dk()`, `aseg()`, and
  `tracula()`.

# ggseg 2.1.1

- Fix minor bug with ggproto

# ggseg 2.1.0

- Support cerebellar atlas type in 2D view stacking. Cerebellar atlases
  now use the same stacking layout as subcortical atlases in
  `position_brain()`.

# ggseg 2.0.0

This is a major release that simplifies the package architecture by moving
atlas data structures and utilities to the
[ggseg.formats](https://github.com/ggsegverse/ggseg.formats) package.

## Breaking changes

- `ggseg()` is now defunct and errors immediately. Use
  `ggplot() + geom_brain()` instead.

- Atlas data (`dk`, `aseg`) is no longer bundled in ggseg. Atlases are now
  provided by ggseg.formats and re-exported as functions: `dk()`, `aseg()`,
  `tracula()`. Code using the bare objects (e.g., `atlas = dk`) must be
  updated to `atlas = dk()`.

- The following functions have been removed and are now in ggseg.formats:
  `as_brain_atlas()`, `is_brain_atlas()`, `brain_atlas()`, `brain_regions()`,
  `brain_labels()`, `brain_pal()`, `brain_pals_info()`, `ggseg_atlas()`,
  `as_ggseg_atlas()`, `is_ggseg_atlas()`, `read_freesurfer_stats()`,
  `read_freesurfer_table()`, `read_atlas_files()`.

- `scale_brain2()`, `scale_fill_brain2()`, `scale_colour_brain2()`, and
  `scale_color_brain2()` are deprecated in favour of `scale_brain_manual()`,
  `scale_fill_brain_manual()`, `scale_colour_brain_manual()`, and
  `scale_color_brain_manual()`.

- `scale_brain()`, `scale_fill_brain()`, `scale_colour_brain()`, and
  `scale_color_brain()` are deprecated. Atlas palettes are now applied
  automatically by `geom_brain()`.

- The `side` argument in `geom_brain()` and `position_brain()` has been
  renamed to `view`.

## New features

- New `annotate_brain()` function adds view labels (e.g., "left lateral") to
  brain plots, respecting the layout from `position_brain()`.

- New `scale_brain_manual()` family for applying custom named colour palettes
  to brain plots.

- `position_brain()` gains `nrow`, `ncol`, and `views` arguments for
  grid-based layout control of subcortical and tract atlases.

- `adapt_scales()` now accepts atlas objects directly (not just pre-converted
  coordinate data frames), and handles `"tract"` atlas types alongside
  subcortical.

- `geom_brain()` now automatically applies the atlas colour palette when no
  `fill` aesthetic is mapped.

## Improvements

- Messaging uses cli for all user-facing output (`brain_join()` warnings and
  info messages).

- Rewrote and reorganised all vignettes with updated examples and renamed
  files for cleaner URLs.

- Added tracula (white matter tract) atlas as a re-export from ggseg.formats.

- Improved documentation throughout with updated roxygen2 docs.

# ggseg 1.6

### ggseg 1.6.8

- Increased C++ standard to C++17 to comply with CRAN policies

## ggseg 1.6.7

- Fixed testthat issues with latest version of testthat
- Fixed vignette build issues on CRAN
- removed sf minimum version requirement

## ggseg 1.6.5

- Bump version to 1.6.5
- rm freesurfer dep
- rm old remnants
- update readme img
- switch cerebellum labels for wm, gm, fix #80
- fix aseg labels to original, fix #78
- add vis as categorical. fix #76
- change aseg data class , fix #56
- bump version, small CRAN fixes
- add sysreq
- fix axial to coronal in vignette
- change axial to coronal in aseg data
- re-add ggplot2 depends\n\n

## 1.6.4

- Added options `hemi` and `side` to geom
- improved `position_brain()` to accept character vector, and also support subcortical atlases
- Altered axial to coronal in aseg atlas

## 1.6.3.01

- fixed broken geom after changes to ggplot2 internals
- fixed spelling mistakes in docs

## ggseg 1.6.3

- removed function to display ggseg palettes
- preparations for CRAN submission
  - added examples to more functions
  - updated links

## ggseg 1.6.02

- bug fixes in atlas objects and method internals
- tests in vdiffr
- vctrs class for polygon ggseg data

## ggseg 1.6.02

- No longer depends on ggplot2, but imports it.
  - as is advised practice
  - users must explicitly load ggplot2 to access further ggplot2 functions

## ggseg 1.6.01

- fixed installation issues by making sure package depends on R>3.3 for polygon holes.

## ggseg 1.6.00

New large update, many new features.
Of particular note is the introduction of the brain sf geom, which improved speed,
and adaptability of the plots.

- `ggseg()` will stay for a while, but is superseded by a simple features geom
- `geom_brain` introduced as a new function to plot the atlas data
  - an sf geom provides a lot of new features to the package
  - more control over display of the slices through `position_brain()`
  - improved capabilities for atlases with regions that have holes
- new atlas class `brain_atlas` which contains simple features data
- new functions to allow compatibility between sf and polygon data
- utility functions to use on the atlas data for easy access to information
  - `plot()` functions for ggseg_atlas and brain_atlas classes for a quick look at atlases
  - `brain_regions` functions to easily extract the unique names of regions for an atlas
  - improved `print` method for atlases classes ggseg_atlas and brain_atlas

# ggseg 1.5

## ggseg 1.5.5

- dk atlas regions renamed to better reflect correct naming
  - pre central and post central are precentral and postcentral
- dk atlas now also includes the corpus callosum, as the original atlas contains

# ggseg 1.5

# ggseg 1.5.4

- dkt renamed to dk
  - the dkt (Desikan-Killiany-Tourville) atlas is not yet available
- atlas columns `area` renamed to `region`
  - to avoid confusion with the calculation of cortical/surface area
- dk atlas region name "medial orbito frontal" changed to "medial orbitofrontal"

## ggseg 1.5.3

- Split ggseg, and ggseg3d into two different packages

## ggseg 1.5.2

- Adapted to work with dplyr 0.8.1

## ggseg 1.5.1

- Changed ggseg_atlas-class to have nested columns for easier viewing and wrangling

## ggseg 1.5

- Changed atlas.info to function `atlas_info()`
- Changed brain.pal to function `brain_pal()`
- Changed atlas.info to function `atlas_info()`
- Reduced code necessary for `brain_pals_info`
- Simplified `display_brain_pal()`
- Moved palettes of ggsegExtra atlases to ggsegExtra package

- Added a `NEWS.md` file to track changes to the package.

<!-- # * Changes all `data` options to `.data` to decrease possibility of column naming overlap -->

- Added compatibility with `grouped` data.frames
- Reduced internal atlases, to improve CRAN compatibility
- Added function to install extra atlases from github easily
- Changes vignettes to comply with new functionality
