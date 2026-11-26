
# packages ----------------------------------------------------------------
Sys.setlocale("LC_TIME", "Spanish_Spain.1252")

library(lubridate)
library(zoo)
library(hrbrthemes)
library(scales)
library(ggtext)

# Read data ---------------------------------------------------------------

iml_departamento <- read_rds(file.path(data, "iml_departamento.rds")) %>%
  group_by(year, departamento) %>%
  summarize(total = sum(casos), anuario = all(fuente == "anuario"), .groups = "drop")

# Plot --------------------------------------------------------------------

iml_departamento %>%
  ggplot(aes(x = year, y = total, color = departamento)) +
  geom_line(data = filter(iml_departamento, anuario), linewidth = 1.2) +
  geom_line(data = filter(iml_departamento, year >= 2022), linewidth = 1.2, linetype = "dashed") +
  facet_wrap(~departamento, scales = "free_y") +
  scale_x_continuous(breaks = seq(2014, 2023, 3)) +
  scale_y_continuous(label = comma) + 
  labs(
    title = "Total número de peritajes por departamento en Nicaragua", 
    subtitle = "Periodo: 2014-2023. La línea punteada marca 2023, suma provisional de los boletines mensuales.",
    y = "Peritajes", 
    x = NULL,
    caption = "Data: Instituto de Medicina Legal | Plot: @rrmaximiliano"
  ) + 
  theme_ipsum_rc() + 
  theme(
    legend.position  = "none",
    panel.background = element_rect(color = "black", fill = "white"),
    panel.grid.minor = element_blank(),
    panel.grid.major = element_blank(),
    axis.title.y = element_text(size = 12),
    plot.caption = element_text(size = 12)
  ) 

ggsave(file.path(figs, "peritajes.png"),
       dpi = 320, height = 12, width = 16, scale = 0.8)

