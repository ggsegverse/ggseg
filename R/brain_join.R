#' Join user data with a brain atlas
#'
#' Matches your data to a brain atlas by a shared column (usually `region`),
#' keeping every atlas region whether or not you have a value for it. Grouped
#' data (via [dplyr::group_by()]) gives one complete atlas per group. You
#' rarely need this directly -- [geom_brain()] joins your data for you; reach
#' for `brain_join()` when you want the joined sf object yourself.
#'
#' @param data A data.frame with a column matching an atlas column
#'   (typically `"region"`). Can be grouped with [dplyr::group_by()].
#' @param atlas A `ggseg_atlas` object or data.frame containing atlas data.
#' @param by Character vector of column names to join by. If `NULL` (default),
#'   the join keys `label`, `region` and `hemi` are detected automatically --
#'   and only those, so an incidental shared column cannot narrow the join.
#'   Pass `by` explicitly to join on any other shared column.
#'
#' @return An `sf` object if the atlas contains geometry, otherwise a tibble.
#' @export
#' @importFrom dplyr is.grouped_df full_join as_tibble
#' @importFrom tidyr nest unnest
#' @examplesIf requireNamespace("sf", quietly = TRUE)
#' someData <- data.frame(
#'   region = sort(unique(ggseg.formats::atlas_regions(dk())))[1:4],
#'   p = sample(seq(0, .5, .001), 4),
#'   stringsAsFactors = FALSE
#' )
#'
#' brain_join(someData, dk())
#' brain_join(someData, dk(), "region")
#'
brain_join <- function(data, atlas, by = NULL) {
  atlas <- atlas_or_frame_input(atlas)
  atlas <- as.data.frame(atlas)

  # Guard before the join: the result is sf whenever the atlas has
  # geometry, so the work would be thrown away.
  if ("geometry" %in% names(atlas)) {
    ggseg.formats::require_sf(
      "brain_join()",
      "Or drop the atlas geometry first; {.fn brain_join} needs it only to
       return an {.cls sf} object."
    )
  }

  if (is.null(by)) {
    by <- ggseg.formats::resolve_join_keys(data, atlas, arg = "data")
    cli::cli_inform("Merging atlas and data by {.field {by}}.")
  }

  # `by = c(atlas_col = data_col)` is dplyr's spelling, which the shared
  # check cannot read: it takes one set of names for both frames.
  atlas_keys <- if (is.null(names(by))) {
    by
  } else {
    ifelse(names(by) == "", by, names(by))
  }
  ggseg.formats::warn_unmatched_atlas_data(
    stats::setNames(as.data.frame(data)[unname(by)], atlas_keys),
    atlas,
    atlas_keys,
    arg = "data"
  )

  if (is.grouped_df(data)) {
    data2 <- nest(data)
    data2$data <- lapply(seq_len(nrow(data2)), function(x) {
      full_join(atlas, data2$data[[x]], by = by)
    })

    dt <- unnest(data2, data)
  } else {
    dt <- full_join(atlas, data, by = by)
  }

  if ("geometry" %in% names(dt)) {
    sf::st_as_sf(dt)
  } else {
    as_tibble(dt)
  }
}
