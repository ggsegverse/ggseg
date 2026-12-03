library(testthat)

# The sf coordinate path is the oracle the polygon renderer copies.

to_coords <- function(x, n) {
  cols <- c(".long", ".lat", ".subid", ".id", ".poly", ".order")
  if (length(x) == 0) {
    k <- data.frame(matrix(
      nrow = 0,
      ncol = length(cols)
    ))
    names(k) <- cols
    return(k)
  }

  k <- sf::st_combine(x)
  k <- sf::st_coordinates(k)
  k <- dplyr::as_tibble(k)
  k$L2 <- n * 10000 + k$L2
  k <- dplyr::group_by(k, L2)
  k <- dplyr::mutate(k, .order = dplyr::row_number())
  k <- dplyr::ungroup(k)
  names(k) <- cols

  k
}

sf2coords <- function(x) {
  dt <- x
  dt$ggseg <- lapply(
    seq_len(nrow(x)),
    function(i) to_coords(x$geometry[[i]], i)
  )
  dt$geometry <- NULL
  dt
}

# Mocking the whole sf surface is what makes the comparison honest.
local_sf_unusable <- function(.env = parent.frame()) {
  reject <- function(...) stop("the sf coordinate path was used")
  local_mocked_bindings(
    st_combine = reject,
    st_coordinates = reject,
    st_as_sf = reject,
    st_bbox = reject,
    .package = "sf",
    .env = .env
  )
}
