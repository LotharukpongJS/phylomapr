# Tests run against the small collection bundled with the package, whatever
# `phylomapr.dir` the user has set in their own session or .Rprofile.
withr::local_options(phylomapr.dir = NULL, .local_envir = teardown_env())
