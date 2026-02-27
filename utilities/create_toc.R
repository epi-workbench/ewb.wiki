#' Generate a Table of Contents from a Markdown File
#'
#' Scans a Markdown (`.md`) file for headings and returns a formatted table of
#' contents (TOC) as a character string. Only headings that begin with 1–6
#' `#` characters followed by a space are included. Headings inside code blocks
#' are ignored. The TOC uses GitHub-style anchor links, where punctuation is
#' removed from the link but retained in the display text.
#'
#' @param path A string specifying the path to the Markdown file to be scanned.
#' @param max_depth An integer between 1 and 6 specifying the maximum heading 
#'   level to include in the TOC. For example, `max_depth = 2` (default) will 
#'   include only `#` and `##` headings, while deeper headings (e.g., `###`) 
#'   will be excluded.
#'
#' @return A single character string containing the Markdown-formatted table of
#' contents. If no headings are found, a fallback message is returned.
#'
#' @details
#' Headings are detected using the standard ATX-style Markdown syntax (e.g.,
#' `#`, `##`, ..., `######`). Setext-style headings (`===` and `---`) are not
#' currently supported. Code blocks delimited by three or more backticks are
#' correctly identified and skipped during heading detection.
#' 
#' The `max_depth` argument allows control over how many heading levels are 
#' included. This is useful when you want a concise TOC that omits deeply nested 
#' sections.
#'
#' Anchor links are created by converting the heading text to lowercase,
#' removing all non-alphanumeric characters (except spaces and hyphens), and
#' replacing spaces with hyphens. This mirrors the anchor behavior used by
#' GitHub and other Markdown renderers.
#'
#' @references
#' ChatGPT conversation on generating Markdown TOCs in R:  
#' \url{https://chat.openai.com/share/4aeac8d7-3cbb-4f24-8de4-808f79b87a2a}  
#' ChatGPT conversation on refining slugify, code block handling, and tests:  
#' \url{https://chat.openai.com/share/f700f84a-3e1b-4ad8-99dd-7eb644218eb7}
#'
#' @examples
#' \dontrun{
#' # Include only H1 and H2 headings (default)
#' cat(create_toc("my-document.md"))
#'
#' # Include up to H3 headings
#' cat(create_toc("my-document.md", max_depth = 3))
#'
#' # Include all headings (H1–H6)
#' cat(create_toc("my-document.md", max_depth = 6))
#' }
#'
#' @export
create_toc <- function(path, max_depth = 2) {
  
  # Validate max_depth input
  if (!is.numeric(max_depth) || max_depth < 1 || max_depth > 6) {
    stop("`max_depth` must be a number between 1 and 6.")
  }
  
  # Helper function to convert heading text into a GitHub-style anchor link
  # Steps: lowercase, remove punctuation, replace spaces with hyphens
  slugify <- function(text) {
    text <- tolower(text)                                # Lowercase
    text <- gsub("[[:punct:]]", "", text)                # Remove punctuation (incl. symbols like ✅)
    text <- iconv(text, from = "UTF-8", to = "ASCII//TRANSLIT", sub = "") # Remove non-ASCII cleanly
    text <- gsub("[^a-z0-9 -]", "", text)                # Keep only letters, digits, spaces, and hyphens
    text <- gsub("\\s+", "-", text)                      # Replace spaces with hyphens
    text <- gsub("-+", "-", text)                        # Collapse multiple hyphens
    text <- gsub("^-|-$", "", text)                      # Trim leading/trailing hyphens
    text
  }
  
  # Read the file line by line
  lines <- readLines(path, warn = FALSE)
  
  # Variables to track state while scanning
  inside_code_block <- FALSE  # TRUE if we're currently inside a code block
  code_fence <- NULL          # Stores the exact fence string (e.g., "```" or "````")
  toc_lines <- list()         # Accumulates each TOC line
  
  # Process each line in the file
  for (line in lines) {
    line_trimmed <- trimws(line)  # Remove leading/trailing whitespace for safety
    
    # Detect the start or end of a code block (3+ backticks, like ``` or ````)
    fence_match <- regmatches(line_trimmed, regexpr("^`{3,}", line_trimmed))
    if (length(fence_match) > 0 && nzchar(fence_match)) {
      if (!inside_code_block) {
        # Start of a new code block — store fence string to detect matching end
        inside_code_block <- TRUE
        code_fence <- fence_match
      } else if (identical(fence_match, code_fence)) {
        # End of current code block — toggle state back
        inside_code_block <- FALSE
        code_fence <- NULL
      }
      next  # Skip processing this line
    }
    
    # Only attempt to match headings *outside* of code blocks
    if (!inside_code_block && grepl("^#{1,6} ", line_trimmed)) {
      # Match lines starting with 1–6 '#' characters followed by a space
      heading_match <- regexec("^(#{1,6})\\s+(.*)", line_trimmed)
      match <- regmatches(line_trimmed, heading_match)[[1]]
      
      if (length(match) > 0) {
        level <- nchar(match[2])         # Heading level (number of # symbols)
        title <- match[3]                # Text after the # symbols
        
        # Skip headings deeper than max_depth
        if (level > max_depth) next
        
        # Skip the TOC title itself
        if (tolower(title) == "page contents") next
        
        anchor <- slugify(title)         # Create anchor ID from heading text
        indent <- paste(rep("  ", level - 1), collapse = "")  # Indent subheadings
        toc_lines[[length(toc_lines) + 1]] <- sprintf("%s- [%s](#%s)", indent, title, anchor)
      }
    }
  }
  
  # If no headings were found, return fallback message
  if (length(toc_lines) == 0) {
    return("# Page Contents\n\n*No headings found.*")
  }
  
  # Combine lines into a complete Markdown-formatted string
  toc <- c("# Page Contents", "", toc_lines)
  paste(toc, collapse = "\n")
}

# Examples for testing ----
# create_toc(here::here("Code-Blocks.md")) |> cat()
