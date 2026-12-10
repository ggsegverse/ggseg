describe("StatBrain", {
  it("is a ggplot2 Stat ggproto with a compute_panel", {
    expect_s3_class(StatBrain, "Stat")
    expect_type(StatBrain$compute_panel, "closure")
  })
})

describe("join_brain_values()", {
  poly <- ggseg.formats::as_polygon_atlas(dk())
  flat <- prepare_polygon_atlas(poly)

  it("keeps every atlas polygon and leaves unmatched regions NA", {
    reg <- sort(unique(ggseg.formats::atlas_regions(dk())))[1]
    d <- data.frame(region = reg, fill = 5)
    j <- join_brain_values(d, flat, mean, "region")
    expect_identical(nrow(j), nrow(flat))
    expect_identical(
      unique(j$fill[j$region %in% reg & !is.na(j$region)]),
      5
    )
    expect_true(anyNA(j$fill))
  })

  it("joins by label when data carries label but not region", {
    lbl <- sort(unique(ggseg.formats::atlas_labels(dk())))[1]
    d <- data.frame(label = lbl, fill = 1.5)
    j <- join_brain_values(d, flat, mean, "label")
    expect_identical(unique(j$fill[j$label %in% lbl]), 1.5)
  })

  it("returns the bare atlas when the data has no join keys", {
    d <- data.frame(other = 1)
    j <- join_brain_values(d, flat, mean, character(0))
    expect_identical(nrow(j), nrow(flat))
    expect_identical(j$group, j$.feature_id)
  })

  it("sets group to the polygon feature id", {
    d <- data.frame(
      region = sort(unique(ggseg.formats::atlas_regions(dk())))[1],
      fill = 1
    )
    j <- join_brain_values(d, flat, mean, "region")
    expect_identical(j$group, j$.feature_id)
  })
})

describe("stat_brain()", {
  it("produces the same layer output as geom_brain()", {
    regs <- sort(unique(ggseg.formats::atlas_regions(dk())))
    d <- data.frame(region = regs, value = seq_along(regs))
    g <- suppressMessages(ggplot2::ggplot_build(
      ggplot2::ggplot(d, ggplot2::aes(fill = value)) +
        geom_brain(atlas = dk()) +
        ggplot2::scale_fill_viridis_c()
    ))
    s <- suppressMessages(ggplot2::ggplot_build(
      ggplot2::ggplot(d, ggplot2::aes(fill = value)) +
        stat_brain(atlas = dk()) +
        ggplot2::scale_fill_viridis_c()
    ))
    expect_identical(brain_regions_built(g)$fill, brain_regions_built(s)$fill)
  })

  it("can pair StatBrain with a different geom", {
    p <- ggplot2::ggplot() +
      stat_brain(atlas = dk(), geom = "point")
    expect_gt(nrow(brain_regions_built(ggplot2::ggplot_build(p))), 0)
  })
})

describe("geom_brain() aggregates multiple rows per region", {
  regs <- sort(unique(ggseg.formats::atlas_regions(dk())))[1:4]
  long <- do.call(
    rbind,
    lapply(1:3, function(i) {
      data.frame(region = regs, value = (1:4) * 10 + i)
    })
  )

  # Capture the aggregated fill before the fill scale maps it to colour.
  raw_fill <- function(fun) {
    captured <- new.env()
    Spy <- ggplot2::ggproto(
      "Spy",
      GeomBrain,
      setup_data = function(self, data, params) {
        captured$fill <- data$fill
        ggplot2::ggproto_parent(GeomBrain, self)$setup_data(data, params)
      }
    )
    p <- ggplot2::ggplot(long) +
      stat_brain(
        atlas = dk(),
        ggplot2::aes(fill = value),
        geom = Spy,
        fun = fun
      )
    invisible(muffle_breaking_warnings(ggplot2::ggplot_build(p)))
    captured$fill
  }

  it("defaults to the mean of the rows", {
    # 12 is the mean of the region's three rows 11, 12 and 13
    expect_identical(min(raw_fill(mean), na.rm = TRUE), 12)
  })

  it("honours a custom fun", {
    expect_identical(min(raw_fill(max), na.rm = TRUE), 13)
    expect_identical(min(raw_fill(min), na.rm = TRUE), 11)
  })
})

describe("faceting without group_by (native via StatBrain)", {
  regs <- sort(unique(ggseg.formats::atlas_regions(dk())))
  faceted <- rbind(
    cbind(data.frame(region = regs, value = seq_along(regs)), cohort = "A"),
    cbind(data.frame(region = regs, value = rev(seq_along(regs))), cohort = "B")
  )
  build_faceted <- function(facet) {
    p <- ggplot2::ggplot(faceted) +
      geom_brain(atlas = dk(), ggplot2::aes(fill = value)) +
      facet +
      ggplot2::scale_fill_viridis_c()
    brain_regions_built(ggplot2::ggplot_build(p))
  }

  it("draws the complete atlas in every facet_wrap panel", {
    d <- build_faceted(ggplot2::facet_wrap(~cohort))
    expect_setequal(as.character(unique(d$PANEL)), c("1", "2"))
    per <- as.integer(table(d$PANEL))
    expect_length(unique(per), 1) # equal rows per panel = full atlas in each
  })

  it("works with facet_grid too", {
    d <- build_faceted(ggplot2::facet_grid(rows = ggplot2::vars(cohort)))
    expect_length(unique(d$PANEL), 2)
  })

  it("gives each panel its own aggregated values", {
    d <- build_faceted(ggplot2::facet_wrap(~cohort))
    expect_false(identical(d$fill[d$PANEL == 1], d$fill[d$PANEL == 2]))
  })
})

describe("faceting on an atlas column subsets the atlas (not replicate)", {
  # Faceting on hemi/view draws one slice per panel.
  panel_rows <- function(p) {
    d <- brain_regions_built(ggplot2::ggplot_build(p))
    as.integer(table(d$PANEL))
  }

  it("splits by hemisphere with facet_wrap(~hemi), no user data", {
    per <- panel_rows(
      ggplot2::ggplot() +
        geom_brain(atlas = dk(), show.legend = FALSE) +
        ggplot2::facet_wrap(~hemi)
    )
    # panel_rows() reads the regions layer only.
    flat <- prepare_polygon_atlas(ggseg.formats::as_polygon_atlas(dk()))
    full <- sum(!is.na(flat$region))
    expect_length(per, 2)
    # each panel is one hemisphere: fewer rows than the full atlas
    expect_true(all(per < full))
    expect_identical(sum(per), full)
  })

  it("splits by view with facet_wrap(~view), no user data", {
    per <- panel_rows(
      ggplot2::ggplot() +
        geom_brain(atlas = dk(), show.legend = FALSE) +
        ggplot2::facet_wrap(~view)
    )
    full <- nrow(prepare_polygon_atlas(ggseg.formats::as_polygon_atlas(dk())))
    expect_gt(length(per), 1)
    expect_true(all(per < full))
  })

  it("splits by hemisphere with user data too", {
    regs <- sort(unique(ggseg.formats::atlas_regions(dk())))
    d <- data.frame(
      region = regs,
      hemi = ifelse(grepl("frontal", regs, fixed = TRUE), "left", "right"),
      v = 1
    )
    per <- panel_rows(
      ggplot2::ggplot(d, ggplot2::aes(fill = v)) +
        geom_brain(atlas = dk()) +
        ggplot2::facet_wrap(~hemi)
    )
    full <- nrow(prepare_polygon_atlas(ggseg.formats::as_polygon_atlas(dk())))
    expect_length(per, 2)
    expect_true(all(per < full))
  })

  it("facets on a non-standard atlas core column (e.g. lobe)", {
    # Atlas columns are derived from the flattened atlas.
    flat <- prepare_polygon_atlas(ggseg.formats::as_polygon_atlas(dk()))
    skip_if_not("lobe" %in% names(flat))
    per <- panel_rows(
      ggplot2::ggplot() +
        geom_brain(atlas = dk(), show.legend = FALSE) +
        ggplot2::facet_wrap(~lobe)
    )
    expect_gt(length(per), 1)
    expect_true(all(per < nrow(flat)))
  })

  it("keeps the backdrop in every panel of a slice atlas (#217)", {
    # dk()'s context carries a hemisphere from the lh_/rh_ prefix.
    atlas <- ggseg.formats::aseg()
    flat <- prepare_polygon_atlas(ggseg.formats::as_polygon_atlas(atlas))
    context_rows <- is.na(flat$region)
    skip_if_not(
      any(context_rows) && all(is.na(flat$hemi[context_rows])),
      "aseg()'s context geometry carries a hemisphere"
    )

    p <- ggplot2::ggplot() +
      geom_brain(atlas = atlas, show.legend = FALSE) +
      ggplot2::facet_wrap(~hemi)
    layout <- ggplot2::ggplot_build(p)$layout$layout
    hemis <- sort(unique(stats::na.omit(flat$hemi)))

    expect_false(anyNA(layout$hemi))
    expect_identical(nrow(layout), length(hemis))

    backdrop <- brain_layer_data(p, context = TRUE)
    expect_gt(nrow(backdrop), 0)
    expect_identical(
      sort(unique(as.integer(backdrop$PANEL))),
      seq_along(hemis)
    )
  })
})

describe("geom_brain() with no data (atlas identity drives the stat)", {
  it("emits the full atlas coloured by the atlas palette", {
    d <- ggplot2::ggplot_build(
      ggplot2::ggplot() + geom_brain(atlas = dk())
    )$data[[1]]
    expect_gt(nrow(d), 0)
    expect_true(all(
      setdiff(unique(d$fill), "grey") %in%
        toupper(ggseg.formats::atlas_palette(dk()))
    ))
  })

  it("maps aes(fill = region) to the atlas's own regions without user data", {
    # Regression: atlas identity columns must reach aesthetics.
    b <- ggplot2::ggplot_build(
      ggplot2::ggplot() +
        geom_brain(
          atlas = dk(),
          ggplot2::aes(fill = region),
          show.legend = FALSE
        )
    )
    d <- brain_regions_built(b)
    expect_gt(nrow(d), 0)
    # every non-context region gets a colour (not the single grey fallback)
    expect_gt(length(unique(d$fill)), 10)
  })

  it("maps aes(fill = label) to the atlas labels without user data", {
    expect_no_error(
      ggplot2::ggplot_build(
        ggplot2::ggplot() +
          geom_brain(
            atlas = dk(),
            ggplot2::aes(fill = label),
            show.legend = FALSE
          )
      )
    )
  })

  it("keeps the atlas draw order when there is no user data", {
    # No user data -> reorder is off, so feature ids stay in atlas order.
    d <- ggplot2::ggplot_build(
      ggplot2::ggplot() + geom_brain(atlas = dk())
    )$data[[1]]
    expect_identical(d$group, d$.feature_id)
  })
})

describe("restore_key_columns()", {
  it("renames the internal key aesthetics back to the atlas columns", {
    data <- data.frame(.brain_key_label = c("a", "b"), v = 1:2)
    expect_identical(
      restore_key_columns(data, "label"),
      data.frame(v = 1:2, label = c("a", "b"))
    )
  })

  it("overwrites a same-named aesthetic, which is the user's text", {
    data <- data.frame(.brain_key_label = "a", label = "txt", v = 1)
    expect_identical(restore_key_columns(data, "label")$label, "a")
  })

  it("leaves data alone when no key travelled, including no keys at all", {
    # paste0() with zero-length keys returns the bare prefix.
    data <- data.frame(v = 1)
    expect_identical(restore_key_columns(data, character(0)), data)
    expect_identical(restore_key_columns(data, c("label", "region")), data)
  })
})


describe("stat_brain() and geom_brain() are one layer, two doors", {
  # They are a geom_*()/stat_*() pair in the ggplot2 sense -- geom_brain()
  # lets you swap the stat, stat_brain() lets you swap the geom -- so a guard
  # on one door only is a guard the user can walk around. Both now reach it
  # through geom_brain_polygon().
  views_drawn <- function(layer) {
    p <- ggplot2::ggplot() + layer
    length(unique(suppressWarnings(ggplot2::ggplot_build(p))$data[[1]]$view))
  }

  it("honours the deprecated side= in both", {
    expect_warning(geom_brain(atlas = dk(), side = "lateral"), "side")
    expect_warning(stat_brain(atlas = dk(), side = "lateral"), "side")

    expect_identical(
      views_drawn(suppressWarnings(stat_brain(atlas = dk(), side = "lateral"))),
      views_drawn(suppressWarnings(geom_brain(atlas = dk(), side = "lateral")))
    )
  })

  it("warns about an sf atlas from either door", {
    for (door in list(geom_brain, stat_brain)) {
      withr::local_options(lifecycle_verbosity = "warning")
      expect_warning(
        door(atlas = as_sf_atlas(dk())),
        class = "lifecycle_warning_deprecated"
      )
    }
  })

  it("draws the same views when given the same request", {
    expect_identical(
      views_drawn(stat_brain(atlas = dk())),
      views_drawn(geom_brain(atlas = dk()))
    )
  })
})
