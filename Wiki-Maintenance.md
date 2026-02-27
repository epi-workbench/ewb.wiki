This page contains guidance for updating and maintaining the `ewb` wiki.

# Page Contents

- [Quick Start](#quick-start)
- [Cloning the Wiki Locally](#cloning-the-wiki-locally)
- [Wiki Headings](#wiki-headings)
- [Creating New Wiki Pages](#creating-new-wiki-pages)
  - [Heading Style Guidelines](#heading-style-guidelines)
  - [Maintaining the page contents section](#maintaining-the-page-contents-section)
- [Sidebars](#sidebars)
- [Footers](#footers)
- [Links](#links)
  - [External links](#external-links)
  - [Section links](#section-links)
  - [Wiki page links](#wiki-page-links)
- [Images](#images)
  - [Standard markdown syntax](#standard-markdown-syntax)
  - [HTML img tag](#html-img-tag)
  - [GitHub markup syntax](#github-markup-syntax)
- [Callout boxes](#callout-boxes)
- [Running Wiki Quality Checks](#running-wiki-quality-checks)
  - [Updating the Checks](#updating-the-checks)

# Quick Start

Here is some code you can copy and paste to quickly create a wiki page. This assumes that you have opened a new text file in RStudio and will save it as a .md file with the name you want to appear in the sidebar.

``` markdown
A quick overview of what this page is about.

# Page Contents

-   [Section 1](#section-1)

# Section 1

Some content

[Top](#top)
```

[Top](#top)

# Cloning the Wiki Locally

If we don't *need* to clone the wiki locally, then it we may not want to. Cloning it locally does give you some added functionality (e.g., more control over the sidebar, easier to add graphics, easier to track versions), but that additional functionality comes with some additional overhead to maintain (i.e., commit, push, pull).

Creating, updating, and maintaining a wiki that hasn't been cloned to the local repository is fairly self explanatory. So, the rest of this page assumes that we have cloned the wiki to a local repo on our computer.

To clone the wiki locally

1.  First, create the wiki on GitHub.

2.  Copy the `Clone this wiki locally` link in the bottom-right hand corner of the screen.

3.  Use that link to clone the wiki locally. I tend to use GitKraken.

    1.  Click `Clone a repo` .

    2.  Chose a location on the local machine for the repo.

    3.  Paste in the URL you copied from GitHub.

    4.  Open a new RStudio session.

    5.  Create a new R Project from an existing directory. It isn't necessary to make it an R Project, but I think that makes it easier to work with and it doesn't hurt anything.

[Top](#top)

# Wiki Headings

This section assumes that the wiki has been cloned to the local computer and is being edited there.

On GitHub,

-   The first header displayed (e.g., "Home") comes from the .qmd/.md file name (e.g., `Home.qmd`).

-   The second header displayed (e.g., "Welcome to the wiki!") comes from title in the yaml header of the the .qmd file name. For example, `title: "Welcome to the Test Quarto Book wiki!"`. **Often, we won't want to add a title to the Quarto file. It isn't required and it creates a weird "second" page title.**

-   The remaining headers come from headers embedded in the .qmd document. For example, `# Wiki headers`.

[Top](#top)

# Creating New Wiki Pages

1.  We typically want to create new pages as .md files. However, if you need rendered code to appear on your wiki page, which is actually pretty rare, then create the wiki page using a .qmd document. All that needs to be in the yaml header at the top of the .qmd file is `format: gfm`. You should also add this comment to line 5 of the .qmd document: `<!-- This .md file is generated from a .qmd of the same name. Please edit that file -->`.

    -   Remember that the .md file name is what will appear in the sidebar table of contents and as the title at the top of the page.

    -   The primary reason I don't recommend using .qmd files most of the time is that doing so makes it difficult (impossible?) to update a wiki page directly in GitHub and then pull the changes down to my local machine. However, making changes that way can be really useful and expedient sometimes.
    
    -   You can still use the visual editor in RStudio when working with .md files.

2.  Create a `Page contents` section at the top of the page. Link to sections on the page using this syntax: `* What is contained in this wiki?` .

3.  Create sections using markdown headings like normal. Start with level-one headings.

4.  If using a .qmd document, click `Render` to generate the .md files that will actually appear on the wiki.

5.  If the page is long, it can be helpful to add a quick link to the top of the page at the end of each section `[Top](#top)`.

6.  After creating a new page, don't for get to explicitly add it to the `_sidebar`.

[Top](#top)

# Page Contents

The `Page contents` section serves as a miniature `Table of contents` for the current page. It helps readers quickly navigate long documents, while the wiki sidebar serves as the main navigation for the entire wiki. 

The contents of this section should always accurately reflect the headings in the page. To keep it up to date, we use the `create_toc()` utility function.

## Heading Style Guidelines

To maintain consistency across the wiki:

- **Level 1 headings** (`#`) should be written in **Title Case**.
- **All other headings** (`##` and deeper) should be written in regular sentence case.

These conventions improve readability and align with the formatting used in the automatically generated Page Contents links.

## Maintaining the page contents section

You do not need to manually write or edit this section. Instead, run the `create_toc()` function to generate it automatically:

1. Open an R session in the project root.

2. Source the TOC generator:

```r
source("utilities/create_toc.R")
```

3. Generate a TOC for the page you are editing:

```r
cat(create_toc("path/to/wiki-page.md"))
```

4. Copy the output and paste it under the # Page Contents heading in the wiki file.
  - The function automatically excludes the Page Contents heading itself.
  - By default, only level 1 and level 2 headings are included.
  
### Including deeper headings

If you need to display more levels in the TOC, adjust the max_depth argument:

```r
Copy
Edit
# Include up to level 3 headings
cat(create_toc("path/to/wiki-page.md", max_depth = 3))

# Include all headings (levels 1–6)
cat(create_toc("path/to/wiki-page.md", max_depth = 6))
```

### Example page contents markdown

Here is what the Page Contents section of this page looked like at the time of this writing:

```
# Page Contents

- [Quick Start](#quick-start)
- [Cloning the Wiki Locally](#cloning-the-wiki-locally)
- [Wiki Headings](#wiki-headings)
- [Creating New Wiki Pages](#creating-new-wiki-pages)
- [Sidebars](#sidebars)
- [Footers](#footers)
- [Links](#links)
  - [External links](#external-links)
  - [Section links](#section-links)
  - [Wiki page links](#wiki-page-links)
- [Images](#images)
  - [Standard markdown syntax](#standard-markdown-syntax)
  - [HTML img tag](#html-img-tag)
  - [GitHub markup syntax](#github-markup-syntax)
- [Callout boxes](#callout-boxes)
```

Always regenerate this section with `create_toc()` whenever you add, remove, or rename headings. This ensures the page contents remain accurate and consistent with the document.

[Top](#top)

# Sidebars

We can create a customized table of contents as a sidebar. Do not use a .qmd file to create the sidebar. Instead, use a specific file called `_Sidebar.md`. Here is an example of what the `_Sidebar.md` file from the [R4Epi wiki](https://github.com/brad-cannell/r4epi/wiki) looks like.

``` markdown
<img src="r4epi_icon.png" alt="R4Epi hex logo" width="100" height="115" style="margin: 0 1em 0 1em">

# R for Epidemiology Wiki

* [[Home]]

## Authoring Procedures

* [[Structure]]   
* [[Formatting]]  
* [[Emphasizing Text]]  
* [[Cache]]
* [[Ideas]]   
* [[Publishing]]

## Wiki maintenance

* [[Wiki SOP]]
```

You can also look at the `_sidebar.md` file for this wiki.

[Top](#top)

# Footers

We can create a customized footer. Do not use a .qmd file to create the footer. Instead, use a specific file called `_Footer.md`. Here is an example of what the `_Footer.md` file from the [R4Epi wiki](https://github.com/brad-cannell/r4epi/wiki) looks like.

``` markdown
<img align="left" src="r4epi_icon.png.png" alt="R4Epi hex logo" width="50" height="58" style="margin: 0 1em 0 1em"> [R for Epidemiology](https://www.r4epi.com) &bull; [Contributor Guide](https://www.contributor-covenant.org/version/2/0/code_of_conduct/) &bull; [Wiki Home](https://github.com/brad-cannell/r4epi/wiki) &bull; [Author Website](www.bradcannell.com)
```

You can also look at the `_Footer.md` file for this wiki.

[Top](#top)

# Links

Here are some notes about creating links in the wiki.

## External links

You can use normal markdown syntax to create external links (e.g., to websites).

```{markdown}
Here is a link to [R for Epidemiology](https://www.r4epi.com)
```

Here is a link to [R for Epidemiology](https://www.r4epi.com)

## Section links

You can link to a section header within a page using the following syntax.

```{markdown}
[Section header name](#section-header-name)
```

When using the above syntax, start with the pound symbol, use every word in the section header, each word must start with a lowercase letter, and each word must be separated with a dash. If there are punctuation symbols in the section header, just ignore them in the link.

## Wiki page links

In the sidebar, you can create links to pages within the wiki using this syntax. 

```{markdown}
[[Home]]
```

It also works within a wiki page. For example:

[[Home]]

To add a link to another wiki page using descriptive text, use this syntax.

```{markdown}
[[Link to the home page|Home]]
```

[[Link to the home page|Home]]

[Top](#top)

# Images

This section outlines the syntax for adding images to GitHub wiki pages.

Unfortunately, the standard markdown syntax (i.e., `![Alt Text](image.png)`) doesn't always reliably work. Below, we provide some exaples of alternative syntax.

## Standard markdown syntax

```{markdown}
![Screenshot of the tip callout box](img/EPI-Workbench_Dark_Blue.jpg)
```

![Alt Text](img/EPI-Workbench_Dark_Blue.jpg)

## HTML img tag

```{markdown}
<img alt="Screenshot of the tip callout box" src="img/EPI-Workbench_Dark_Blue.jpg" />
```

<img alt="Screenshot of the tip callout box" src="img/EPI-Workbench_Dark_Blue.jpg" />

## GitHub markup syntax

```{markdown}
[[img/EPI-Workbench_Dark_Blue.jpg|"Screenshot of the tip callout box"]]
```

[[img/EPI-Workbench_Dark_Blue.jpg|"Screenshot of the tip callout box"]]

[Top](#top)

# Callout boxes

Here is an example of all 5 types of callout boxes that work with GitHub wiki pages as of this writing. The examples are taken from this [discussion post](https://github.com/orgs/community/discussions/16925).

```{markdown}
> [!NOTE]  
> Highlights information that users should take into account, even when skimming.

> [!TIP]
> Optional information to help a user be more successful.

> [!IMPORTANT]  
> Crucial information necessary for users to succeed.

> [!WARNING]  
> Critical content demanding immediate user attention due to potential risks.

> [!CAUTION]
> Negative potential consequences of an action.
```

**Here is how they are displayed:**

> [!NOTE]  
> Highlights information that users should take into account, even when skimming.

> [!TIP]
> Optional information to help a user be more successful.

> [!IMPORTANT]  
> Crucial information necessary for users to succeed.

> [!WARNING]  
> Critical content demanding immediate user attention due to potential risks.

> [!CAUTION]
> Negative potential consequences of an action.

[Top](#top)

# Running Wiki Quality Checks

The wiki quality checks are designed to enforce consistent terminology and help catch common errors before committing changes. These checks use the `check_wiki()` function, which scans the wiki for predefined terms (e.g., replacing "instructor" with "author" and "student" with "learner") and optionally runs additional validations.

**When to run:**

- After making any edits to wiki pages, especially if they involve terminology updates.
- Before committing changes to GitHub to ensure consistency and avoid repeated review comments.
- Whenever new ignore rules or terminology replacements are added.

**How to run:**
- Open the `utilities/check_wiki.R` file in RStudio.
- Click the `Source` button (or press `Ctrl + Shift + S`).
- Review the output in the console. If interactive prompts appear, follow them to approve or ignore flagged terms.
- Follow the printed reminders to source `testthat.R` (if utility functions were changed) and commit your updates to GitHub.

## Updating the Checks

The behavior of `check_wiki()` is driven by two files:

1. `utilities/wiki_lint_jobs.R` – Defines the terminology checks to run.
  - To add a new rule, copy an existing block in wiki_lint_jobs.R, update the target, replacement, and ignore_path, and save the file.
  - Create a new ignore file if needed (e.g., .dataset_ignore.txt) to store patterns that should not trigger warnings.

2. `utilities/lint_terminology.R` – Implements the scanning and replacement logic.
  - Only modify this if you need to change how linting works (e.g., how matches are detected).
  - If changes are made here, run `testthat.R` to confirm that the functionality still works correctly.

The tests for these checks are located in `tests/testthat/test-check_wiki.R` and should pass before committing any updates. If you add new terminology rules, update the tests where necessary to reflect the changes.

[Top](#top)
