
# ============================================================
# Regression tests for xyz_to_rgb()
# Package: spectra2rgb
# ============================================================

library(testthat)
library(spectra2rgb)


# ------------------------------------------------------------
# Test 1: D65 reference white must convert to neutral white
# ------------------------------------------------------------

test_that("D65 reference white converts to #FFFFFF", {
  
  D65_XYZ <- matrix(
    c(95.047, 100, 108.883),
    nrow = 1,
    dimnames = list(NULL, c("X", "Y", "Z"))
  )
  
  result <- xyz_to_rgb(D65_XYZ)
  
  expect_equal(result$R, 255)
  expect_equal(result$G, 255)
  expect_equal(result$B, 255)
  
  expect_identical(result$hex, "#FFFFFF")
})


# ------------------------------------------------------------
# Test 2: Output structure and RGB ranges
# ------------------------------------------------------------

test_that("xyz_to_rgb returns valid RGB values and hex codes", {
  
  test_XYZ <- matrix(
    c(
      95.047, 100, 108.883,
      50,     50,  50,
      20,     30,  40
    ),
    ncol = 3,
    byrow = TRUE,
    dimnames = list(NULL, c("X", "Y", "Z"))
  )
  
  result <- xyz_to_rgb(test_XYZ)
  
  expect_equal(nrow(result), nrow(test_XYZ))
  
  expect_named(
    result,
    c("R", "G", "B", "hex")
  )
  
  expect_true(all(result$R >= 0 & result$R <= 255))
  expect_true(all(result$G >= 0 & result$G <= 255))
  expect_true(all(result$B >= 0 & result$B <= 255))
  
  expect_true(
    all(grepl("^#[0-9A-F]{6}$", result$hex))
  )
})


# ------------------------------------------------------------
# Test 3: XYZ data frames must be accepted
# ------------------------------------------------------------

test_that("xyz_to_rgb accepts XYZ data frames", {
  
  test_XYZ <- data.frame(
    X = c(95.047, 50),
    Y = c(100, 50),
    Z = c(108.883, 50)
  )
  
  result <- xyz_to_rgb(test_XYZ)
  
  expect_equal(nrow(result), 2L)
  expect_identical(result$hex[1], "#FFFFFF")
})


# ------------------------------------------------------------
# Test 4: Invalid XYZ dimensions must produce an error
# ------------------------------------------------------------

test_that("xyz_to_rgb rejects invalid XYZ dimensions", {
  
  test_XYZ <- matrix(
    c(10, 20),
    nrow = 1
  )
  
  expect_error(
    xyz_to_rgb(test_XYZ),
    "exactly 3 columns"
  )
})


# ------------------------------------------------------------
# Test 5: Non-D65 reference whites must be rejected
# ------------------------------------------------------------

test_that("xyz_to_rgb rejects unsupported reference whites", {
  
  test_XYZ <- matrix(
    c(95.047, 100, 108.883),
    nrow = 1,
    dimnames = list(NULL, c("X", "Y", "Z"))
  )
  
  custom_white <- c(
    X = 96.422,
    Y = 100,
    Z = 82.521
  )
  
  expect_error(
    xyz_to_rgb(test_XYZ, white = custom_white),
    "Only the standard D65 reference white is supported"
  )
})
