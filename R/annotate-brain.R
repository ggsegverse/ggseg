#' Add view labels to brain atlas plots
#'
#' Annotates each brain view with a text label positioned above the
#' view's bounding box. For cortical atlases, labels show hemisphere
#' and view (e.g., "left lateral"). For subcortical and tract atlases,
#' labels show the view name directly (e.g., "axial_2", "sagittal_left").
#'
#' Pass the same `position` you gave [geom_brain()] and the labels line up with
#' the views automatically.
#'
#' @param atlas A `brain_atlas` object (e.g. `dk()`, `aseg()`).
#' @param position The same layout you passed to [geom_brain()], from
#'   [position_brain()]. A layout formula or one of `"horizontal"`,
#'   `"vertical"`, `"identity"` is accepted too, and coerced exactly as
#'   [geom_brain()] coerces it.
#' @param hemi Character vector of hemispheres to include. If `NULL`
#'   (default), all hemispheres are included.
#' @param view Character vector of views to include. If `NULL`
#'   (default), all views are included.
#' @param size Text size in mm (default: `3`).
#' @param colour Text colour (default: `"grey30"`).
#' @param family Font family (default: `"mono"`).
#' @param padding Vertical gap between each label and its view, as a
#'   fraction of the plot's total height (default: `0.05`). Labels are also
#'   bottom-anchored (`vjust = 0`) so they sit clear of the geometry.
#' @param nudge_y Additional absolute vertical offset for labels
#'   (default: `0`).
#' @param ... Additional arguments passed to [ggplot2::annotate()].
#'
#' @return A ggplot2 annotation layer.
#' @export
#'
#' @examples
#' library(ggplot2)
#'
#' pos <- position_brain(hemi ~ view)
#' ggplot() +
#'   geom_brain(atlas = dk(), position = pos, show.legend = FALSE) +
#'   annotate_brain(atlas = dk(), position = pos)
#'
#' ggplot() +
#'   geom_brain(atlas = dk(), show.legend = FALSE) +
#'   annotate_brain(atlas = dk())
annotate_brain <- function(
  atlas,
  position = position_brain(),
  hemi = NULL,
  view = NULL,
  size = 3,
  colour = "grey30",
  family = "mono",
  padding = 0.05,
  nudge_y = 0,
  ...
) {
  atlas <- ggseg.formats::as_ggseg_atlas(atlas)

  # Only an explicit `PositionBrain` ggproto selects the deprecated sf
  # renderer. Everything else -- a spec, a formula, "horizontal"/"vertical",
  # "identity", NULL -- is coerced the same way `geom_brain()` coerces it, so
  # the two exports cannot disagree about one `position` value (and a string
  # no longer drags an sf-free install into `require_sf()`).
  annotate_fn <- if (inherits(position, "PositionBrain")) {
    annotate_brain_sf
  } else {
    position <- as_polygon_position(position)
    annotate_brain_polygon
  }
  annotate_fn(
    atlas,
    position = position,
    hemi = hemi,
    view = view,
    size = size,
    colour = colour,
    family = family,
    padding = padding,
    nudge_y = nudge_y,
    ...
  )
}


#' sf implementation behind [annotate_brain()]
#'
#' @inheritParams annotate_brain
#' @return A ggplot2 annotation layer.
#' @keywords internal
#' @noRd
annotate_brain_sf <- function(
  atlas,
  position = position_brain(),
  hemi = NULL,
  view = NULL,
  size = 3,
  colour = "grey30",
  family = "mono",
  padding = 0.05,
  nudge_y = 0,
  ...
) {
  ggseg.formats::require_sf(
    "annotate_brain()",
    "Or use {.fn geom_brain} with {.fn position_brain}."
  )
  data <- as.data.frame(atlas)

  if (!is.null(hemi)) {
    data <- data[data$hemi %in% hemi, ]
  }
  if (!is.null(view)) {
    data <- data[data$view %in% view, ]
  }

  params <- extract_position_params(position)
  repositioned <- reposition_brain(
    data,
    params$position,
    nrow = params$nrow,
    ncol = params$ncol,
    views = params$views
  )

  label_df <- compute_label_positions(repositioned)

  overall_bbox <- sf::st_bbox(repositioned$geometry)
  y_range <- unname(overall_bbox["ymax"] - overall_bbox["ymin"])
  label_df$y <- label_df$y + y_range * padding + nudge_y

  annotate_brain_labels(label_df, size, colour, family, ...)
}


#' Build the text-annotation layer shared by the annotate helpers
#'
#' @param label_df A data.frame with `x`, `y`, `label` columns.
#' @param size,colour,family Text styling passed to [ggplot2::annotate()].
#' @param ... Extra arguments for [ggplot2::annotate()]; `vjust = 0` is the
#'   default so labels are anchored above their point.
#' @return A ggplot2 annotation layer.
#' @keywords internal
#' @noRd
annotate_brain_labels <- function(label_df, size, colour, family, ...) {
  dots <- list(...)
  if (!"vjust" %in% names(dots)) {
    dots$vjust <- 0
  }
  do.call(
    ggplot2::annotate,
    c(
      list(
        "text",
        x = label_df$x,
        y = label_df$y,
        label = label_df$label,
        size = size,
        colour = colour,
        family = family
      ),
      dots
    )
  )
}


#' Extract position parameters from a PositionBrain object
#'
#' @param pos A PositionBrain ggproto object or raw position value.
#' @return A list with position, nrow, ncol, views.
#' @keywords internal
#' @noRd
extract_position_params <- function(pos) {
  if (inherits(pos, "PositionBrain")) {
    list(
      position = pos$position,
      nrow = pos$nrow,
      ncol = pos$ncol,
      views = pos$views
    )
  } else {
    list(position = pos, nrow = NULL, ncol = NULL, views = NULL)
  }
}


#' Compute label text and positions from repositioned brain data
#'
#' @param repositioned An sf data.frame returned by [reposition_brain()].
#' @return A data.frame with columns x, y, label.
#' @keywords internal
#' @noRd
compute_label_positions <- function(repositioned) {
  if (identical(atlas_type_of(repositioned), "cortical")) {
    groups <- split(
      repositioned,
      list(repositioned$hemi, repositioned$view),
      drop = TRUE
    )
    label_fn <- function(df) paste(unique(df$hemi), unique(df$view))
  } else {
    groups <- split(repositioned, repositioned$view, drop = TRUE)
    label_fn <- function(df) unique(df$view)
  }

  do.call(
    rbind,
    lapply(groups, function(df) {
      bbox <- sf::st_bbox(df$geometry)
      data.frame(
        x = unname((bbox["xmin"] + bbox["xmax"]) / 2),
        y = unname(bbox["ymax"]),
        label = label_fn(df),
        stringsAsFactors = FALSE,
        row.names = NULL
      )
    })
  )
}
