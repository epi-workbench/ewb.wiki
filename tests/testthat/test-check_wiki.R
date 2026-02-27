# =============================================================================
# test-check_wiki.R
#
# Unit tests for the check_wiki() function.
#
# These tests validate the behavior of check_wiki(), ensuring that:
#   1. It correctly uses a custom lint_terminology.R file when provided.
#   2. It loads default lint jobs from wiki_lint_jobs.R when lint_jobs is NULL.
#   3. It stops with an error if the provided lint_path does not exist.
#   4. It stops with an error if no default config file is found.
#   5. It executes extra checks (extra_checks argument) and stores their results.
#
# Each test uses sandboxed temporary directories to avoid modifying the real
# project files. Where necessary, the real configuration is backed up and
# restored to prevent side effects.
# =============================================================================


# Path to the real check_wiki.R file (used in tests that call the actual function)
check_wiki_path <- here::here("utilities", "check_wiki.R")

# Load the check_wiki() function into the test environment
source(check_wiki_path)


# -----------------------------------------------------------------------------
# Test 1: check_wiki() sources lint_terminology() from the given path
# -----------------------------------------------------------------------------
# This test ensures that a custom lint_terminology.R can be passed via the
# lint_path argument and is used instead of the default implementation.
# No default wiki_lint_jobs.R is needed because lint_jobs is explicitly passed.
# -----------------------------------------------------------------------------
testthat::test_that("check_wiki() sources lint_terminology() from the given path", {
  tmp_dir <- tempdir()
  lint_file <- file.path(tmp_dir, "lint_terminology.R")
  writeLines("lint_terminology <- function(...) return('mocked lint ran')", lint_file)
  
  result <- withr::with_dir(tmp_dir, {
    check_wiki(
      lint_jobs = list(list(directory = ".", target = "foo")),
      lint_path = lint_file,
      reminder = FALSE
    )
  })
  
  testthat::expect_true("lint_foo" %in% names(result))
  testthat::expect_equal(result$lint_foo, "mocked lint ran")
})


# -----------------------------------------------------------------------------
# Test 2: check_wiki() loads default lint_jobs when not provided
# -----------------------------------------------------------------------------
# This test validates that when lint_jobs is NULL, the function falls back to
# loading wiki_lint_jobs.R from the default utilities/ location.
# It temporarily replaces the real wiki_lint_jobs.R with a mocked version and
# restores the original after the test.
# -----------------------------------------------------------------------------
testthat::test_that("check_wiki() loads default lint_jobs when not provided", {
  tmp_dir <- tempdir()
  utilities_dir <- file.path(tmp_dir, "utilities")
  dir.create(utilities_dir, showWarnings = FALSE)
  
  # Create a mock lint_terminology.R and wiki_lint_jobs.R
  lint_file <- file.path(utilities_dir, "lint_terminology.R")
  writeLines("lint_terminology <- function(...) return('mocked lint ran')", lint_file)
  config_file <- file.path(utilities_dir, "wiki_lint_jobs.R")
  writeLines("wiki_lint_jobs <- list(list(directory = '.', target = 'foo'))", config_file)
  
  # Backup the real config and temporarily replace it with the mock
  real_utilities <- here::here("utilities")
  backup_dir <- file.path(tempdir(), "utilities_backup")
  dir.create(backup_dir, showWarnings = FALSE)
  if (file.exists(file.path(real_utilities, "wiki_lint_jobs.R"))) {
    file.copy(file.path(real_utilities, "wiki_lint_jobs.R"),
              file.path(backup_dir, "wiki_lint_jobs.R"), overwrite = TRUE)
  }
  file.copy(config_file, file.path(real_utilities, "wiki_lint_jobs.R"), overwrite = TRUE)
  
  # Run the function (it now loads the mocked config)
  result <- check_wiki(lint_path = lint_file, reminder = FALSE)
  
  # Restore the original config file
  if (file.exists(file.path(backup_dir, "wiki_lint_jobs.R"))) {
    file.copy(file.path(backup_dir, "wiki_lint_jobs.R"),
              file.path(real_utilities, "wiki_lint_jobs.R"), overwrite = TRUE)
  }
  
  testthat::expect_true("lint_foo" %in% names(result))
  testthat::expect_equal(result$lint_foo, "mocked lint ran")
})


# -----------------------------------------------------------------------------
# Test 3: check_wiki() stops if lint_path does not exist
# -----------------------------------------------------------------------------
# This test ensures proper error handling when the specified lint_path does not
# point to an existing file.
# -----------------------------------------------------------------------------
testthat::test_that("check_wiki() stops if lint_path does not exist", {
  expect_error(
    check_wiki(
      lint_jobs = list(list(directory = ".", target = "foo")),
      lint_path = tempfile(fileext = ".R")
    ),
    "lint_terminology.R not found"
  )
})


# -----------------------------------------------------------------------------
# Test 4: check_wiki() stops if default config file is missing
# -----------------------------------------------------------------------------
# This test ensures that the function throws an error when no lint_jobs is
# provided and the default wiki_lint_jobs.R file does not exist.
# It temporarily renames the real config file and restores it afterward.
# -----------------------------------------------------------------------------
testthat::test_that("check_wiki() stops if default config file is missing", {
  tmp_dir <- tempdir()
  utilities_dir <- file.path(tmp_dir, "utilities")
  dir.create(utilities_dir, showWarnings = FALSE)
  
  # Mock lint_terminology.R so only the config is missing
  lint_file <- file.path(utilities_dir, "lint_terminology.R")
  writeLines("lint_terminology <- function(...) return('mocked lint ran')", lint_file)
  
  # Backup and temporarily remove the real config
  real_config <- here::here("utilities", "wiki_lint_jobs.R")
  backup <- file.path(tempdir(), "wiki_lint_jobs_backup.R")
  if (file.exists(real_config)) file.rename(real_config, backup)
  
  # Expect an error because no config file is present
  expect_error(
    withr::with_dir(tmp_dir, {
      check_wiki(lint_path = lint_file, lint_jobs = NULL)
    }),
    "No lint jobs provided and default config file not found"
  )
  
  # Restore the original file if it was backed up
  if (file.exists(backup)) file.rename(backup, real_config)
})


# -----------------------------------------------------------------------------
# Test 5: check_wiki() runs extra checks and stores their results
# -----------------------------------------------------------------------------
# This test confirms that any functions passed in extra_checks are executed and
# their results are included in the returned results list.
# -----------------------------------------------------------------------------
testthat::test_that("check_wiki() runs extra checks and stores their results", {
  tmp_dir <- tempdir()
  lint_file <- file.path(tmp_dir, "lint_terminology.R")
  writeLines("lint_terminology <- function(...) return('mocked lint ran')", lint_file)
  
  # Define an extra check that returns a simple value
  extra_fn <- function() return("extra ran")
  
  result <- check_wiki(
    lint_jobs = list(list(directory = ".", target = "foo")),
    lint_path = lint_file,
    extra_checks = extra_fn,
    reminder = FALSE
  )
  
  testthat::expect_equal(result$extra_1, "extra ran")
})
