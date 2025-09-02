# Building a Prod-Ready, Robust Shiny Application.
#
# README: each step of the dev files is optional, and you don't have to
# fill every dev scripts before getting started.
# 01_start.R should be filled at start.
# 02_dev.R should be used to keep track of your development during the project.
# 03_deploy.R should be used once you need to deploy your app.
#
########################################
#### CURRENT FILE: ON START SCRIPT #####
########################################

## Fill the DESCRIPTION ----
## Add meta data about your application and set some default {golem} options
##
## /!\ Note: if you want to change the name of your app during development,
## either re-run this function, call golem::set_golem_name(), or don't forget
## to change the name in the app_sys() function in app_config.R /!\
##
golem::fill_desc(
  pkg_name = "DynamicMetronome",  # package name (lowercase recommended, no underscores or dots)
  pkg_title = "Dynamic Metronome for Tempo Ramps and Click Tracks",  # Title Case, no period
  pkg_description = paste(
    "Tools and a Shiny interface to generate metronome click tracks with",
    "custom tempo ramps (accelerando/ritardando), per-bar or per-beat curves,",
    "and flexible time signatures. Includes multiple click timbres (sine,",
    "woodblock, snare, cymbal), exports WAV click tracks and CSV tempo maps,",
    "and provides a golem-based structure for a robust, production-ready app."
  ),
  authors = person(
    given  = "Derek",
    family = "Corcoran",
    email  = "derek.corcoran.barrios@gmail.com",
    role   = c("aut", "cre")
  ),
  repo_url = "https://github.com/derek-corcoran-barrios/DynamicMetronome",              # optional GitHub URL, e.g. "https://github.com/derek-corcoran-barrios/DynamicMetronome"
  pkg_version = "0.0.0.9000",   # dev version
  set_options = TRUE
)

## Install the required dev dependencies ----
golem::install_dev_deps()

## Create Common Files ----
## See ?usethis for more information
usethis::use_mit_license("Derek Corcoran")   # license holder name
golem::use_readme_rmd(open = FALSE)
devtools::build_readme()
usethis::use_code_of_conduct(contact = "Derek Corcoran")
usethis::use_lifecycle_badge("Experimental")
usethis::use_news_md(open = FALSE)

## Init Testing Infrastructure ----
golem::use_recommended_tests()

## Favicon ----
golem::use_favicon()            # path = "path/to/ico"
# golem::remove_favicon()       # Uncomment to remove the default favicon

## Add helper functions ----
golem::use_utils_ui(with_test = TRUE)
golem::use_utils_server(with_test = TRUE)

## Use git ----
usethis::use_git()
usethis::use_github()           # Sets the remote associated with 'origin' to GitHub

# You're now set! ----
rstudioapi::navigateToFile("dev/02_dev.R")
