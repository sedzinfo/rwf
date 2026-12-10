##########################################################################################
# ANGLE RADIANS TO DEGREES
##########################################################################################
#' @title Convert radians to degrees
#' @description Converts angles from radians to degrees.
#' @param radians radians
#' @return angles in degrees
#' @keywords correlation
#' @export
#' @examples
#' rad2deg(pi)
rad2deg <- function(radians) {
  (radians * 180) / (pi)
}
##########################################################################################
# ANGLE DEGREES TO RADIANS
##########################################################################################
#' @title Convert degrees to radians
#' @description Converts angles from degrees to radians.
#' @param degrees degrees
#' @return angles in radians
#' @keywords correlation
#' @export
#' @examples
#' deg2rad(180)
deg2rad <- function(degrees) {
  (degrees * pi) / (180)
}
