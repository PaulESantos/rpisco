# Changelog

## rpisco 0.1.1

- Make processing and reading examples independent of Internet access
  and a populated cache, including checks with `--run-donttest`.
- Keep remote-data vignette workflows unevaluated during builds while
  retaining executable bundled-data examples.
- Run explicit download and metadata examples only in interactive
  sessions.
- Return `NULL` invisibly with an informative message when downloads
  fail or remote content fails validation; preserve existing cache files
  and remove partial downloads.
- Propagate failed authorized downloads safely through
  [`pisco_read()`](https://PaulESantos.github.io/rpisco/reference/pisco_read.md).
- Retain existing catalog metadata when repositories are unavailable or
  return an unexpected schema, without warnings or errors.
- Add offline regression tests for network failures, invalid content,
  changed metadata, cache preservation, and successful downloads.
