#' Run Wiki Quality Checks After Edits
#'
#' This function performs a series of post-edit quality checks on the EWB Wiki.
#' It is primarily designed to be run by opening `check_wiki.R` in RStudio and 
#' clicking the **Source** button. When sourced, the function automatically:
#' 
#' * Loads and runs all configured `lint_terminology()` jobs (e.g., enforcing consistent terminology)
#' * Supports interactive review of flagged terminology (if enabled in job settings)
#' * Optionally runs additional user-defined checks
#' * Prints workflow reminders for testing and Git version control
#'
#' The linting jobs are defined in `utilities/wiki_lint_jobs.R`, which contains 
#' a list of argument lists passed to `lint_terminology()`. Additional checks 
#' can be provided via the `extra_checks` argument if the function is called programmatically.
#'
#' @param lint_jobs A list of linting job definitions (each an argument list for `lint_terminology()`).
#'   If `NULL` (default), the function attempts to load jobs from 
#'   `utilities/wiki_lint_jobs.R`.
#' @param lint_path File path to the `lint_terminology.R` script. Defaults to 
#'   `here::here("utilities", "lint_terminology.R")`.
#' @param extra_checks Optional function or list of functions representing additional checks
#'   to run after the terminology checks. Each function should return a value
#'   (stored in the results list) and handle its own messaging.
#' @param reminder Logical; if `TRUE` (default), prints workflow reminders at the end.
#'
#' @details 
#' The function dynamically sources both `lint_terminology.R` and the default 
#' lint jobs configuration file. It executes each lint job sequentially, printing 
#' which term is being checked and allowing interactive review when requested. 
#' 
#' If you frequently modify utility functions or add new terminology rules, 
#' remember to update and source `testthat.R` before committing changes.
#'
#' @return 
#' Invisibly returns a named list containing results from all lint jobs and extra checks.
#'
#' @section Workflow:
#' 1. Open `check_wiki.R` in RStudio.  
#' 2. Click **Source** to execute the checks.  
#' 3. Review interactive prompts (if any) for terminology linting.  
#' 4. Follow the printed reminders to complete your workflow. 
#' 
#' @seealso [lint_terminology()] for details on how terminology checks work. 
#'
#' @references
#' Full development discussion for this function:  
#' https://chat.openai.com/c/68838532-c388-8320-b180-b691133bb884
#'
#' @examples
#' # Standard usage: (via Source button in RStudio)
#' # Opens the script and runs the checks with default configuration
#' 
#' # Programmatic usage:
#' custom_jobs <- list(
#'   list(directory = here::here(),
#'        target = "dataset",
#'        replacement = "data set",
#'        interactive_ignore = TRUE)
#' )
#' check_wiki(lint_jobs = custom_jobs)
check_wiki <- function(lint_jobs = NULL,
                       lint_path = here::here("utilities", "lint_terminology.R"),
                       extra_checks = NULL,
                       reminder = TRUE) {
  
  # Initialize a results list to store outputs from lint jobs and any extra checks
  results <- list()
  
  # --- 1. Load lint_terminology() from the user-defined path -----------------
  # The function is sourced dynamically to allow flexibility in moving/renaming the file.
  if (!file.exists(lint_path)) {
    stop("❌ lint_terminology.R not found at: ", lint_path)
  }
  source(lint_path)  # Makes lint_terminology() available in this environment
  
  # --- 2. Load default lint jobs configuration if none is provided -----------
  # By default, lint job definitions are stored in utilities/wiki_lint_jobs.R.
  if (is.null(lint_jobs)) {
    config_file <- here::here("utilities", "wiki_lint_jobs.R")
    
    if (file.exists(config_file)) {
      # Display the path relative to the project root to keep output clean
      root_dir <- here::here()
      display_path <- gsub(paste0("^", root_dir, "/?"), "", config_file)
      message("📄 Loading default lint jobs from: ", display_path)
      
      # Source the configuration file into a temporary environment to avoid
      # polluting the global environment, then extract wiki_lint_jobs
      env <- new.env()
      source(config_file, local = env)
      lint_jobs <- env$wiki_lint_jobs
      
    } else {
      stop("❌ No lint jobs provided and default config file not found: ", config_file)
    }
  }
  
  # --- 3. Run all defined lint_terminology() jobs ----------------------------
  # Each job in lint_jobs is a list of arguments passed to lint_terminology().
  for (i in seq_along(lint_jobs)) {
    args <- lint_jobs[[i]]
    
    # Print which linting job is being executed (with its target term)
    message(paste0("\n🔍 Running lint_terminology() job ", i, " (target = '", args$target, "')..."))
    
    # Call lint_terminology() with the specified arguments for this job
    results[[paste0("lint_", args$target)]] <- do.call(lint_terminology, args)
  }
  
  # --- 4. Run any additional user-defined checks -----------------------------
  # extra_checks can be a single function or a list of functions.
  if (!is.null(extra_checks)) {
    if (is.function(extra_checks)) extra_checks <- list(extra_checks)
    
    for (i in seq_along(extra_checks)) {
      fn <- extra_checks[[i]]
      message(paste0("\n🔍 Running extra check ", i, "..."))
      
      # Execute the check and store its result
      results[[paste0("extra_", i)]] <- fn()
    }
  }
  
  # --- 5. Print workflow reminders -------------------------------------------
  # Reminders help ensure that any changes to utility functions or wiki content
  # are properly tested and pushed to GitHub.
  if (reminder) {
    message("\n✅ Wiki checks complete.")
    message("💡 Remember to:")
    message("   1. Open and source testthat.R if you made changes to utility functions.")
    message("   2. Commit and push your updates to GitHub.")
  }
  
  # Return results invisibly so the function prints clean output but allows capturing if needed
  invisible(results)
}

# --- Usage Notes -------------------------------------------------------------
# This script is intended to be run by opening check_wiki.R in RStudio
# and clicking the "Source" button. This approach:
#   - Ensures the latest version of the function is loaded into memory
#   - Automatically runs the check_wiki() function with its default configuration
#   - Provides immediate feedback and reminders in the RStudio console
#
# If you ever need to call check_wiki() programmatically (e.g., from another script),
# you can still do so with custom arguments, for example:
#   check_wiki(lint_jobs = custom_lint_jobs)
#   check_wiki(lint_path = here::here("alt", "lint_terminology.R"))
#
# For now, we call it directly below so that sourcing this file executes the checks.

# --- Run the Wiki Checks -----------------------------------------------------
check_wiki()
