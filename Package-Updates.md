This page is **not** a step-by-step guide for creating R packages. For that, refer to: 
 - [Hadley's R Packages book](https://r-pkgs.org/) 
 - [Brad's R Notes on packages](https://brad-cannell.github.io/r_notes/my-package-notes.html).

# Page Contents

-   [Package Update Instructions](#package-update-instructions)
-   [Creating Quarto Template Files](#creating-quarto-template-files)    
-   [RStudio Addins](#rstudio-addins)    
-   [Issues](#issues)
-   [Tips and Troubleshooting](#tips-and-troubleshooting)

# Package Update Instructions

When making changes to the `ewb` package, follow this general update workflow:

1. Increment the version number in the `DESCRIPTION` file.

2. Update the `NEWS.md` file to summarize changes.

3. Save all changes.

4. Regenerate documentation with `devtools::document()`.

5. Run unit tests with `devtools::test()`.

6. Run checks using `devtools::check()`.

7. Build the package with `devtools::build()`.

For more context and guidance, see: [Brad's R Notes – Package Quick Start](https://brad-cannell.github.io/r_notes_quarto/chapters/packages_quick_start/packages_quick_start.html)

[Top](#top)

# Creating Quarto Template Files

This section outlines how to add Quarto template files to the `ewb` package.

> [!WARNING]  
> As of now, RStudio does not support adding `.qmd` templates to the New Quarto Document dialog the same way it supports `.Rmd` templates.

However, by following guidance from this [blog post](https://spencerschien.info/post/r_for_nonprofits/quarto_template/), it's possible to include Quarto templates in a package with a few workarounds:

- A custom function is required to load the template. For example, to create a new coding lesson, run: `ewb::new_quarto_lesson_coding()`

- Optionally, we can create a corresponding RStudio add-in using [these instructions](https://rstudio.github.io/rstudioaddins/#:~:text=If%20you%20want%20to%20create,at%20inst%2Frstudio%2Faddins.).

## Quick steps to create a new Quarto template

1. Navigate to `inst/extdata/_extensions/` and create a new folder for the template.

    - Name the folder the same as the template file (e.g., `lesson_coding`).

2. Inside this folder, add:

    - `_extension.yml`: Contains metadata for the template.

    - `<template>.qmd` (e.g., `lesson_coding.qmd`): The actual template file.

3. In the `R/` directory, create a function that copies the template to the working directory (e.g., `new_quarto_lesson_coding.R`).

4. Write a unit test for the function.

5. Optionally, create an RStudio add-in that calls the function.

6. Follow all steps in the [Package Update Instructions](#package-update-instructions) section above.

[Top](#top)

# RStudio Addins

This package includes **RStudio Addins** to make it even easier to insert template files. The supporting code is located in:

- `R/`: Contains the R functions triggered by the add-ins

- `inst/extdata/`: May contain data or assets used by the add-in functions

- `inst/rstudio/`: Contains the `addins.dcf` file that defines add-in metadata

## Quick Steps to Create a New Add-in

1. Write the function you want to expose via the add-in, and place it in the `R/` directory (e.g., `new_quarto_lesson_coding.R`).

2. Open `inst/rstudio/addins.dcf`, and add a new entry with metadata for your add-in.

3. Complete the full [Package Update Instructions](#package-update-instructions) to regenerate documentation, check, and rebuild the package.

[Top](#top)

# Issues

## Issue labels

Here is a template for issue labels, descriptions, and colors.

| Label            | Description                                                                    | Color   | Additional Notes                                                      |
|------------------|--------------------------------------------------------------------------------|---------|-----------------------------------------------------------------------|
| bug              | Something isn't working                                                        | #d73a4a |                                                                       |
| documentation    | Improvements or additions to the documentation                                 | #0075ca | Hex sticker, add packagedown, update README.                          |
| duplicate        | This issue or pull request already exists                                      | #cfd3d7 |                                                                       |
| enhancement      | New feature or functionality                                                   | #a2eeef |                                                                       |
| good first issue | Good for newcomers                                                             | #7057ff |                                                                       |
| help wanted      | We'd love your help!                                                           | #008672 |                                                                       |
| quick            | These tasks may not be the most critical, but they should all be pretty quick. | #e4e669 | Potentially good for triage. Let's get these knocked out and move on. |
| question         | General questions - not an issue/task                                          | #d876e3 |                                                                       |
| future           | Things to consider in the future                                               | #7057ff | I'm not sure I want to keep this one. Going with it for now.          |

[Top](#top)

# Tips and Troubleshooting

## Avoiding Non-ASCII Character Errors (e.g., Emoji)

When updating functions that insert text into `.qmd` files (e.g., `insert_hints()`), using emojis or other non-ASCII characters directly in string literals may cause `devtools::check()` to fail with an error like: `Found the following non-ASCII characters:`

To fix this:

- Replace the character with its Unicode-escaped version using `stringi::stri_escape_unicode()`.

Example:

```r
stringi::stri_escape_unicode("🔄")
#> "\\U0001f501"
```

- Then, update the string in your R function to use the escaped version:

```r
"Some text \\U0001f501 more text"
```

Alternatively, paste the line into ChatGPT and ask it to replace all non-ASCII characters with Unicode escapes.
