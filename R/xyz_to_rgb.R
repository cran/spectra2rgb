#' Convert CIE XYZ to sRGB
#'
#' Convert CIE XYZ tristimulus values to 8-bit sRGB colour values
#' and hexadecimal colour codes using the standard D65 sRGB matrix.
#'
#' @param XYZ A data.frame with columns \code{X}, \code{Y}, \code{Z}
#'   (as returned by \code{\link{hs_to_xyz}}), or a numeric matrix
#'   with exactly 3 columns.
#' @param white Reference white point. Defaults to D65
#'   (\code{c(X = 95.047, Y = 100, Z = 108.883)}).
#'   This function uses the standard D65 sRGB conversion matrix.
#'   Chromatic adaptation from other reference whites is not performed.
#'
#' @return A data.frame with integer columns \code{R}, \code{G}, \code{B}
#'   (0-255) and a character column \code{hex}
#'   (e.g. \code{"#654909"}).
#'
#' @export
xyz_to_rgb <- function(
    XYZ,
    white = c(X = 95.047, Y = 100, Z = 108.883)
) {
  
  # ----------------------------------------------------------
  # 1. Convert input to a numeric matrix
  # ----------------------------------------------------------
  
  if (is.data.frame(XYZ)) {
    
    if (!all(c("X", "Y", "Z") %in% names(XYZ))) {
      stop("`XYZ` must contain columns named X, Y, and Z.")
    }
    
    XYZ <- as.matrix(XYZ[, c("X", "Y", "Z"), drop = FALSE])
    
  } else {
    
    XYZ <- as.matrix(XYZ)
    
  }
  
  if (!is.numeric(XYZ)) {
    stop("`XYZ` must contain numeric values.")
  }
  
  if (ncol(XYZ) != 3L) {
    stop("`XYZ` must have exactly 3 columns (X, Y, Z).")
  }
  
  # ----------------------------------------------------------
  # 2. Validate reference white
  # ----------------------------------------------------------
  
  if (
    !is.numeric(white) ||
    is.null(names(white)) ||
    !all(c("X", "Y", "Z") %in% names(white))
  ) {
    stop(
      "`white` must be a named numeric vector ",
      "containing X, Y, and Z."
    )
  }
  
  white <- white[c("X", "Y", "Z")]
  
  if (any(!is.finite(white)) || any(white <= 0)) {
    stop("All components of `white` must be finite and positive.")
  }
  
  # The conversion matrix below is defined for D65 sRGB.
  # Custom reference whites require chromatic adaptation,
  # which is not implemented in this function.
  
  D65_white <- c(
    X = 95.047,
    Y = 100,
    Z = 108.883
  )
  
  if (!isTRUE(all.equal(
    unname(white),
    unname(D65_white),
    tolerance = 1e-6
  ))) {
    stop(
      "Only the standard D65 reference white is supported. ",
      "Chromatic adaptation for other white points ",
      "is not implemented."
    )
  }
  
  # ----------------------------------------------------------
  # 3. Handle non-finite XYZ values
  # ----------------------------------------------------------
  
  XYZ[!is.finite(XYZ)] <- 0
  
  # ----------------------------------------------------------
  # 4. Scale XYZ consistently
  #
  # CIE XYZ values in the conventional Y = 100 scale
  # must be divided by 100 before applying the sRGB matrix.
  #
  # Do NOT divide X, Y, and Z independently by the
  # corresponding reference-white components.
  # ----------------------------------------------------------
  
  XYZ_scaled <- XYZ / 100
  
  # ----------------------------------------------------------
  # 5. Convert XYZ to linear sRGB
  # ----------------------------------------------------------
  
  M <- matrix(
    c(
      3.2404542, -1.5371385, -0.4985314,
      -0.9692660,  1.8760108,  0.0415560,
      0.0556434, -0.2040259,  1.0572252
    ),
    nrow = 3,
    byrow = TRUE
  )
  
  rgb_lin <- XYZ_scaled %*% t(M)
  
  rgb_lin <- matrix(
    as.numeric(rgb_lin),
    nrow = nrow(rgb_lin),
    ncol = 3L
  )
  
  rgb_lin[!is.finite(rgb_lin)] <- 0
  
  # ----------------------------------------------------------
  # 6. Apply sRGB gamma encoding
  # ----------------------------------------------------------
  
  gamma_encode <- function(c) {
    
    c <- pmax(pmin(c, 1), 0)
    
    out <- ifelse(
      c <= 0.0031308,
      12.92 * c,
      1.055 * c^(1 / 2.4) - 0.055
    )
    
    out[!is.finite(out)] <- 0
    
    out
  }
  
  rgb_srgb <- apply(rgb_lin, 2, gamma_encode)
  
  rgb_srgb <- matrix(
    as.numeric(rgb_srgb),
    nrow = nrow(rgb_lin),
    ncol = 3L
  )
  
  # ----------------------------------------------------------
  # 7. Convert to 8-bit RGB
  # ----------------------------------------------------------
  
  rgb_255 <- round(
    pmax(pmin(rgb_srgb * 255, 255), 0)
  )
  
  rgb_255[is.na(rgb_255)] <- 0
  
  colnames(rgb_255) <- c("R", "G", "B")
  
  # ----------------------------------------------------------
  # 8. Generate hexadecimal colour codes
  # ----------------------------------------------------------
  
  out <- as.data.frame(rgb_255)
  
  out$hex <- grDevices::rgb(
    out$R,
    out$G,
    out$B,
    maxColorValue = 255
  )
  
  out
}

