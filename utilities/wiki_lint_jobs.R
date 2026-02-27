# =============================================================================
# wiki_lint_jobs.R
#
# This file defines the default set of terminology linting jobs used by the
# check_wiki() function. Each element in the wiki_lint_jobs list specifies
# a separate call to lint_terminology() with its own arguments.
#
# Full development discussion for this configuration can be found here:
# https://chat.openai.com/c/68838532-c388-8320-b180-b691133bb884
#
# check_wiki() will:
#   * Source this file if no lint_jobs argument is provided.
#   * Iterate over each job and run lint_terminology() using these parameters.
#   * Print interactive prompts if interactive_ignore = TRUE is set.
#
# Each job is a named list of arguments passed to lint_terminology():
#   - directory         : The root directory where the wiki files to scan are located.
#   - target            : The term to search for (case-insensitive).
#   - replacement       : The preferred replacement term.
#   - ignore_path       : Path to a file containing patterns or lines to ignore.
#   - interactive_ignore: Whether to prompt interactively when adding to the ignore list.
#
# To add new terminology rules:
#   1. Copy one of the existing job blocks.
#   2. Update the target, replacement, and ignore_path as needed.
#   3. Ensure ignore_path points to a valid ignore file (create it if necessary).
#
# Example of adding a new job:
#   list(
#     directory = here::here(),
#     target = "dataset",
#     replacement = "data set",
#     ignore_path = here::here("utilities", ".dataset_ignore.txt"),
#     interactive_ignore = TRUE
#   )
#
# NOTE:
#   * This file is sourced dynamically by check_wiki().
#   * Paths should always be defined using here::here() for consistency.
# =============================================================================

wiki_lint_jobs <- list(
  list(
    directory = here::here(),
    target = "instructor",
    replacement = "author",
    ignore_path = here::here("utilities", ".instructor_ignore.txt"),
    interactive_ignore = TRUE
  ),
  list(
    directory = here::here(),
    target = "student",
    replacement = "learner",
    ignore_path = here::here("utilities", ".student_ignore.txt"),
    interactive_ignore = TRUE
  )
)
