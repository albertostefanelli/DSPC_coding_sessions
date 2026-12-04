# Figure for the slide "LLMs: Which word comes next?". Run with Rscript R/slide_20.R or Source it in RStudio.
#
# The probabilities were generated with GPT-2. Each one is the chance that GPT-2
# picks the word as the next token after this text, from the abstract of
# Gerber, Green and Larimer (2008):
#
#   "Substantially higher turnout was observed among those who received mailings
#    promising to publicize their turnout to their household or their"
library(dplyr)
library(ggplot2)

# Find the week folder, whether you run this with Rscript or Source it in RStudio
script <- sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))
if (length(script) == 0 && sys.nframe() > 0) script <- sys.frame(1)$ofile
if (length(script) == 0) script <- rstudioapi::getSourceEditorContext()$path
week_dir <- dirname(dirname(normalizePath(script)))

# GPT-2 next-token probability, in percent
scores <- data.frame(
  word = c("friends", "neighbors", "colleagues", "parents", "voters", "dinosaurs"),
  percent = c(12.16, 2.95, 0.68, 0.47, 0.17, 0.0000028)
) |>
  arrange(percent) |>
  mutate(
    word = factor(word, levels = word),
    label = paste0(vapply(percent, format, character(1),
                          scientific = FALSE, trim = TRUE), "%")
  )

chart <- ggplot(scores, aes(x = percent, y = word)) +
  geom_col(width = 0.6, fill = "#1F6F50") +
  geom_text(aes(label = label), hjust = -0.12, size = 5.2, color = "#172D35") +
  scale_x_continuous(
    labels = function(x) paste0(x, "%"),
    expand = expansion(mult = c(0, 0.17))
  ) +
  labs(x = "Next-token probability", y = NULL) +
  theme_minimal(base_size = 16) +
  theme(
    panel.grid.major.y = element_blank(),
    panel.grid.minor = element_blank(),
    axis.text.y = element_text(color = "#172D35"),
    axis.title.x = element_text(margin = margin(t = 6)),
    plot.margin = margin(4, 14, 4, 4)
  )

ggsave(file.path(week_dir, "figures", "slide_20.png"), chart,
       width = 7, height = 4.2, dpi = 180, bg = "white", device = ragg::agg_png)
