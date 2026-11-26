# Extract "Peritación Médico Legal por Circunscripciones" from the IML
# anuarios (2016-2022) and the monthly boletines (2023, which has no anuario).
# Both share one layout: five typologies, total, percent.
# Requires poppler's `pdftotext` on the PATH.
# Run from the project root.

library(tidyverse)

raw <- file.path("data", "raw")

# The IML site (poderjudicial.gob.ni) is offline; these are Wayback snapshots.
wayback <- "http://web.archive.org/web/{ts}id_/https://www.poderjudicial.gob.ni/pjupload/iml/pdf/{file}"

anuarios <- tibble(year = 2016:2022, path = str_glue("anuarios/Anuario_{year}.pdf")) %>%
  left_join(tribble(
    ~year, ~ts,              ~file,
    2016,  "20220127095757", "Anuario_2016.pdf",
    2017,  "20220126164010", "Anuario_2017.pdf",
    2018,  "20220121073442", "Anuario_2018.pdf",
    2019,  "20220121072435", "Anuario_2019.pdf",
    2020,  "20220121073350", "Anuario_2020.pdf",
    2021,  "20250117072535", "ANUARIO2021b.pdf",
    2022,  "20240711171104", "anuario_2022.pdf"
  ), by = "year")

boletines <- tribble(
  ~month, ~ts,              ~file,
  1,      "20240225225508", "boletin_enero_2023.pdf",
  2,      "20240225222431", "boletin_febrero_2023.pdf",
  3,      "20231203035518", "boletin_marzo_2023.pdf",
  4,      "20240406034605", "boletin_abril_2023.pdf",
  5,      "20240227070441", "boletin_mayo_2023(1).pdf",
  6,      "20240720030828", "boletin_junio_2023.pdf",
  7,      "20240225212223", "boletin_julio_2023.pdf",
  8,      "20240719225940", "boletin_agosto_2023.pdf",
  9,      "20241015220659", "boletin_septiembre_2023.pdf",
  10,     "20240923213535", "boletin_octubre_2023.pdf",
  11,     "20250415021853", "boletin_noviembre_2023.pdf",
  12,     "20241202180528", "boletin_diciembre_2023.pdf"
) %>%
  mutate(year = 2023, path = sprintf("boletines/boletin_%d_%02d.pdf", year, month))

walk(c("anuarios", "boletines"), dir.create, showWarnings = FALSE)
bind_rows(anuarios, boletines) %>%
  filter(!is.na(file), !file.exists(path)) %>%
  pwalk(function(path, ts, file, ...) {
    # Download to a temp file so a failed download never leaves a partial PDF.
    # The Internet Archive throttles bursts, so wait longer after each failure.
    tmp <- tempfile(fileext = ".pdf")
    for (attempt in 1:5) {
      ok <- tryCatch(download.file(str_glue(wayback), tmp, mode = "wb") == 0, error = function(e) FALSE)
      if (ok) break
      if (attempt == 5) stop("could not download ", file)
      Sys.sleep(30 * attempt)
    }
    file.copy(tmp, path)
  })

tipologias <- c(
  "lesiones fisicas", "lesiones psiquicas", "violencia dentro de la familia",
  "violencia sexual", "peritacion tanatologica"
)
regions <- c("Occidental", "Oriental", "Central", "Norte", "Sur", "Las Segovias", "Caribe Norte", "Caribe Sur")

to_int <- function(x) as.integer(str_remove_all(x, "[.,]"))

extract_table <- function(path) {
  lines <- system2("pdftotext", c("-layout", shQuote(path), "-"), stdout = TRUE)
  # The first title hit can be the table of contents, so anchor on the first
  # national-total row after it and take the nearest title above that row.
  titles <- str_which(lines, "por Circunscripciones")
  ends   <- str_which(lines, "^\\s*NICARAGUA\\s+\\d")
  end    <- ends[ends > titles[1]][1]
  block  <- lines[max(titles[titles < end]):end]

  rows <- str_match(block, "^\\s*(?:\\d+\\.\\s*)?(\\D+?)\\s+((?:[\\d.,]+\\s+){5}[\\d.,]+)")
  rows <- rows[!is.na(rows[, 1]), , drop = FALSE]
  name <- str_squish(rows[, 2])
  # Region subtotals sit in the same table. Managua is both a region and a
  # delegation, and the region row comes first.
  subtotal <- name %in% c(regions, "NICARAGUA") | seq_along(name) == match("Managua", name)

  values <- str_split(str_squish(rows[!subtotal, 3]), " ", simplify = TRUE)
  out <- tibble(circunscripcion = name[!subtotal])
  out[c(tipologias, "total")] <- map(seq_len(6), ~ to_int(values[, .x]))

  national <- str_extract_all(block[length(block)], "[\\d.,]+")[[1]] %>% to_int() %>% head(5)
  stopifnot(
    "row totals" = all(rowSums(out[tipologias]) == out$total),
    "national totals" = all(colSums(out[tipologias]) == national)
  )
  out
}

anuarios %>%
  mutate(table = map(path, extract_table)) %>%
  select(year, table) %>%
  unnest(table) %>%
  write_csv(file.path(raw, "raw_iml_anuarios.csv"))

boletines %>%
  mutate(table = map(path, extract_table)) %>%
  select(year, month, table) %>%
  unnest(table) %>%
  write_csv(file.path(raw, "raw_iml_boletines.csv"))
