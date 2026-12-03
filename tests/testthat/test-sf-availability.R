describe("sf-dependent entry points fail gracefully without sf", {
  # The guard itself is ggseg.formats::require_sf(), unit-tested there. What
  # these pin is that ggseg's own sf entry points still reach it, and still
  # name ggseg's polygon route rather than ggseg.formats' default one.
  # local_mocked_bindings() must be called in the test's own frame: wrapped in
  # a helper it unwinds as the helper returns and silently mocks nothing.

  it("reposition_brain() aborts naming itself and the polygon route", {
    local_mocked_bindings(has_sf = function() FALSE, .package = "ggseg.formats")
    expect_error(
      reposition_brain(dk(), hemi ~ view),
      "reposition_brain.+requires the.+sf.+package"
    )
    expect_error(reposition_brain(dk(), hemi ~ view), "position_brain")
  })

  it("brain_join() with an sf-geometry data.frame aborts", {
    local_mocked_bindings(has_sf = function() FALSE, .package = "ggseg.formats")
    # A plain data.frame carrying a `geometry` column reaches the st_as_sf
    # branch directly (as.data.frame() is a no-op), so the guard there fires.
    df <- data.frame(atlas = "x", region = "insula", geometry = NA)
    expect_error(
      suppressMessages(brain_join(data.frame(region = "insula", p = 1), df)),
      "requires the.+sf.+package"
    )
  })

  it("geom_brain_sf() aborts naming the polygon default", {
    local_mocked_bindings(has_sf = function() FALSE, .package = "ggseg.formats")
    expect_error(
      suppressWarnings(geom_brain_sf(atlas = dk())),
      "geom_brain_sf.+requires the.+sf.+package"
    )
  })
})
