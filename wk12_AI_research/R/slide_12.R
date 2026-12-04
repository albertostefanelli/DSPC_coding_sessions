# Run with Rscript R/slide_12.R from the week 12 folder, or Source it in RStudio.
# Data values are copied at published precision from these FRED tables:
# https://fred.stlouisfed.org/data/RPSGENAIUSAGESHAREALL
# https://fred.stlouisfed.org/data/RPSGENAIUSAGESHARELWALL
# https://fred.stlouisfed.org/data/RPSGENAIUSAGESHAREEDLWALL
library(dplyr)
library(ggplot2)

# Find the week folder, whether you run this with Rscript or Source it in RStudio
script_file <- sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))
if (length(script_file) == 0 && sys.nframe() > 0) script_file <- sys.frame(1)$ofile
if (length(script_file) == 0) script_file <- rstudioapi::getSourceEditorContext()$path
week_dir <- dirname(dirname(normalizePath(script_file)))
output_dir <- file.path(week_dir, "figures")
dir.create(output_dir, showWarnings = FALSE)

quarters <- c("2024-07-01", "2024-10-01", "2025-01-01", "2025-04-01", "2025-07-01", "2025-10-01", "2026-01-01", "2026-04-01", "2026-07-01")
usage <- data.frame(
  date = rep(quarters, 3),
  series_id = rep(c("RPSGENAIUSAGESHAREALL", "RPSGENAIUSAGESHARELWALL", "RPSGENAIUSAGESHAREEDLWALL"), each = 9),
  percent = c(
    # Any use
    44.6192034604, 46.3369490715, 47.9755528473, 51.8648873699, 54.5391471974,
    56.0070904978, 57.5648163050, 61.7802431014, 60.8064849529,
    # Past week
    36.0586361958, 38.1992366888, 40.3790382262, 44.0165878087, 46.8473564601,
    47.8035787450, 50.4332987200, 54.2087424858, 53.8434223670,
    # Daily
    12.0527496590, 8.9225703015, 10.9772794332, 12.2765099366, 13.8482604507,
    13.2468337360, 13.8923386305, 15.4386318268, 14.3805907637
  )
) |>
  mutate(
    date = as.Date(date),
    frequency = recode(series_id,
      RPSGENAIUSAGESHAREALL = "Any use",
      RPSGENAIUSAGESHARELWALL = "Past week",
      RPSGENAIUSAGESHAREEDLWALL = "Daily"
    )
  ) |>
  arrange(frequency, date)

endpoints <- usage |>
  filter(date == max(date)) |>
  mutate(label = paste0(frequency, " ", round(percent), "%"))

quarter_dates <- sort(unique(usage$date))
quarter_numbers <- (as.integer(format(quarter_dates, "%m")) - 1) %/% 3 + 1
quarter_labels <- paste0("Q", quarter_numbers, "\n", format(quarter_dates, "%Y"))
ink <- "#172D35"
line_colors <- c("Any use" = ink, "Past week" = "#087E87", "Daily" = "#946137")

chart <- ggplot(usage, aes(date, percent, color = frequency)) +
  geom_line(linewidth = 0.95) +
  geom_point(size = 1.9) +
  geom_text(data = endpoints, aes(label = label), hjust = 0, nudge_x = 13,
            size = 5.3, fontface = "bold") +
  scale_color_manual(values = line_colors, guide = "none") +
  scale_x_date(
    breaks = quarter_dates, labels = quarter_labels,
    limits = c(min(quarter_dates) - 8, max(quarter_dates) + 185),
    expand = c(0, 0)
  ) +
  scale_y_continuous(
    breaks = seq(0, 70, 10), limits = c(0, 70),
    labels = function(x) paste0(x, "%"), expand = c(0, 0)
  ) +
  labs(x = "Quarter", y = "U.S. adults ages 18–64 (%)") +
  theme_minimal(base_size = 16, base_family = "sans") +
  theme(
    text = element_text(color = ink),
    axis.text = element_text(color = ink, size = 13),
    axis.title = element_text(size = 15),
    axis.title.x = element_text(margin = margin(t = 5)),
    axis.title.y = element_text(margin = margin(r = 12)),
    panel.grid.minor = element_blank(),
    panel.grid.major.x = element_blank(),
    panel.grid.major.y = element_line(color = "#DFE6E6", linewidth = 0.35),
    plot.margin = margin(12, 16, 8, 16)
  )

ggsave(file.path(output_dir, "slide_12.png"), chart, width = 10, height = 4.4,
       dpi = 160, bg = "white", device = ragg::agg_png)
