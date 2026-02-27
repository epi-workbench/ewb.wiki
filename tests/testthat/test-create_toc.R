# =============================================================================
# test-create_toc.R
# =============================================================================
# This file contains unit tests for the `create_toc()` function using the 
# `testthat` framework. The tests ensure that the function:
#   - Correctly extracts Markdown headings and formats them into a TOC
#   - Skips headings inside code blocks
#   - Properly slugifies headings (spaces → hyphens, punctuation removed)
#   - Does not include the "Page Contents" heading itself in the TOC
#   - Returns a fallback message when no headings are found
#
# Usage:
#   - Place this file in `tests/testthat/`
#   - Run `devtools::test()` or click "Source" in RStudio to run all tests
#
# These tests use a helper function (`write_md()`) to create temporary Markdown 
# files dynamically so no real files are needed.
# =============================================================================

# Load the testthat package
library(testthat)

# Load the function under test. Adjust the path as needed for your project.
source(here::here("utilities", "create_toc.R"))

# -----------------------------------------------------------------------------
# Helper function to create a temporary Markdown file for testing
# -----------------------------------------------------------------------------
write_md <- function(contents) {
  tmp <- tempfile(fileext = ".md")
  writeLines(contents, tmp)
  tmp
}

# -----------------------------------------------------------------------------
# Test 1: Basic TOC generation
# -----------------------------------------------------------------------------
# This test ensures that:
# - The function correctly detects both top-level (#) and sub-level (##) headings
# - The returned TOC contains properly formatted Markdown links
test_that("create_toc returns correct TOC for simple headings", {
  md <- c(
    "# Title",
    "",
    "Some text",
    "## Subheading",
    "",
    "More text"
  )
  file <- write_md(md)
  
  toc <- create_toc(file)
  
  # Check that both the main heading and subheading appear with correct anchors
  expect_true(grepl("- \\[Title\\]\\(#title\\)", toc))
  expect_true(grepl("  - \\[Subheading\\]\\(#subheading\\)", toc))
})

# -----------------------------------------------------------------------------
# Test 2: Ignoring headings inside code blocks
# -----------------------------------------------------------------------------
# This test ensures that:
# - Headings located within fenced code blocks (``` ... ```) are not included
# - Only headings outside of code blocks appear in the TOC
test_that("create_toc ignores headings inside code blocks", {
  md <- c(
    "# Heading 1",
    "```",
    "# This is inside a code block",
    "```",
    "## Heading 2"
  )
  file <- write_md(md)
  
  toc <- create_toc(file)
  
  # Should include Heading 1 and Heading 2, but not the code block heading
  expect_true(grepl("- \\[Heading 1\\]\\(#heading-1\\)", toc))
  expect_true(grepl("  - \\[Heading 2\\]\\(#heading-2\\)", toc))
  expect_false(grepl("inside-a-code-block", toc))
})

# -----------------------------------------------------------------------------
# Test 3: Slugification rules (spaces, punctuation, emoji)
# -----------------------------------------------------------------------------
# This test ensures that:
# - Spaces are replaced by hyphens in anchor links
# - Punctuation (e.g., colons, dashes) is removed in the slug
# - Emojis and symbols (e.g., ✅) are stripped cleanly
test_that("slugify correctly handles punctuation and spaces", {
  md <- c(
    "# TL;DR – Quick Code Block Reference",
    "## Use cases ✅"
  )
  file <- write_md(md)
  
  toc <- create_toc(file)
  
  # Check that special characters are removed and anchors are correctly slugified
  expect_true(grepl("\\(#tldr-quick-code-block-reference\\)", toc))
  expect_true(grepl("\\(#use-cases\\)", toc))
})

# -----------------------------------------------------------------------------
# Test 4: Excluding the TOC's own title
# -----------------------------------------------------------------------------
# This test ensures that:
# - A heading named exactly "Page Contents" is not included in the TOC
# - Other headings still appear normally
test_that("create_toc does not include Page Contents heading", {
  md <- c(
    "# Page Contents",
    "## Other Heading"
  )
  file <- write_md(md)
  
  toc <- create_toc(file)
  
  # Should not include a self-link for Page Contents
  expect_false(grepl("\\[Page Contents\\]", toc))
  expect_true(grepl("\\[Other Heading\\]", toc))
})

# -----------------------------------------------------------------------------
# Test 5: Handling files with no headings
# -----------------------------------------------------------------------------
# This test ensures that:
# - If no headings are found, the function returns the expected fallback message
test_that("create_toc returns fallback message for files with no headings", {
  md <- c(
    "This is just text.",
    "Not a heading."
  )
  file <- write_md(md)
  
  toc <- create_toc(file)
  
  # Verify fallback text appears in the result
  expect_match(toc, "\\*No headings found\\.\\*")
})

# -----------------------------------------------------------------------------
# Test 6: Controlling heading depth with max_depth
# -----------------------------------------------------------------------------
# This test ensures that:
# - The max_depth parameter correctly filters out headings deeper than the limit
# - The default (2) excludes level-3 headings and beyond
# - Increasing max_depth allows deeper headings to appear
test_that("max_depth correctly filters headings by level", {
  md <- c(
    "# H1",
    "## H2",
    "### H3",
    "#### H4"
  )
  file <- write_md(md)
  
  # Default: should only include H1 and H2
  toc_default <- create_toc(file)
  expect_true(grepl("\\[H1\\]", toc_default))
  expect_true(grepl("\\[H2\\]", toc_default))
  expect_false(grepl("\\[H3\\]", toc_default))
  expect_false(grepl("\\[H4\\]", toc_default))
  
  # Allow up to level 3
  toc_h3 <- create_toc(file, max_depth = 3)
  expect_true(grepl("\\[H3\\]", toc_h3))
  expect_false(grepl("\\[H4\\]", toc_h3))
  
  # Allow all levels
  toc_all <- create_toc(file, max_depth = 6)
  expect_true(grepl("\\[H4\\]", toc_all))
})
