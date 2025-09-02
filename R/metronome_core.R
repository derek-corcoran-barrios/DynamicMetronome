# functions.R — foundational blocks for a metronome package
# Goal: simple testable functions (no Shiny yet)

library(tuneR)

# --- 1. Single click sounds ---
click_sine <- function(duration_ms = 40, freq = 1000, gain = 0.8, sr = 44100, half_life_ms = 12) {
  n <- as.integer(sr * duration_ms / 1000)
  t <- (0:(n-1)) / sr
  env <- if (half_life_ms > 0) gain * (0.5 ^ ((t*1000)/half_life_ms)) else rep(gain, n)
  samp <- sin(2*pi*freq*t) * env
  as.numeric(samp)
}

click_noise <- function(duration_ms = 60, gain = 0.8, sr = 44100, half_life_ms = 30) {
  n <- as.integer(sr * duration_ms / 1000)
  samp <- rnorm(n)
  samp <- samp / max(abs(samp))
  t <- (0:(n-1)) / sr
  env <- if (half_life_ms > 0) gain * (0.5 ^ ((t*1000)/half_life_ms)) else rep(gain, n)
  samp * env
}

click_snare <- function(duration_ms = 80, gain = 0.7, sr = 44100, half_life_ms = 50) {
  n <- as.integer(sr * duration_ms / 1000)
  samp <- rnorm(n)
  # crude smoothing
  samp <- stats::filter(samp, rep(1/20,20))
  samp[is.na(samp)] <- 0
  samp <- samp / max(abs(samp))
  t <- (0:(n-1)) / sr
  env <- gain * (0.5 ^ ((t*1000)/half_life_ms))
  samp * env
}

click_woodblock <- function(duration_ms = 50, gain = 0.8, sr = 44100) {
  n <- as.integer(sr * duration_ms / 1000)
  t <- (0:(n-1)) / sr
  env <- gain * (0.5 ^ ((t*1000)/8))
  s1 <- sin(2*pi*1000*t)
  s2 <- 0.5*sin(2*pi*2000*t)
  (s1 + s2) * env
}

click_cymbal <- function(duration_ms = 120, gain = 0.9, sr = 44100, half_life_ms = 80) {
  n <- as.integer(sr * duration_ms / 1000)
  samp <- rnorm(n)
  samp <- samp / max(abs(samp))
  # high-pass effect: subtract moving average
  ma <- stats::filter(samp, rep(1/100,100), sides = 1)
  ma[is.na(ma)] <- 0
  bright <- samp - ma
  t <- (0:(n-1)) / sr
  env <- gain * (0.5 ^ ((t*1000)/half_life_ms))
  bright * env
}

# --- 2. Click factory for convenience ---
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

# --- 3. Combine into one bar ---
make_bar <- function(bpm = 120, beats_per_bar = 4, sr = 44100,
                     accent_fun = function(...) make_click("cymbal", ...),
                     normal_fun = function(...) make_click("snare", ...)) {
  beat_sec <- 60 / bpm
  beat_samps <- as.integer(round(beat_sec * sr))

  accent <- accent_fun()
  normal <- normal_fun()
  click_len <- length(accent)

  out <- numeric(0)
  for (i in 1:beats_per_bar) {
    click <- if (i == 1) accent else normal
    silence_len <- max(0, beat_samps - click_len)
    out <- c(out, click, rep(0, silence_len))
  }
  out
}

# --- 4. Save bar to WAV for testing ---
save_bar <- function(samples, sr = 44100, path = "bar.wav") {
  pcm <- Wave(left = samples, samp.rate = sr, bit = 16)
  writeWave(pcm, filename = path)
  normalizePath(path, mustWork = FALSE)
}

# --- 5. Tempo helpers ---
shape_t <- function(t, curve = c("linear","ease_in","ease_out"), k=3) {
  curve <- match.arg(curve)
  t <- pmin(pmax(t,0),1)
  switch(curve,
         linear = t,
         ease_in = t^k,
         ease_out = 1 - (1-t)^k
  )
}

build_tempo <- function(start_bpm, end_bpm, num_bars, beats_per_bar,
                        mode = c("per_bar","per_beat"), curve = "linear", k=3) {
  mode <- match.arg(mode)
  if (mode == "per_bar") {
    frac <- if (num_bars<=1) 0 else (0:(num_bars-1))/(num_bars-1)
    frac <- shape_t(frac, curve, k)
    bpm_bar <- start_bpm + (end_bpm-start_bpm)*frac
    rep(bpm_bar, each=beats_per_bar)
  } else {
    total_beats <- num_bars*beats_per_bar
    frac <- if (total_beats<=1) 0 else (0:(total_beats-1))/(total_beats-1)
    frac <- shape_t(frac, curve, k)
    start_bpm + (end_bpm-start_bpm)*frac
  }
}

# --- 6. Render a full track ---
render_track <- function(bpm_vec, beats_per_bar=4, sr=44100,
                         accent_click, normal_click) {
  click_len <- length(accent_click)
  out <- numeric(0)
  for (i in seq_along(bpm_vec)) {
    bpm <- bpm_vec[i]
    beat_sec <- 60/bpm
    beat_samps <- as.integer(round(beat_sec*sr))
    is_accent <- ((i-1) %% beats_per_bar) == 0
    click <- if (is_accent) accent_click else normal_click
    silence_len <- max(0, beat_samps - click_len)
    out <- c(out, click, rep(0, silence_len))
  }
  out
}

# --- 7. High-level: make_metronome ---
make_metronome <- function(start_bpm=100, end_bpm=160, num_bars=60, beats_per_bar=4,
                           mode=c("per_bar","per_beat"), curve=c("linear","ease_in","ease_out"), k=3,
                           accent_type="cymbal", normal_type="snare", accent_ms=80, normal_ms=40,
                           sr=44100) {
  mode <- match.arg(mode)
  curve <- match.arg(curve)
  accent_click <- make_click(accent_type, duration_ms=accent_ms, gain=0.9, sr=sr)
  normal_click <- make_click(normal_type, duration_ms=normal_ms, gain=0.6, sr=sr)
  bpm_vec <- build_tempo(start_bpm,end_bpm,num_bars,beats_per_bar,mode,curve,k)
  samples <- render_track(bpm_vec, beats_per_bar, sr, accent_click, normal_click)
  list(samples=samples, bpm_vec=bpm_vec)
}

# --- 8. Examples ---
# accent <- make_click("cymbal", duration_ms = 80, gain = 0.9)
# normal <- make_click("snare",  duration_ms = 40, gain = 0.6)
# bar120 <- make_bar(bpm = 120, beats_per_bar = 4,
#                    accent_fun = function(...) accent,
#                    normal_fun = function(...) normal)
# save_bar(bar120, path = "bar120.wav")

# m1 <- make_metronome(start_bpm=100, end_bpm=160, num_bars=60)
# save_bar(m1$samples, path = "metronome.wav")
