
<!-- README.md is generated from README.Rmd. Please edit that file -->

# `{DynamicMetronome}`

<!-- badges: start -->

<!-- badges: end -->

## Installation

You can install the development version of `{DynamicMetronome}` like so:

``` r
# FILL THIS IN! HOW CAN PEOPLE INSTALL YOUR DEV PACKAGE?
```

## Run

You can launch the application by running:

``` r
DynamicMetronome::run_app()
```

## About

You are reading the doc about version : 0.0.0.9000

This README has been compiled on the

``` r
Sys.time()
#> [1] "2025-09-02 11:57:43 CEST"
```

Here are the tests results and package coverage:

``` r
devtools::check(quiet = TRUE)
#> ────────────────────────────────────────────────────────────────────────────────
#> ℹ Installed roxygen2 version (7.3.1) doesn't match required version (7.1.1)
#> ✖ check() will not re-document this package
#> ────────────────────────────────────────────────────────────────────────────────
#> ── R CMD check results ──────────────────────── DynamicMetronome 0.0.0.9000 ────
#> Duration: 2.9s
#> 
#> ❯ checking whether package ‘DynamicMetronome’ can be installed ... ERROR
#>   See below...
#> 
#> ── Install failure ─────────────────────────────────────────────────────────────
#> 
#> * installing *source* package ‘DynamicMetronome’ ...
#> ** this is package ‘DynamicMetronome’ version ‘0.0.0.9000’
#> ** using staged installation
#> ** R
#> ** inst
#> ** byte-compile and prepare package for lazy loading
#> Error in library(tuneR) : there is no package called ‘tuneR’
#> Error: unable to load R code in package ‘DynamicMetronome’
#> Execution halted
#> ERROR: lazy loading failed for package ‘DynamicMetronome’
#> * removing ‘/tmp/RtmptMYpMO/DynamicMetronome.Rcheck/DynamicMetronome’
#> 
#> 1 error ✖ | 0 warnings ✔ | 0 notes ✔
#> Error: R CMD check found ERRORs
```

``` r
covr::package_coverage()
#> Error in loadNamespace(x): there is no package called 'covr'
```
