# Load packages -----------------------------------------------------------

library(tidyverse)
library(readxl)

# Read data ---------------------------------------------------------------
# Run from the project root.
data <- "data"
figs <- "figs"

# 2014-2015 were typed by hand into raw_iml.xlsx. 2016-2022 come from the
# anuario PDFs and 2023 from the monthly boletines, both read by
# script/00_extract_anuarios.R.
iml_xlsx <- read_excel(file.path(data, "raw", "raw_iml.xlsx")) %>%
  janitor::clean_names() %>%
  filter(year <= 2015) %>%
  rename(circunscripcion = 2) %>%
  mutate(circunscripcion = str_remove_all(circunscripcion, "[[:digit:].]") %>% str_squish()) %>%
  select(-total) %>%
  pivot_longer(-c(year, circunscripcion), names_to = "tipologia", values_to = "casos") %>%
  mutate(
    tipologia = str_replace_all(tipologia, "_", " "),
    # The 2014 anuario leaves a cell blank where the service did not exist:
    # 11 delegations had no psychology service (Cuadro 31), and Tipitapa,
    # Ciudad Sandino and San Rafael del Sur send autopsies to Managua (Cuadro 2).
    casos = replace_na(casos, 0)
  )

iml_pdf <- read_csv(file.path(data, "raw", "raw_iml_anuarios.csv"), show_col_types = FALSE) %>%
  select(-total) %>%
  pivot_longer(-c(year, circunscripcion), names_to = "tipologia", values_to = "casos")

# No anuario exists for 2023, so the year is the sum of the monthly boletines.
# The anuario revises the boletines: for 2022 the summed boletines match the
# anuario in 113 of 140 cells and differ by at most 27 cases nationally.
iml_boletines <- read_csv(file.path(data, "raw", "raw_iml_boletines.csv"), show_col_types = FALSE) %>%
  select(-total, -month) %>%
  pivot_longer(-c(year, circunscripcion), names_to = "tipologia", values_to = "casos") %>%
  group_by(year, circunscripcion, tipologia) %>%
  summarise(casos = sum(casos), .groups = "drop")

crosswalk <- read_csv(file.path(data, "raw", "crosswalk_delegaciones.csv"), show_col_types = FALSE) %>%
  select(-fuente_departamento)

# Bilwi and Puerto Cabezas are the same delegation under two names.
iml <- bind_rows(
  anuario = bind_rows(iml_xlsx, iml_pdf),
  boletines = iml_boletines,
  .id = "fuente"
) %>%
  mutate(circunscripcion = recode(circunscripcion, Bilwi = "Puerto Cabezas")) %>%
  left_join(crosswalk, by = "circunscripcion") %>%
  relocate(fuente, .after = casos) %>%
  relocate(departamento, region_iml, .after = circunscripcion) %>%
  arrange(year, circunscripcion, match(tipologia, unique(iml_pdf$tipologia)))

stopifnot("delegation missing from crosswalk" = !anyNA(iml$departamento))

# Delegations split and merge over time; departments do not.
iml_departamento <- iml %>%
  group_by(year, departamento, tipologia, fuente) %>%
  summarise(casos = sum(casos), .groups = "drop")

# Save data ---------------------------------------------------------------

iml %>%
  write_csv(file.path(data, "iml.csv"))

iml %>%
  write_rds(file.path(data, "iml.rds"))

iml_departamento %>%
  write_csv(file.path(data, "iml_departamento.csv"))

iml_departamento %>%
  write_rds(file.path(data, "iml_departamento.rds"))
