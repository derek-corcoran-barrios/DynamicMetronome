# functions.R — foundational blocks for a metronome package
# Goal: simple testable functions (no Shiny yet)

library(tuneR)

# --- 1. Click sound generators ---
#' Click sound generators
#'
#' A family of functions that generate short audio transients ("clicks") with
#' different timbres. These clicks are used as building blocks for metronome
#' tracks. Each click type produces a numeric vector of audio samples at a given
#' sample rate.
#'
#' @section Functions:
#' * `click_sine()` - decaying sine wave beep at a given frequency.
#' * `click_noise()` - broadband noise burst.
#' * `click_snare()` - smoothed noise burst (snare-like).
#' * `click_woodblock()` - pitched percussive tick (woodblock-like).
#' * `click_cymbal()` - high-passed noise burst (cymbal-like).
#'
#' @param duration_ms Duration of the click in milliseconds.
#' @param freq Frequency of the sine wave (for `click_sine()`) in Hz.
#' @param gain Amplitude scaling factor between 0 and 1.
#' @param sr Sampling rate in Hz. Default 44100.
#' @param half_life_ms Half-life of exponential decay envelope in ms (where applicable).
#'
#' @return Numeric vector of audio samples in [-1, 1]. Length is roughly `sr * duration_ms / 1000`.
#'
#' @examples
#' # Generate a 40 ms sine click at 1000 Hz
#' sine <- click_sine(duration_ms = 40, freq = 1000)
#'
#' # Generate a snare-like click
#' sn <- click_snare(duration_ms = 80)
#'
#' # Generate a cymbal-like click
#' cym <- click_cymbal(duration_ms = 120)
#'
#' @importFrom stats filter rnorm
#' @name click_sounds
NULL

#' @rdname click_sounds
#' @export
click_sine <- function(duration_ms = 40, freq = 1000, gain = 0.8, sr = 44100, half_life_ms = 12) {
  n <- as.integer(sr * duration_ms / 1000)
  t <- (0:(n-1)) / sr
  env <- if (half_life_ms > 0) gain * (0.5 ^ ((t*1000)/half_life_ms)) else rep(gain, n)
  samp <- sin(2*pi*freq*t) * env
  as.numeric(samp)
}

#' @rdname click_sounds
#' @export
click_noise <- function(duration_ms = 60, gain = 0.8, sr = 44100, half_life_ms = 30) {
  n <- as.integer(sr * duration_ms / 1000)
  samp <- rnorm(n)
  samp <- samp / max(abs(samp))
  t <- (0:(n-1)) / sr
  env <- if (half_life_ms > 0) gain * (0.5 ^ ((t*1000)/half_life_ms)) else rep(gain, n)
  samp * env
}

#' @rdname click_sounds
#' @export
click_snare <- function(duration_ms = 80, gain = 0.7, sr = 44100, half_life_ms = 50) {
  n <- as.integer(sr * duration_ms / 1000)
  samp <- rnorm(n)
  samp <- stats::filter(samp, rep(1/20,20))
  samp[is.na(samp)] <- 0
  samp <- samp / max(abs(samp))
  t <- (0:(n-1)) / sr
  env <- gain * (0.5 ^ ((t*1000)/half_life_ms))
  samp * env
}

#' @rdname click_sounds
#' @export
click_woodblock <- function(duration_ms = 50, gain = 0.8, sr = 44100) {
  n <- as.integer(sr * duration_ms / 1000)
  t <- (0:(n-1)) / sr
  env <- gain * (0.5 ^ ((t*1000)/8))
  s1 <- sin(2*pi*1000*t)
  s2 <- 0.5*sin(2*pi*2000*t)
  (s1 + s2) * env
}

#' @rdname click_sounds
#' @export
click_cymbal <- function(duration_ms = 120, gain = 0.9, sr = 44100, half_life_ms = 80) {
  n <- as.integer(sr * duration_ms / 1000)
  samp <- rnorm(n)
  samp <- samp / max(abs(samp))
  ma <- stats::filter(samp, rep(1/100,100), sides = 1)
  ma[is.na(ma)] <- 0
  bright <- samp - ma
  t <- (0:(n-1)) / sr
  env <- gain * (0.5 ^ ((t*1000)/half_life_ms))
  bright * env
}

# --- 2. Click factory for convenience ---
#' Click factory
#'
#' Convenience wrapper that generates a click of a specified type by delegating
#' to one of the click generator functions.
#'
#' @inheritParams click_sounds
#' @param type Character string, one of `"sine"`, `"noise"`, `"snare"`,
#'   `"woodblock"`, or `"cymbal"`.
#' @param ... Additional arguments passed to the underlying click generator.
#'
#' @return Numeric vector of audio samples.
#'
#' @examples
#' # Generate a snare click via the factory
#' make_click("snare", duration_ms = 80, gain = 0.7)
#'
#' @export
make_click <- function(type = c("sine","noise","snare","woodblock","cymbal"), ...) {
  type <- match.arg(type)
  switch(type,
         sine      = click_sine(...),
         noise     = click_noise(...),
         snare     = click_snare(...),
         woodblock = click_woodblock(...),
         cymbal    = click_cymbal(...)
  )
}
