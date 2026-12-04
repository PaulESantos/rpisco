test_that("network failures return NULL and preserve cached files", {
  cache <- tempfile("rpisco-offline-")
  dir.create(cache)
  on.exit(unlink(cache, recursive = TRUE), add = TRUE)
  target <- file.path(cache, .pisco_current_files()$monthly$filename)
  writeLines("existing cache", target)
  original <- readBin(target, "raw", n = file.info(target)$size)
  partial <- NULL
  local_mocked_bindings(req_perform = function(req, path, ...) {
    partial <<- path
    writeLines("partial download", path)
    stop("HTTP 503 / connection unavailable")
  }, .package = "httr2")
  expect_message(result <- pisco_download("monthly", destdir = cache,
    overwrite = TRUE, refresh = FALSE, quiet = TRUE), "Failed to download")
  expect_null(result)
  expect_false(file.exists(partial))
  expect_identical(readBin(target, "raw", n = file.info(target)$size), original)
  expect_identical(pisco_download("monthly", destdir = cache, quiet = TRUE),
                   normalizePath(target, winslash = "/"))
})

test_that("changed or truncated resources are not cached", {
  cache <- tempfile("rpisco-invalid-")
  dir.create(cache)
  on.exit(unlink(cache, recursive = TRUE), add = TRUE)
  local_mocked_bindings(req_perform = function(req, path, ...) {
    writeLines("invalid resource", path)
    list(status_code = 200L)
  }, .package = "httr2")
  expect_message(result <- pisco_download("monthly", destdir = cache,
    refresh = FALSE, quiet = TRUE), "checksum verification failed")
  expect_null(result)
  expect_message(result <- pisco_download("monthly", destdir = cache,
    verify_md5 = FALSE, refresh = FALSE, quiet = TRUE), "empty or corrupted")
  expect_null(result)
  expect_length(list.files(cache), 0L)
})

test_that("read stops gracefully when an authorized download fails", {
  cache <- tempfile("rpisco-read-")
  old <- getOption("rpisco.cache_dir")
  options(rpisco.cache_dir = cache)
  on.exit({options(rpisco.cache_dir = old); unlink(cache, recursive = TRUE)}, add = TRUE)
  local_mocked_bindings(pisco_download = function(...) {
    message("Remote resource unavailable")
    invisible(NULL)
  })
  expect_message(result <- pisco_read("monthly", download = TRUE), "Remote resource unavailable")
  expect_null(result)
  expect_error(pisco_read("monthly"), "File not found in the local cache")
})

test_that("unavailable metadata retains the current catalog without warnings", {
  before <- .pisco_current_files()
  on.exit(.pisco_catalog_state$files <- before, add = TRUE)
  local_mocked_bindings(req_perform = function(...) stop("offline"), .package = "httr2")
  expect_message(result <- pisco_refresh_catalog(), "Could not refresh")
  expect_equal(nrow(result), 0L)
  expect_identical(.pisco_current_files(), before)
  expect_silent(pisco_refresh_catalog(quiet = TRUE))
})

test_that("changed metadata schemas retain the current catalog", {
  before <- .pisco_current_files()
  on.exit(.pisco_catalog_state$files <- before, add = TRUE)
  local_mocked_bindings(
    req_perform = function(...) list(),
    resp_body_json = function(...) list(files = list(list(name = "PISCOp_m.nc")),
                                       results = "unexpected schema"),
    .package = "httr2"
  )
  expect_message(result <- pisco_refresh_catalog(), "Could not refresh")
  expect_equal(nrow(result), 0L)
  expect_identical(.pisco_current_files(), before)
})

test_that("valid downloads are saved and returned", {
  cache <- tempfile("rpisco-success-")
  dir.create(cache)
  on.exit(unlink(cache, recursive = TRUE), add = TRUE)
  local_mocked_bindings(req_perform = function(req, path, ...) {
    writeBin(as.raw(rep(1, 200)), path)
    list(status_code = 200L)
  }, .package = "httr2")
  result <- pisco_download("monthly", destdir = cache, verify_md5 = FALSE,
                           refresh = FALSE, quiet = TRUE)
  expect_true(file.exists(result))
  expect_equal(file.info(result)$size, 200)
})
