testthat::test_that("published target registry is internally valid", {
  x <- read.csv("config/targets.csv")
  testthat::expect_true(all(c("exhibit","model","term","published_estimate","tolerance") %in% names(x)))
  testthat::expect_true(all(x$tolerance > 0))
  testthat::expect_false(anyDuplicated(x[c("exhibit","model","term")]) > 0)
})

testthat::test_that("generated core estimates pass structural checks", {
  testthat::skip_if_not(file.exists("output/tables/core_estimates.csv"))
  x <- read.csv("output/tables/core_estimates.csv")
  testthat::expect_true(all(is.finite(x$estimate)))
  testthat::expect_true(all(x$std_error > 0))
  testthat::expect_true(all(x$n > 1000))
})

