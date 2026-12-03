describe("brain_test_plot()", {
  it("returns a ggplot object", {
    p <- brain_test_plot(dk())
    expect_s3_class(p, "ggplot")
  })

  it("draws no legend, so snapshots stay text-free", {
    gt <- ggplot2::ggplotGrob(brain_test_plot(dk()))
    guide_boxes <- gt$grobs[grepl("guide-box", gt$layout$name, fixed = TRUE)]
    expect_true(all(vapply(
      guide_boxes,
      inherits,
      logical(1),
      what = "zeroGrob"
    )))
  })

  it("applies the atlas palette when present", {
    p <- brain_test_plot(dk())
    expect_false(is.null(p$scales$get_scales("fill")))
  })

  it("colours an atlas that ships no palette", {
    atlas <- dk()
    # set_atlas_palette() cannot clear a palette.
    atlas@palette <- NULL
    p <- brain_test_plot(atlas)

    expect_false(is.null(p$scales$get_scales("fill")))
    fills <- brain_layer_data(p)$fill
    expect_gt(length(unique(fills[!is.na(fills)])), 1L)
  })

  it("errors on a non-atlas input", {
    expect_error(brain_test_plot(1), "ggseg_atlas")
  })

  it("says why an atlas with a broken core is rejected", {
    # A structurally broken core is only reachable as a legacy list.
    atlas <- structure(
      as.list(dk()),
      class = c("cortical_atlas", "ggseg_atlas", "list")
    )
    atlas$core$label <- NULL

    expect_error(
      brain_test_plot(atlas),
      class = "ggseg.formats_invalid_atlas"
    )
  })

  it("lays out slice-based atlases by view without a hemi warning", {
    expect_no_warning(ggplot2::ggplot_build(brain_test_plot(aseg())))
  })

  it("keeps the slice-based layout that hemi ~ view resolves to", {
    by_view <- ggplot2::layer_data(brain_test_plot(aseg()))
    by_hemi_and_view <- suppressWarnings(ggplot2::layer_data(
      brain_test_plot(aseg(), position = position_brain(hemi ~ view))
    ))

    expect_identical(by_view, by_hemi_and_view)
  })
})
