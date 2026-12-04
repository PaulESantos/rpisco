## Maintenance update: rpisco 0.1.1

CRAN currently lists rpisco 0.1.0 (published 2026-11-29; verified 2026-12-03).
This submission is the maintenance release 0.1.1.

This update addresses Brian Ripley's report of 2026-12-02 (correction requested
before 2027-01-11).

### Examples with --run-donttest

Processing examples now use self-contained toy rasters. The reading example
creates and removes a small temporary raster. No example requires a populated
PISCO cache during non-interactive checks. The two remote-data workflows in
the Walter-Lieth vignette are shown with `eval = FALSE`; its bundled-data
examples continue to run. Explicit download and remote catalog
examples are guarded by `if (interactive())` because they access external
repositories and may transfer large datasets.

### Unavailable or changed Internet resources

Download failures and invalid downloaded content now produce informative messages
and return NULL invisibly, without warnings or errors. Partial downloads are
removed and existing cached files are preserved. `pisco_read(download = TRUE)`
propagates that result without attempting to open a missing file.

Catalog refresh failures, including unexpected response schemas, produce messages
and retain existing metadata. Invalid user inputs and missing explicitly supplied
local files still produce errors.

Offline regression tests cover connection failures, invalid checksums, truncated
content, changed metadata schemas, cache preservation, NULL propagation, and
successful downloads.

### Validation

Validated on Windows with R 4.6.2 and a UTF-8 locale:

* `R CMD build`: successful, including all six vignettes.
* `R CMD check --run-donttest --no-manual rpisco_0.1.1.tar.gz`: Status: OK
  (0 errors, 0 warnings, 0 notes), using an empty package cache.
* testthat: 161 passed, 0 failures, 0 warnings, 0 skips.

The maintainer additionally ran `devtools::check(manual = TRUE, cran = TRUE)`
on Windows with R 4.6.2. The supplied check log reports 0 errors, 0 warnings,
and 0 notes, including examples with `--run-donttest`, tests, vignette rebuilding,
and both PDF and HTML manuals. Incoming remote checks were disabled in that run.

The Fedora/R-devel configuration from the CRAN report was not available locally.
