#' Lint Terminology in Markdown Files
#'
#' Scans all `.md` files in a given directory for a specified target word and 
#' optionally replaces it with a preferred alternative. This function is used 
#' to enforce consistent terminology across Epi-Workbench documentation and 
#' course materials.
#'
#' @param directory Path to the folder containing Markdown files to search.
#' @param target Character string. The word to search for (case-insensitive). 
#'        Default is `"instructor"`.
#' @param replacement Character string. The word to replace \code{target} with 
#'        when confirmed interactively. Default is \code{NULL}, meaning no 
#'        replacement is attempted.
#' @param ignore_path Optional path to an ignore file. If \code{NULL}, a file 
#'        named \code{.<target>_ignore.txt} is created in the root of 
#'        \code{directory}.
#' @param interactive_ignore Logical. If \code{TRUE}, the user is prompted to 
#'        interactively review each match, choose to ignore it in future runs, 
#'        or replace it with \code{replacement}.
#'
#' @return Invisibly returns a list of matches grouped by file, where each match 
#' includes the file name, line number, and the matching content.
#'
#' @details
#' This function uses **exact (non-fuzzy) matching**, so it may not detect 
#' typos or variations of the target word (e.g., `"intructors"` or `"stundent"`). 
#'
#' ## Ignore File Behavior
#' The function supports an ignore file to prevent repeatedly flagging lines that 
#' have already been reviewed and intentionally left unchanged:
#' \itemize{
#'   \item The ignore file is a simple text file where each ignored entry is stored 
#'         as a two-line block:
#'         \preformatted{
#'         --- filename.md ---
#'            Line 42: This is the original line content.
#'         }
#'   \item When the user chooses to ignore a line during an interactive run, the 
#'         function appends this two-line block to the ignore file.
#'   \item If the ignore file does not already exist, it is automatically created.
#'   \item On subsequent runs, any lines that exactly match an entry in the ignore 
#'         file will be excluded from the results.
#' }
#'
#' ## Why "Course Author"?
#' In Epi-Workbench, we have chosen to use **"course author"** instead of 
#' **"course instructor"** or **"course creator"** in most cases:
#' \itemize{
#'   \item It emphasizes thoughtful composition and content ownership.
#'   \item It accurately reflects the primary role of contributors—writing and 
#'         structuring course material.
#'   \item It avoids confusion with \emph{“course instructor”}, which implies live or 
#'         real-time teaching.
#'   \item It is more precise than \emph{“course creator”}, which could refer to 
#'         platform developers or curriculum designers.
#' }
#'
#' ## Why "Learner"?
#' Similarly, we prefer **"learner"** over **"student"** or **"member"**:
#' \itemize{
#'   \item The term "learner" is inclusive and reflects the diverse audience 
#'         of Epi-Workbench, which includes health professionals and the general public.
#'   \item Unlike "student," it does not imply a formal school setting, 
#'         grading, or enrollment.
#'   \item Unlike "member," it conveys an active process of gaining knowledge 
#'         rather than a passive association with a group.
#' }
#'
#' This function therefore provides a structured workflow to identify and optionally 
#' replace outdated or inconsistent terminology, while allowing flexibility to mark 
#' certain occurrences as intentionally retained.
#'
#' @references
#' For design rationale, development history, and related discussions, see the 
#' project conversation:  
#' [ChatGPT Discussion on lint_terminology()](https://chat.openai.com/share/68838532-c388-8320-b180-b691133bb884)
#'
#' @examples
#' # Lint for the term "instructor" and interactively replace with "author"
#' lint_terminology(here::here(),
#'                  target = "instructor",
#'                  replacement = "author",
#'                  ignore_path = here::here("utilities", ".instructor_ignore.txt"),
#'                  interactive_ignore = TRUE)
#'
#' # Lint for the term "student" and interactively replace with "learner"
#' lint_terminology(here::here(),
#'                  target = "student",
#'                  replacement = "learner",
#'                  ignore_path = here::here("utilities", ".student_ignore.txt"),
#'                  interactive_ignore = TRUE)
#'
#' @export
lint_terminology <- function(directory,
                             target = "instructor",
                             replacement = NULL,
                             ignore_path = NULL,
                             interactive_ignore = FALSE) {
  # ------------------------------------------------------------
  # lint_terminology()
  #
  # PURPOSE:
  #   This function scans all .md (Markdown) files in a given directory 
  #   for occurrences of a specified target word (e.g., "instructor"). 
  #
  #   It helps enforce consistent terminology across Epi-Workbench content:
  #     - It flags lines using non-preferred terms.
  #     - It allows interactive review of each occurrence.
  #     - It lets the user mark lines as "ignored" so they are not shown again.
  #     - It optionally allows in-place replacement of the target word with 
  #       a preferred replacement term (e.g., "author").
  #
  # ARGUMENTS:
  #   directory          Directory containing markdown (.md) files to search.
  #   target             The word to search for (case-insensitive).
  #   replacement        Optional preferred term to replace target with 
  #                      when the user confirms (default NULL = no replacement).
  #   ignore_path        Path to the ignore file. If NULL, defaults to 
  #                      ".<target>_ignore.txt" in the root of `directory`.
  #   interactive_ignore If TRUE, prompts the user to interactively decide
  #                      whether to ignore or replace each match.
  #
  # WHY THIS MATTERS:
  #   - EWB prefers "course author" instead of "course instructor" or 
  #     "course creator", and "learner" instead of "student".
  #   - This function makes it easier to enforce this terminology consistently.
  # ------------------------------------------------------------
  
  # ------------------------------
  # 1. Determine the ignore file path
  # ------------------------------
  if (is.null(ignore_path)) {
    # Name the ignore file dynamically based on the target word
    ignore_path <- file.path(directory, paste0(".", target, "_ignore.txt"))
  }
  
  # ------------------------------
  # 2. Load the ignore list
  # ------------------------------
  #   - The ignore file stores previously reviewed lines so they won't
  #     be flagged again.
  #   - Lines are saved as two-line blocks:
  #       --- filename ---
  #          Line X: <content>
  #   - We combine each pair of lines into a single string for easy matching.
  ignore_list <- if (file.exists(ignore_path)) {
    raw <- readLines(ignore_path, warn = FALSE)
    paste0(raw[seq(1, length(raw), 2)], "\n", raw[seq(2, length(raw), 2)])
  } else {
    character(0) # No ignore file yet → start empty
  }
  
  # ------------------------------
  # 3. Gather all .md files in the directory
  # ------------------------------
  md_files <- list.files(directory, pattern = "\\.md$", full.names = TRUE)
  
  # Prepare containers:
  results <- list()       # Store matches grouped by file
  new_ignores <- character(0)  # Track lines marked as ignored during this run
  
  # ------------------------------
  # 4. Scan each file for the target word
  # ------------------------------
  for (file in md_files) {
    lines <- readLines(file, warn = FALSE)  # Read the file contents
    match_idx <- grep(target, lines, ignore.case = TRUE)  # Find line numbers with matches
    
    # For each matching line, create a structured record
    matches <- lapply(match_idx, function(i) {
      header <- sprintf("--- %s ---", basename(file))     # File header
      content <- sprintf("   Line %d: %s", i, lines[i])   # Line number + content
      full_block <- paste(header, content, sep = "\n")    # Combine into a 2-line block
      
      # Skip lines already marked as ignored
      if (!(full_block %in% ignore_list)) {
        return(list(display = full_block, line_num = i, path = file))
      } else {
        return(NULL)  # Suppressed
      }
    })
    
    # Drop NULL entries (ignored lines)
    matches <- Filter(Negate(is.null), matches)
    
    # Store results if this file had matches
    if (length(matches) > 0) {
      results[[basename(file)]] <- matches
    }
  }
  
  # ------------------------------
  # 5. Output results to the console
  # ------------------------------
  if (length(results) == 0) {
    message(sprintf("No matches found for '%s' (after applying ignore list).", target))
  } else {
    # Loop through each match and show it to the user
    for (file in names(results)) {
      for (m in results[[file]]) {
        cat(m$display, "\n")  # Print formatted block: file + line
        
        # ------------------------------
        # 6. Interactive Mode: Ask user what to do
        # ------------------------------
        if (interactive_ignore) {
          # Prompt: Should this line be ignored in future runs?
          response <- readline(prompt = "    → Ignore this line in future runs? (y/n): ")
          
          if (tolower(response) == "y") {
            # Mark this line as ignored
            new_ignores <- c(new_ignores, m$display)
            
          } else if (!is.null(replacement)) {
            # If not ignored and a replacement term is provided, ask if user wants to replace it
            replace_response <- readline(
              prompt = sprintf("    → Replace '%s' with '%s' in this file? (y/n): ", target, replacement)
            )
            
            if (tolower(replace_response) == "y") {
              # ------------------------------
              # 7. Perform in-place replacement
              # ------------------------------
              file_lines <- readLines(m$path, warn = FALSE)
              
              # Replace all occurrences (case-insensitive) in the matched line
              updated_line <- gsub(target, replacement, file_lines[m$line_num], ignore.case = TRUE)
              
              # Update the line in the file content
              file_lines[m$line_num] <- updated_line
              
              # Save updated file back to disk
              writeLines(file_lines, con = m$path)
              
              # Notify user of successful replacement
              message(sprintf("    ✓ Replaced in %s (Line %d)", basename(m$path), m$line_num))
            }
          }
        }
      }
    }
  }
  
  # ------------------------------
  # 8. Save new ignored lines to the ignore file
  # ------------------------------
  if (interactive_ignore && length(new_ignores) > 0) {
    cat("\nWriting to ignore file...\n")
    
    # Open connection in append mode so we keep existing entries
    con <- file(ignore_path, open = "a", encoding = "UTF-8")
    
    # Split each 2-line block into individual lines before writing
    writeLines(unlist(lapply(new_ignores, function(x) unlist(strsplit(x, "\n")))), con)
    
    # Close file
    close(con)
    
    message("Added ", length(new_ignores), " line(s) to ", basename(ignore_path))
  }
  
  # ------------------------------
  # 9. Return results invisibly
  # ------------------------------
  # Returning invisibly means the user won't see it unless they explicitly print it.
  return(invisible(results))
}

# Examples for testing ----

# 1. Enforce instructor → author
# lint_terminology(here::here(),
#                  target = "instructor",
#                  replacement = "author",
#                  ignore_path = here::here("utilities", ".instructor_ignore.txt"),
#                  interactive_ignore = TRUE)

# 2. Enforce student → learner
# lint_terminology(here::here(),
#                  target = "student",
#                  replacement = "learner",
#                  ignore_path = here::here("utilities", ".student_ignore.txt"),
#                  interactive_ignore = TRUE)
