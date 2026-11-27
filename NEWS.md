# spectra2rgb 0.1.2

## Bug fixes

* Corrected XYZ scaling in `xyz_to_rgb()` before conversion
  to linear sRGB, preventing colour casts caused by
  independently normalizing the XYZ components.
* Added regression tests for D65 reference-white conversion,
  RGB output structure, data-frame input, and invalid inputs.
* Clarified that the standard D65 sRGB matrix is used and
  chromatic adaptation from other reference whites is not
  implemented.

# spectra2rgb 0.1.1

* `xyz_to_lab()` now converts CIE XYZ tristimulus values directly to CIELAB
  using the specified reference white, without intermediate sRGB conversion,
  gamut clipping, or 8-bit quantization.

* `spectra_to_rgb_lab()` now calculates CIELAB directly from unquantized
  XYZ values, independently of the sRGB output.

* Updated function documentation and added tests for direct XYZ-to-CIELAB
  conversion, matrix inputs, and coordinate-specific missing-value handling.