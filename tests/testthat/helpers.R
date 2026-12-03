library(testthat)

attach_if_installed <- function(pkgs) {
  for (pkg in pkgs) {
    if (requireNamespace(pkg, quietly = TRUE)) {
      suppressPackageStartupMessages(
        library(pkg, character.only = TRUE, warn.conflicts = FALSE)
      )
    }
  }
}

# _R_CHECK_DEPENDS_ONLY_ makes Suggests unavailable.
attach_if_installed(c("dplyr", "tidyr", "ggplot2", "vdiffr", "ggseg.formats"))
set.seed(1234)

# Released and development atlas schemas differ in `region`.
atlas_schema_variant <- function(x = ggseg.formats::dk()) {
  if (length(ggseg.formats::atlas_display(x))) {
    "schema-display"
  } else {
    "schema-legacy"
  }
}

# The collapsed-rows warning fires once per session.
muffle_breaking_warnings <- function(expr) {
  withCallingHandlers(
    expr,
    ggseg_collapsed_rows = function(w) rlang::cnd_muffle(w)
  )
}

# vdiffr writes a baseline and passes whenever one is absent.
require_snapshot_baselines <- function(variant) {
  if (dir.exists(test_path("_snaps", variant))) {
    return(invisible(TRUE))
  }
  fail(paste0(
    "No committed snapshot baselines for variant '",
    variant,
    "'. ",
    "Every visual test would write a fresh baseline and pass. ",
    "Commit baselines for this variant, or correct the atlas schema."
  ))
}

expect_brain_doppelganger <- function(title, fig) {
  variant <- atlas_schema_variant()
  require_snapshot_baselines(variant)
  muffle_breaking_warnings(
    vdiffr::expect_doppelganger(title, fig, variant = variant)
  )
}

# 3D vertices, no 2D geometry.
atlas_without_2d_geometry <- function() {
  vertices <- data.frame(label = "lh_frontal")
  vertices$vertices <- list(1:3)
  ggseg.formats::ggseg_atlas(
    atlas = "empty",
    type = "cortical",
    core = data.frame(hemi = "left", region = "frontal", label = "lh_frontal"),
    data = ggseg.formats::ggseg_data_cortical(vertices = vertices)
  )
}

# geom_brain() adds the backdrop as a layer of its own.
brain_regions_layer <- function(built) {
  idx <- which(vapply(
    built$plot$layers,
    function(l) isTRUE(l$brain_rows %in% c("regions", "all")),
    logical(1)
  ))
  # The deprecated sf path sets no `brain_rows`, and adds one layer.
  if (length(idx) == 0) 1L else idx[[1]]
}
brain_regions_built <- function(built) built$data[[brain_regions_layer(built)]]
brain_regions_mapping <- function(built) {
  built$plot$layers[[brain_regions_layer(built)]]$computed_mapping
}

# Pairing label to region by row position breaks on a rebuild.
atlas_label_region_pairs <- function(atlas, n) {
  rows <- as.data.frame(atlas)
  rows <- rows[!is.na(rows$region) & !is.na(rows$label), c("label", "region")]
  utils::head(unique(rows), n)
}
