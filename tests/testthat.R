# -------------------------------------------------------------------
# testthat.R
#
# WHAT THIS FILE DOES:
#   - Runs all testthat tests located in the tests/testthat/ directory.
#   - Uses testthat’s built-in test runner to execute every test file 
#     that starts with `test-` and reports the results.
#
# WHY THIS FILE EXISTS:
#   - In non-package projects, testthat does not automatically load 
#     functions or run tests. This file serves as a single entry point 
#     to execute the entire test suite.
#   - It keeps the workflow consistent: no need to manually open and 
#     run each individual test file.
#
# HOW TO USE:
#   - Open this file in RStudio.
#   - Click the "Source" button (or press Ctrl+Shift+S) to run all tests.
#   - The test results will be displayed in the console using the 
#     `summary` reporter.
#
# NOTES:
#   - This script does NOT source function files. Each `test-*.R` file 
#     is responsible for sourcing the functions it tests.
#   - To run a single test interactively, just open the test file and 
#     click "Source" there.
# -------------------------------------------------------------------

library(testthat)

message("✅ Running all tests in tests/testthat/ ...")
test_dir("tests/testthat", reporter = "summary")
message("🎯 Test run complete.")

