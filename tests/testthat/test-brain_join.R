describe("brain_join", {
  regs <- sort(unique(ggseg.formats::atlas_regions(dk())))[1:4]
  some_data <- data.frame(
    region = rep(regs, 2),
    p = seq(0.1, 0.8, by = 0.1),
    grp = c(rep("G1", 4), rep("G2", 4)),
    stringsAsFactors = FALSE
  )

  it("joins ungrouped data to atlas", {
    single <- some_data[some_data$grp == "G1", ]
    expect_message(
      result <- brain_join(single, dk()),
      "Merging"
    )
    expect_s3_class(result, "sf")
  })

  it("auto-detects join columns", {
    single <- some_data[some_data$grp == "G1", ]
    expect_message(
      brain_join(single, dk()),
      "region"
    )
  })

  it("joins only on atlas keys, not every shared column", {
    atlas <- as.data.frame(dk())
    # Any shared non-key column does, so this does not rot if dk() drops lobe.
    extra <- setdiff(
      names(atlas),
      c(ggseg.formats::brain_join_keys(), "geometry")
    )
    skip_if_not(length(extra) > 0)
    # `lobe` is shared but is not a join key.
    single <- data.frame(region = regs[1:3], lobe = "frontal", p = 1:3)
    result <- suppressMessages(brain_join(single, dk()))
    expect_identical(nrow(result), nrow(atlas))
    expect_identical(
      sum(!is.na(result$p)),
      sum(atlas$region %in% single$region)
    )
  })

  it("joins on label alone when the data carries it", {
    # resolve_join_keys() takes `label` alone: unique per row.
    labs <- as.data.frame(dk())$label[1:3]
    stale <- data.frame(
      label = labs,
      region = "not-a-region",
      p = 1:3,
      stringsAsFactors = FALSE
    )

    result <- suppressMessages(brain_join(stale, dk()))

    # One row per label per view, so count labels rather than rows.
    expect_setequal(unique(result$label[!is.na(result$p)]), labs)
  })

  it("says which keys it merged on", {
    labs <- as.data.frame(dk())$label[1:2]
    expect_message(
      brain_join(data.frame(label = labs, p = 1:2), dk()),
      "label"
    )
  })

  it("errors when data shares no join key with the atlas", {
    expect_error(
      brain_join(data.frame(lobe = "frontal", p = 1), dk()),
      class = "ggseg_no_join_keys"
    )
  })

  it("respects explicit by argument", {
    single <- some_data[some_data$grp == "G1", ]
    result <- brain_join(single, dk(), by = "region")
    expect_s3_class(result, "sf")
  })

  it("joins grouped data producing one atlas per group", {
    grouped <- group_by(some_data, grp)
    expect_message(
      result <- brain_join(grouped, dk()),
      "Merging"
    )
    expect_s3_class(result, "sf")
    expect_true("grp" %in% names(result))
    expect_identical(sort(unique(result$grp)), c("G1", "G2"))
    atlas_rows <- nrow(as.data.frame(dk()))
    rows_per_grp <- tapply(result$grp, result$grp, length)
    expect_true(all(rows_per_grp == atlas_rows))
  })

  it("says nothing when every data row matches", {
    # The atlas carries geometry, so it reaches the check as an sf frame.
    # Subsetting its key with `[` would keep the geometry column too, and
    # every correct row would be reported as unmatched.
    valid <- data.frame(
      region = sort(unique(ggseg.formats::atlas_regions(dk())))[1:4],
      p = 1:4,
      stringsAsFactors = FALSE
    )

    expect_no_warning(
      suppressMessages(brain_join(valid, dk())),
      class = "ggseg_unmatched_data"
    )
  })

  it("reads every dplyr `by` spelling", {
    # The unmatched check runs after the join precisely so dplyr parses
    # `by`: a pre-join key comparison cannot read `join_by()`.
    renamed <- data.frame(
      roi = sort(unique(ggseg.formats::atlas_regions(dk())))[1:2],
      p = 1:2,
      stringsAsFactors = FALSE
    )

    spellings <- list(
      named = c("region" = "roi"),
      join_by = dplyr::join_by(region == roi)
    )

    joined <- lapply(spellings, function(by) {
      expect_no_warning(
        out <- brain_join(renamed, dk(), by = by),
        class = "ggseg_unmatched_data"
      )
      unique(stats::na.omit(out$p))
    })

    expect_identical(joined$named, 1:2)
    expect_identical(joined$join_by, 1:2)
  })

  it("warns when data has unmatched regions", {
    bad_data <- data.frame(
      region = "not a real region",
      p = 0.5,
      stringsAsFactors = FALSE
    )
    expect_warning(
      expect_message(brain_join(bad_data, dk())),
      class = "ggseg_unmatched_data"
    )
  })

  it("returns tibble when atlas has no geometry", {
    atlas_df <- as.data.frame(dk())
    atlas_df$geometry <- NULL
    single <- some_data[some_data$grp == "G1", ]
    expect_message(
      result <- brain_join(single, atlas_df),
      "Merging"
    )
    expect_s3_class(result, "tbl_df")
  })
})
