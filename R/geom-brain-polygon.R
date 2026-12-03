# sf-optional brain renderer over flat polygon data ----

#' Plot brain atlas regions from the polygon representation (sf-optional)
#'
#' Renders a `ggseg_atlas` via `ggplot2::geom_polygon` using the polygon
#' representation from `ggseg.formats::atlas_polygons()`. Works on any atlas;
#' a polygon-backed atlas (e.g. from `ggseg.formats::as_polygon_atlas()`)
#' renders without requiring the `sf` package or its GDAL/GEOS/PROJ system
#' libraries.
#'
#' Hole geometry round-trips correctly via the `subgroup` aesthetic
#' (`grid::pathGrob` even-odd fill).
#'
#' @param mapping Set of aesthetic mappings created by `ggplot2::aes()`.
#' @param data A data.frame containing variables to map. If `NULL`, the
#'   atlas is plotted without user data.
#' @param atlas A `ggseg_atlas` object with 2D geometry (sf or polygons).
#' @param hemi Character vector of hemispheres to include.
#' @param view Character vector of views to include.
#' @param position Brain-view layout: a `position_brain_polygon()` spec
#'   (the default, laying views out horizontally without sf), a layout string,
#'   or a layout formula -- the latter two are coerced with
#'   `position_brain_polygon()`. Pass `"identity"` to use the polygons' raw
#'   coordinates. Per-view zoom is controlled here via
#'   [position_brain_polygon()]'s `zoom` argument.
#' @param context Logical. When `TRUE` (default), context regions (atlas rows
#'   with no `region` label, drawn grey) are kept. When `FALSE`, they are
#'   dropped so only true atlas regions are plotted.
#' @param show.legend Logical. Should this layer be included in legends?
#' @param inherit.aes Logical. If `FALSE`, overrides the default aesthetics.
#' @param ... Additional arguments passed to `ggplot2::geom_polygon()`.
#'
#' @return A list of ggplot2 layer and coord objects.
#' @keywords internal
#' @noRd
#' @importFrom ggplot2 aes layer scale_fill_manual
#' @importFrom rlang .data
#'
#' @examples
#' \dontrun{
#' library(ggplot2)
#' poly <- ggseg.formats::as_polygon_atlas(dk())
#' ggplot() + geom_brain_polygon(atlas = poly)
#' }
geom_brain_polygon <- function(
  mapping = aes(),
  data = NULL,
  atlas,
  hemi = NULL,
  view = NULL,
  position = position_brain_polygon(),
  context = TRUE,
  context_fill = "grey",
  fun = mean,
  geom = GeomBrain,
  show.legend = NA,
  inherit.aes = TRUE,
  ...
) {
  reserved <- intersect(names(mapping), c("x", "y", "group", "subgroup"))
  if (length(reserved)) {
    cli::cli_warn(c(
      "Ignoring the {.field {reserved}} aesthetic{?s} in {.arg mapping}.",
      "i" = paste(
        "{.fn geom_brain} sets {.field x}, {.field y}, {.field group}, and",
        "{.field subgroup} from the atlas geometry."
      )
    ))
    # Subset, not rebuild: a mapping is an S7 object from ggplot2 4.0.
    mapping <- mapping[setdiff(names(mapping), reserved)]
  }

  dots <- list(...)

  # check.aes = FALSE: LayerBrain injects non-standard aesthetics.
  brain_layer <- layer(
    geom = geom,
    # lintr cannot resolve a cross-file ggproto object statically.
    stat = StatBrain, # nolint: object_usage_linter.
    data = data,
    mapping = mapping,
    position = "identity",
    show.legend = show.legend,
    inherit.aes = inherit.aes,
    params = c(list(fun = fun, na.rm = FALSE), dots),
    layer_class = LayerBrain,
    check.aes = FALSE,
    check.param = FALSE
  )
  brain_layer$brain_atlas <- atlas
  brain_layer$brain_hemi <- hemi
  brain_layer$brain_view <- view
  brain_layer$brain_position <- position
  brain_layer$brain_context <- context
  brain_layer$brain_rows <- if (context) "regions" else "all"

  if (!context) {
    return(list(brain_layer, coord_brain()))
  }

  context_layer <- layer(
    geom = geom,
    stat = StatBrain, # nolint: object_usage_linter.
    data = NULL,
    mapping = aes(),
    position = "identity",
    show.legend = FALSE,
    inherit.aes = FALSE,
    params = c(list(fun = fun, na.rm = FALSE, fill = context_fill), dots),
    layer_class = LayerBrain,
    check.aes = FALSE,
    check.param = FALSE
  )
  context_layer$brain_atlas <- atlas
  context_layer$brain_hemi <- hemi
  context_layer$brain_view <- view
  context_layer$brain_position <- position
  context_layer$brain_context <- TRUE
  context_layer$brain_rows <- "context"

  list(context_layer, brain_layer, coord_brain())
}


# ggplot2 does not export `Layer`, so reach into its namespace once.
ggplot2_Layer <- function() {
  utils::getFromNamespace("Layer", "ggplot2")
}

#' @section GeomBrain ggproto:
#' `GeomBrain` is the [ggplot2::Geom] ggproto that renders brain atlas polygons.
#' It subclasses [ggplot2::GeomPolygon] and supplies the brain defaults through
#' `default_aes` -- outline `colour` (grey35), `linewidth` (0.2), and `fill`
#' (grey) -- which apply when the user has not mapped those aesthetics but yield
#' to a mapping when present (ggsegverse/ggseg#160). The grey default fill is
#' what an atlas with no palette of its own falls back to; otherwise
#' [geom_brain()] maps `fill` to `label` and applies the palette. Used
#' internally by [geom_brain()]; not typically called directly.
#'
#' @export
#' @rdname ggbrain
#' @order 2
#' @usage NULL
#' @format NULL
#' @importFrom ggplot2 ggproto GeomPolygon aes
GeomBrain <- ggproto(
  "GeomBrain",
  GeomPolygon,
  default_aes = utils::modifyList(
    GeomPolygon$default_aes,
    aes(colour = "grey35", linewidth = 0.2, fill = "grey")
  )
)

#' Custom ggplot2 Layer for the (default) sf-optional polygon path
#'
#' The canonical brain layer. Its `setup_layer()` runs at plot-build time, so it
#' inherits the top-level `data` and aesthetic mapping. It flattens the atlas
#' into the `flat` geometry and hands it to [StatBrain] (via `stat_params`),
#' which joins and aggregates the user data per facet panel -- so faceting
#' replicates the whole atlas natively, with no grouped-data-frame replication.
#' The user data itself is passed through untouched (join keys are injected as
#' aesthetics so they survive into the stat); when no data is supplied the
#' atlas's own identity rows drive the stat so the bare atlas still renders (and
#' `aes(fill = label)` / faceting on an atlas column keep working). Fixes
#' ggsegverse/ggseg#158 (top-level `aes()`/`data` were dropped by the eager
#' build). The deprecated sf renderer has a parallel [LayerBrainSf].
#'
#' @keywords internal
#' @noRd
#' @importFrom ggplot2 ggproto ggproto_parent
LayerBrain <- ggproto(
  "LayerBrain",
  ggplot2_Layer(),
  setup_layer = function(self, data, plot) {
    dt <- ggproto_parent(ggplot2_Layer(), self)$setup_layer(data, plot)

    atlas <- self$brain_atlas
    if (is.null(atlas)) {
      cli::cli_abort(
        "No atlas supplied, please provide a brain atlas to the geom."
      )
    }

    if (
      !identical(self$brain_rows, "context") &&
        needs_default_atlas_fill(self$computed_mapping, self$aes_params)
    ) {
      if (add_atlas_fill_scale(plot, atlas)) {
        # after_stat(): `label` is a StatBrain column, not the user's data.
        self$computed_mapping$fill <- quote(ggplot2::after_stat(label))
      }
    }

    # `data = NULL` is read by ggplot2 as inherit the plot's data.
    is_context <- identical(self$brain_rows, "context")
    user_rows <- !inherits(dt, "waiver") &&
      is.data.frame(dt) &&
      nrow(dt) > 0
    has_data <- !is_context && user_rows

    zoom_spec <- if (is_polygon_position(self$brain_position)) {
      self$brain_position$zoom
    } else {
      NULL
    }
    # Not `has_data`: both halves of a pair must crop to the same layout.
    focus <- resolve_zoom_focus(zoom_spec, if (user_rows) dt else NULL, atlas)

    flat <- prepare_polygon_atlas(
      atlas,
      hemi = self$brain_hemi,
      view = self$brain_view,
      position = self$brain_position,
      context = self$brain_context || !identical(self$brain_rows, "all"),
      focus = focus
    )
    flat <- select_brain_rows(flat, self$brain_rows)

    atlas_cols <- atlas_metadata_cols(flat)

    if (!has_data) {
      identity_rows <- unique(flat[, atlas_cols, drop = FALSE])
      dt <- if (!is_context && is.data.frame(dt)) {
        dplyr::bind_rows(dt[0, , drop = FALSE], identity_rows)
      } else {
        identity_rows
      }
    }

    # The backdrop belongs to no hemisphere, so faceting would file it.
    if (is_context) {
      facet_vars <- intersect(plot$facet$vars(), names(dt))
      empty <- vapply(facet_vars, function(v) all(is.na(dt[[v]])), logical(1))
      dt[facet_vars[empty]] <- NULL
    }

    keys <- ggseg.formats::resolve_join_keys(dt, flat, arg = "data")
    if (has_data) {
      warn_unmatched_polygon_data(dt, flat, keys)
    }

    facet_atlas_cols <- intersect(
      plot$facet$vars(),
      intersect(atlas_cols, names(dt))
    )

    # A key column reaches StatBrain only if it is an aesthetic.
    self$computed_mapping[key_aes(keys)] <- lapply(keys, as.name)

    # Facet columns keep their own names: ggplot2 resolves them on data.
    unmapped <- setdiff(facet_atlas_cols, names(self$computed_mapping))
    self$computed_mapping[unmapped] <- lapply(unmapped, as.name)

    named <- setdiff(facet_atlas_cols, unmapped)
    shadowed <- named[
      !vapply(
        named,
        function(k) identical(self$computed_mapping[[k]], as.name(k)),
        logical(1)
      )
    ]
    if (length(shadowed) > 0) {
      cli::cli_warn(
        c(
          "{.field {shadowed}} {?is/are} an atlas column this plot facets on,
          and {.arg mapping} points {?it/them} elsewhere.",
          "x" = "The panels will be built from the mapped values instead.",
          "i" = "Map {.field {shadowed}} on a text layer instead, e.g.
          {.code geom_brain_text()}."
        ),
        class = "ggseg_shadowed_facet_column"
      )
    }

    self$stat_params$flat <- flat
    # Draw-order-follows-data (#162) applies only to real user data.
    self$stat_params$reorder <- has_data
    self$stat_params$has_data <- has_data
    self$stat_params$facet_atlas_cols <- facet_atlas_cols
    self$stat_params$keys <- keys

    dt
  }
)


#' Keep one half of a flattened atlas
#'
#' `geom_brain()` draws the backdrop and the parcellation as two layers so a
#' mapped `fill` can reach the parcels without touching the backdrop
#' (ggsegverse/ggseg#182). Both layers flatten the whole atlas, so the view
#' layout is computed over identical rows, and each then keeps its half: the
#' context rows are the ones with no `region`.
#'
#' @param flat A flattened atlas from [prepare_polygon_atlas()].
#' @param rows `"all"`, `"context"`, or `"regions"`.
#' @return `flat`, subset to the requested rows.
#' @keywords internal
#' @noRd
select_brain_rows <- function(flat, rows) {
  if (is.null(rows) || identical(rows, "all") || !"region" %in% names(flat)) {
    return(flat)
  }
  is_context <- is.na(flat$region)
  keep <- if (identical(rows, "context")) is_context else !is_context
  flat[keep, , drop = FALSE]
}


#' Auto-group user data by facet variables for atlas replication (sf path)
#'
#' Used only by the deprecated sf [LayerBrainSf]: when data is faceted but not
#' explicitly grouped, group it by the facet variables so [brain_join()]
#' replicates the full atlas once per panel. The default polygon path no longer
#' needs this -- [StatBrain] regenerates the atlas per panel natively. Facet
#' variables that are atlas identity columns (e.g. `hemi`, `view`) are excluded:
#' faceting on those subsets the atlas rather than replicating it.
#'
#' @keywords internal
#' @noRd
group_by_facet_vars <- function(data, plot, atlas) {
  facet_vars <- plot$facet$vars()
  group_vars <- intersect(facet_vars, names(data))
  # No accessor for core column names: the schema allows user-defined.
  atlas_cols <- unique(c(
    names(ggseg.formats::atlas_core(atlas)),
    "view",
    "type",
    "atlas",
    "hemi"
  ))
  group_vars <- setdiff(group_vars, atlas_cols)
  if (length(group_vars) > 0) {
    data <- dplyr::group_by(data, dplyr::across(dplyr::all_of(group_vars)))
  }
  data
}


#' Should `geom_brain()` colour the atlas by its own palette?
#'
#' A bare `geom_brain()` -- one where the user maps (or fixes) neither `fill`
#' nor `colour` -- is a request for an atlas overview, so the layer colours it
#' by the atlas palette. Any explicit `fill`/`colour` from the user wins. The
#' check runs from `setup_layer()`, after the top-level `ggplot()` mapping has
#' been inherited, so an aesthetic set there counts.
#'
#' @param mapping The layer's computed aesthetic mapping.
#' @param aes_params The layer's fixed aesthetic parameters.
#' @return `TRUE` when the atlas palette should be applied.
#' @keywords internal
#' @noRd
needs_default_atlas_fill <- function(mapping, aes_params) {
  supplied <- c(names(mapping), names(aes_params))
  !any(supplied %in% c("fill", "colour", "color"))
}


#' Install the atlas palette as the plot's fill scale
#'
#' Atlas palettes are keyed by `label`, so this pairs with
#' `aes(fill = label)`. The scale is added to the plot's scale list rather than
#' returned from `geom_brain()` because whether the user mapped `fill` is only
#' known once the top-level mapping has been inherited, i.e. inside
#' `setup_layer()`. `ScalesList$add()` replaces any scale already registered
#' for the aesthetic, so it is only reached when the user supplied no `fill` at
#' all. An atlas carrying no palette is left alone.
#'
#' @param plot The ggplot object being built.
#' @param atlas The `ggseg_atlas` being rendered.
#' @return `TRUE` when a palette scale was installed, `FALSE` otherwise.
#' @keywords internal
#' @noRd
add_atlas_fill_scale <- function(plot, atlas) {
  palette <- ggseg.formats::atlas_plot_palette(atlas)
  if (is.null(palette) || length(palette) == 0) {
    return(FALSE)
  }
  plot$scales$add(scale_fill_manual(values = palette, na.value = "grey"))
  TRUE
}


#' Flatten a polygon atlas into a row-per-point data.frame for geom_polygon
#'
#' Unnests `ggseg.formats::atlas_polygons(atlas)`, joins with the atlas core,
#' applies optional
#' hemi/view filters, and adds the `.feature_id` helper column that the
#' polygon renderer maps to `group` so each (label, view, group) polygon
#' piece renders as one ring set.
#'
#' @keywords internal
#' @noRd
prepare_polygon_atlas <- function(
  atlas,
  hemi = NULL,
  view = NULL,
  position = NULL,
  context = TRUE,
  focus = NULL
) {
  position <- as_polygon_position(position)

  if (is.null(ggseg.formats::atlas_geom(atlas))) {
    cli::cli_abort(c(
      "{.arg atlas} has no 2D geometry.",
      "i" = "Provide an atlas with {.field geom} (sf or polygons) in its data."
    ))
  }

  flat <- tidyr::unnest(
    ggseg.formats::draw_context_first(
      ggseg.formats::atlas_polygons(atlas),
      ggseg.formats::atlas_core(atlas)
    ),
    cols = "geometry"
  )
  # Namespace the ring grouping as `.group`: tracula's core has `group`.
  names(flat)[names(flat) == "group"] <- ".group"
  # The whole core is joined so user-defined columns survive.
  core <- ggseg.formats::atlas_core(atlas)
  shadowed <- setdiff(intersect(names(flat), names(core)), "label")
  flat[shadowed] <- NULL
  flat <- dplyr::left_join(
    flat,
    core,
    by = "label",
    relationship = "many-to-many"
  )

  # Before filtering: contextual geometry holds no `core` row.
  atlas_type <- ggseg.formats::atlas_type(atlas)
  flat$atlas <- ggseg.formats::atlas_name(atlas)
  flat$type <- atlas_type

  if (atlas_type == "cortical") {
    if (!"hemi" %in% names(flat)) {
      flat$hemi <- NA_character_
    }
    missing_hemi <- is.na(flat$hemi)
    flat$hemi[missing_hemi] <- dplyr::case_when(
      grepl("^lh[_.]", flat$label[missing_hemi]) ~ "left",
      grepl("^rh[_.]", flat$label[missing_hemi]) ~ "right",
      .default = NA_character_
    )
  }

  if (!is.null(view)) {
    avail <- unique(flat$view)
    invalid <- setdiff(view, avail)
    if (length(invalid)) {
      cli::cli_abort(
        "Invalid view(s): {.val {invalid}}. Available: {.val {avail}}"
      )
    }
    flat <- flat[flat$view %in% view, , drop = FALSE]
  }

  if (!is.null(hemi)) {
    # The atlas decides which hemispheres exist, not a label prefix.
    avail <- unique(stats::na.omit(ggseg.formats::atlas_core(atlas)$hemi))
    invalid <- setdiff(hemi, avail)
    if (length(invalid)) {
      cli::cli_abort(
        "Invalid hemisphere(s): {.val {invalid}}. Available: {.val {avail}}"
      )
    }
    # Context belongs to no hemisphere: the silhouette spans both.
    is_context <- is.na(flat$hemi) &
      (!"region" %in% names(flat) | is.na(flat$region))
    flat <- flat[flat$hemi %in% hemi | is_context, , drop = FALSE]
  }

  if (!context && "region" %in% names(flat)) {
    flat <- flat[!is.na(flat$region), , drop = FALSE]
  }

  # Draw order follows row order: ids increase as features first appear.
  feature_key <- paste(flat$label, flat$view, flat$.group, sep = "@@")
  flat$.feature_id <- as.integer(factor(
    feature_key,
    levels = unique(feature_key)
  ))

  if (!is.null(position)) {
    flat <- frame_2_position_flat(
      flat,
      position$position,
      nrow = position$nrow,
      ncol = position$ncol,
      views = position$views,
      focus = focus,
      zoom_pad = if (is.null(position$zoom_pad)) 0.05 else position$zoom_pad
    )
  }

  flat
}


#' Warn about user data rows that match no atlas region
#'
#' The polygon join keeps every atlas polygon and drops unmatched user rows
#' (e.g. a mistyped or renamed region), so a mismatch would otherwise vanish
#' silently. This mirrors the sf-path [brain_join()] warning so the dropped rows
#' are surfaced (ggsegverse/ggseg#121). Grouping columns are ignored when
#' detecting matches -- only the `by` keys (region/label/hemi) decide a match --
#' so the unmatched rows are reported once across all groups.
#'
#' @param data The user data.frame (possibly grouped) being joined.
#' @param flat The flattened atlas rows joined against.
#' @param by Character vector of join columns.
#' @return `invisible(NULL)`, called for its warning side effect.
#' @keywords internal
#' @noRd
warn_unmatched_polygon_data <- function(data, flat, by) {
  unmatched <- dplyr::anti_join(dplyr::ungroup(data), flat, by = by)
  if (nrow(unmatched) == 0) {
    return(invisible(NULL))
  }
  cli::cli_warn(
    c(
      "Some data not merged properly.",
      "i" = "Check for naming errors in {.arg data}:",
      " " = paste(
        utils::capture.output(print(dplyr::as_tibble(unmatched))),
        collapse = "\n"
      )
    ),
    class = "ggseg_unmatched_data"
  )
  invisible(NULL)
}
