# Figures for the two harness slides in ai_for_political_campaigns.Rmd.
#   figures/harness_loop.png        "What the harness does"
#   figures/agent_trace_{1,2,3}.png "One request, step by step" (three clicks)
# Run with Rscript R/harness_figures.R from the week 12 folder, or Source it in RStudio.
# The trace data are typed into this script.
#
# Both figures are drawn at the size they appear on the slide (5.5 inches
# wide), so the font sizes below are the sizes the audience sees.
library(dplyr)
library(ggplot2)
library(ggforce)

# Find the week folder, whether you run this with Rscript or Source it in RStudio
script <- sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))
if (length(script) == 0 && sys.nframe() > 0) script <- sys.frame(1)$ofile
if (length(script) == 0) script <- rstudioapi::getSourceEditorContext()$path
week_dir <- dirname(dirname(normalizePath(script)))

ink <- "#172D35"
accent <- "#1F6F50"
muted <- "#5B6F75"
pale_accent <- "#E4EFEA"
pale_grey <- "#F0F2F2"
rule <- "#C9D6D8"
leader <- "#9AAEB2"
mono <- if ("Menlo" %in% systemfonts::system_fonts()$family) "Menlo" else "mono"
pt <- function(x) x / .pt  # ggplot text size in points

box <- function(x0, x1, y0, y1, fill, color = NA) {
  geom_shape(aes(x, y), data = tibble(x = c(x0, x1, x1, x0), y = c(y0, y0, y1, y1)),
             radius = unit(1.6, "mm"), fill = fill, color = color, linewidth = 0.4)
}

text <- function(x, y, label, size = 8.5, color = ink, face = "plain",
                 family = "sans", hjust = 0.5, vjust = 0.5) {
  annotate("text", x = x, y = y, label = label, size = pt(size), color = color,
           fontface = face, family = family, hjust = hjust, vjust = vjust,
           lineheight = 1.05)
}

arrow_to <- function(x, y, end_x, end_y) {
  annotate("segment", x = x, y = y, xend = end_x, yend = end_y, color = accent,
           linewidth = 0.55, arrow = grid::arrow(length = unit(1.6, "mm"), type = "closed"))
}

leader_line <- function(x, y, end_y) {
  annotate("segment", x = x, y = y, xend = x, yend = end_y, color = leader,
           linewidth = 0.45, linetype = "22")
}

canvas <- function(height) {
  list(coord_fixed(xlim = c(0, 100), ylim = c(0, height), expand = FALSE),
       theme_void(), theme(plot.margin = margin(0, 0, 0, 0)))
}

save_figure <- function(plot, name, height) {
  ggsave(file.path(week_dir, "figures", name), plot, width = 5.5,
         height = 5.5 * height / 100, dpi = 300, bg = "white", device = ragg::agg_png)
}

# Slide "What the harness does": one pass through the loop. The two code
# snippets are tool call 2 and its output from the worked example.
# shortened = TRUE marks outputs trimmed to fit the slide.
trace <- tribble(
  ~step, ~click, ~author, ~kind, ~shortened, ~slide_text,
  1, 1, "harness", "text", TRUE, "You can run Python. Ask before editing or deleting files.",
  2, 1, "you", "text", FALSE, "Load social_pressure.dta. How much higher was turnout for Neighbors than Control?",
  3, 1, "model", "code", FALSE, 'df = pd.read_stata("social_pressure.dta")\n(df.voted == "Yes")[df.treatment == "Neighbors"].mean()',
  4, 1, "harness", "output", FALSE, "nan",
  5, 2, "model", "code", FALSE, "df.treatment.unique()",
  6, 2, "harness", "output", TRUE, "[' Civic Duty', ' Hawthorne', ' Control', ' Self', ' Neighbors']",
  7, 3, "model", "code", FALSE, '(df.voted == "Yes").groupby(df.treatment.str.strip()).mean()',
  8, 3, "harness", "output", TRUE, "Control       0.296638\nNeighbors     0.377948",
  9, 3, "model", "text", FALSE, "Turnout was 37.8% for Neighbors and 29.7% for Control, a gap of 8.1 percentage points."
)
request <- trace$slide_text[trace$step == 5]
output <- sub(", ' Self', ' Neighbors']", ", ...]", trace$slide_text[trace$step == 6], fixed = TRUE)

loop_height <- 40.6
loop <- ggplot() +
  # You
  text(4, 22, "You", size = 11, face = "bold") +
  arrow_to(9, 25.5, 17, 25.5) + text(13, 28, "question", size = 7.5, color = muted) +
  arrow_to(17, 18.5, 9, 18.5) + text(13, 16, "answer", size = 7.5, color = muted) +
  # Model
  box(18, 38, 11, 33, "white", ink) +
  text(28, 28.5, "Model", size = 11, face = "bold") +
  text(28, 24.3, "(the LLM)", size = 8, color = muted) +
  text(28, 17, "writes a tool\nrequest or\nan answer", size = 8.5) +
  # Model and harness pass text back and forth
  arrow_to(39, 25.5, 49, 25.5) + text(44, 28, "request", size = 7.5, color = muted) +
  arrow_to(49, 18.5, 39, 18.5) + text(44, 16, "output", size = 7.5, color = muted) +
  # Harness
  box(50, 76, 9, 35, accent) +
  text(63, 30.6, "Harness", size = 11, face = "bold", color = "white") +
  text(52.5, 19.5, "1  checks permission\n2  runs the tool\n3  adds the output\n    to the context",
       size = 8.5, color = "white", hjust = 0) +
  # Harness and tools
  arrow_to(77, 25.5, 85, 25.5) + text(81, 28, "runs", size = 7.5, color = muted) +
  arrow_to(85, 18.5, 77, 18.5) + text(81, 16, "output", size = 7.5, color = muted) +
  box(86, 99.6, 11, 33, "white", ink) +
  text(92.8, 28.5, "Tools", size = 11, face = "bold") +
  text(92.8, 18.5, "Python\nfiles\nterminal\nweb search", size = 8.5) +
  # Example text on the two middle arrows, coloured as on the next slide:
  # the model writes in ink, the harness in green
  leader_line(44, 36.6, 30) +
  text(44, 38.7, request, size = 8, family = mono, color = ink) +
  leader_line(44, 4.4, 14) +
  text(44, 2.4, output, size = 8, family = mono, color = accent) +
  canvas(loop_height)
save_figure(loop, "harness_loop.png", loop_height)

# Slide "One request, step by step": the context the model reads, one block
# per message, coloured by who wrote it. Each click adds the next tool call.
style <- tribble(
  ~author,   ~tag,      ~fill,       ~edge,  ~tag_color,
  "harness", "Harness", pale_accent, NA,     accent,
  "you",     "You",     pale_grey,   NA,     muted,
  "model",   "Model",   "white",     rule,   ink
)
line_height <- 2.3
padding <- 0.75
gap <- 0.4
blocks <- trace |>
  left_join(style, by = "author") |>
  mutate(
    lines = lengths(strsplit(slide_text, "\n", fixed = TRUE)),
    height = lines * line_height + 2 * padding,
    top = cumsum(lag(height + gap, default = 0)),  # distance from the top
    family = if_else(kind == "text", "sans", mono),
    text_color = if_else(author == "harness", accent, ink),
    note = if_else(shortened, "shortened", "")
  )
trace_height <- sum(blocks$height) + gap * (nrow(blocks) - 1)
blocks <- blocks |> mutate(y1 = trace_height - top, y0 = y1 - height, mid = (y0 + y1) / 2)

draw_trace <- function(last_click) {
  shown <- filter(blocks, click <= last_click)
  p <- ggplot() + canvas(trace_height)
  for (i in seq_len(nrow(shown))) {
    b <- shown[i, ]
    p <- p + box(0, 100, b$y0, b$y1, b$fill, b$edge)
  }
  p +
    geom_text(aes(1.8, mid, label = tag, color = tag_color), data = shown,
              hjust = 0, size = pt(8), fontface = "bold", family = "sans") +
    geom_text(aes(14, mid, label = slide_text, color = text_color, family = family),
              data = shown, hjust = 0, size = pt(7.8), lineheight = 1.12) +
    geom_text(aes(98.5, mid, label = note), data = shown, hjust = 1,
              size = pt(6.5), fontface = "italic", color = muted, family = "sans") +
    scale_color_identity()
}

for (click in 1:3) {
  save_figure(draw_trace(click), sprintf("agent_trace_%d.png", click), trace_height)
}
