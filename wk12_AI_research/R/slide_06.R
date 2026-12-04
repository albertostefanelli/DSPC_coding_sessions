# For each research stage, estimate the percentage of time saved relative to
# doing the same task without AI: 100 * (without_ai - with_ai) / without_ai.
# Each pair uses the same units and comes from one study. Round only the label.
#
# Idea: Liao et al. (2026), Fig. 15. Scientists estimated that generating ideas
# would take nearly twice as long without AI. Use a 2:1 ratio to illustrate
# that survey estimate (approximately 50% less time); these are not timed hours.
# Data collection: Gartlehner et al. (2025), Fig. 2. Median extraction time
# per study fell from 125 to 84 minutes, including human checking with AI.
# Data cleaning: Borissov et al. (2022), Table 3. Compare 4,200 seconds for
# manual citation deduplication with 54 seconds of automated tool runtime.
# Analysis: Jayawardene & Ewing (2026), Table 5. Add developing and reviewing
# themes within each method: 19 + 14 hours manually versus 1 + 7 with AI.
# Write-up: the same table reports 8 hours manually versus 1 hour with AI.
library(dplyr)
library(ggplot2)

# Find the week folder, whether you run this with Rscript or Source it in RStudio
script <- sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))
if (length(script) == 0 && sys.nframe() > 0) script <- sys.frame(1)$ofile
if (length(script) == 0) script <- rstudioapi::getSourceEditorContext()$path
week_dir <- dirname(dirname(normalizePath(script)))
# Sources:
#   Liao et al., 2026: https://openai.com/index/science-at-the-frontier/
#   Gartlehner et al., 2025: https://pmc.ncbi.nlm.nih.gov/articles/PMC13091441/
#   Borissov et al., 2022: https://doi.org/10.1186/s13643-022-02045-9
#   Jayawardene & Ewing, 2026: https://doi.org/10.1177/14707853251405043
comparisons <- data.frame(
  stage = c("Idea", "Data collection", "Data cleaning", "Analysis", "Write-up"),
  citation = c("Liao et al., 2026", "Gartlehner et al., 2025", "Borissov et al., 2022", "Jayawardene & Ewing, 2026", "Jayawardene & Ewing, 2026"),
  without_ai = c(2, 125, 4200, 33, 8),
  with_ai = c(1, 84, 54, 8, 1),
  approximate = c(TRUE, FALSE, FALSE, FALSE, FALSE)
) |>
  mutate(
    time_saved = 100 * (without_ai - with_ai) / without_ai,
    row_label = sprintf("%s (%s)", stage, citation),
    row_label = factor(row_label, levels = rev(row_label)),
    value_label = paste0(if_else(approximate, "≈", ""), round(time_saved), "%")
  )

ink <- "#172D35"
accent <- "#1F6F50"
chart <- ggplot(comparisons, aes(x = time_saved, y = row_label)) +
  geom_col(width = 0.50, fill = accent) +
  geom_text(aes(label = value_label), hjust = -0.16, size = 5.4,
            color = ink, fontface = "bold") +
  scale_x_continuous(breaks = seq(0, 100, 25), limits = c(0, 113),
                     expand = c(0, 0), labels = function(x) paste0(x, "%")) +
  scale_y_discrete(expand = expansion(add = 0.46)) +
  labs(x = "Reduction in time compared with work without AI", y = NULL) +
  theme_minimal(base_size = 15, base_family = "sans") +
  theme(
    text = element_text(color = ink),
    axis.text.y = element_text(color = ink, size = 13, margin = margin(r = 9)),
    axis.text.x = element_text(color = ink, size = 12),
    axis.title.x = element_text(size = 13, margin = margin(t = 4)),
    panel.grid.minor = element_blank(), panel.grid.major.y = element_blank(),
    panel.grid.major.x = element_line(color = "#DCE4E1", linewidth = .32),
    plot.margin = margin(4, 9, 6, 6)
  )

ggsave(file.path(week_dir, "figures", "slide_06.png"), chart, width = 10.5,
       height = 3.65, dpi = 180, bg = "white", device = ragg::agg_png)
