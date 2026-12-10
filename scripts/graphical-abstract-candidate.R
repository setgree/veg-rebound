# Graphical abstract: design, meat intake after the buffet, and acceptability.
# Run from the project root: Rscript scripts/graphical-abstract-candidate.R
# Writes results/graphical-abstract.png at 2656 x 1062 px (Elsevier asks for at
# least 1328 x 531 px, readable at 13 x 5 cm).
# Same data, sample (meat-eaters) and 3-SD exclusion as the manuscript.

library(dplyr,     warn.conflicts = FALSE)
library(ggplot2)
library(patchwork)
library(tidyr)
source('./functions/analysis-functions.R')

dat_meat <- read.csv('./data/rebound-data.csv', check.names = FALSE) |>
  rename(meat_eater = `Filter 1`) |>
  mutate(vegetarian_buffet = as.numeric(BuffetCondition == "Vegetarian")) |>
  filter(meat_eater == 1)

condition_colours <- c("Meat-free" = "#4CAF50", "Meat-inclusive" = "#FFA726")
condition_label   <- function(x) ifelse(x == 1, "Meat-free", "Meat-inclusive")

panel_theme <- theme_minimal(base_size = 13) +
  theme(
    plot.title         = element_text(face = "bold", size = 16, hjust = 0.5),
    plot.subtitle      = element_text(size = 12, hjust = 0.5, colour = "grey25"),
    axis.line          = element_line(colour = "black"),
    panel.grid.major.x = element_blank(),
    panel.grid.minor   = element_blank(),
    strip.text         = element_text(face = "bold", size = 12),
    legend.position    = "none"
  )

# Panel 1: design -------------------------------------------------------------

n_free <- sum(dat_meat$vegetarian_buffet == 1)
n_incl <- sum(dat_meat$vegetarian_buffet == 0)

design_boxes <- tibble::tribble(
  ~x,   ~y,   ~w,   ~h,   ~fill,     ~label,
  0.50, 0.90, 0.90, 0.14, "grey92",  paste0(nrow(dat_meat), " meat-eaters, told the study\ncompared food-tracking methods"),
  0.27, 0.62, 0.44, 0.17, "#4CAF50", paste0("Meat-free\nbuffet lunch\n(n = ", n_free, ")"),
  0.73, 0.62, 0.44, 0.17, "#FFA726", paste0("Meat-inclusive\nbuffet lunch\n(n = ", n_incl, ")"),
  0.50, 0.35, 0.90, 0.14, "grey92",  "Tracked everything they ate\nfor the next 7 days",
  0.50, 0.10, 0.90, 0.14, "grey92",  "Second buffet: rated the lunch\nand vegetarian catering at work"
)

design_arrows <- tibble::tribble(
  ~x,   ~xend, ~y,   ~yend,
  0.40, 0.27,  0.83, 0.71,
  0.60, 0.73,  0.83, 0.71,
  0.27, 0.42,  0.53, 0.42,
  0.73, 0.58,  0.53, 0.42,
  0.50, 0.50,  0.28, 0.17
)

panel_design <- ggplot() +
  geom_segment(data = design_arrows, aes(x = x, xend = xend, y = y, yend = yend),
               arrow = arrow(length = unit(0.12, "inches"), type = "closed"),
               colour = "grey40", linewidth = 0.6) +
  geom_tile(data = design_boxes, aes(x = x, y = y, width = w, height = h, fill = fill),
            colour = NA) +
  geom_text(data = design_boxes, aes(x = x, y = y, label = label),
            size = 4, lineheight = 0.9,
            colour = ifelse(design_boxes$fill == "grey92", "black", "white"),
            fontface = ifelse(design_boxes$fill == "grey92", "plain", "bold")) +
  scale_fill_identity() +
  coord_cartesian(xlim = c(0, 1), ylim = c(0, 1), expand = FALSE) +
  labs(title = "Covert experiment", subtitle = "Each lunch session served one buffet") +
  theme_void(base_size = 13) +
  theme(plot.title    = element_text(face = "bold", size = 16, hjust = 0.5),
        plot.subtitle = element_text(size = 12, hjust = 0.5, colour = "grey25"))

# Panel 2: meat intake ----------------------------------------------------------

windows <- c(EveningMeat_g  = "Same evening (g)",
             MeatPerDayWeek = "Next 6 days (g/day)")

intake <- lapply(names(windows), function(v) {
  dat_meat |>
    filter(!is.na(.data[[v]])) |>
    apply_sd_exclusion(v) |>
    group_means_ci(v) |>
    mutate(window = windows[[v]])
}) |>
  bind_rows() |>
  mutate(condition = condition_label(vegetarian_buffet),
         window    = factor(window, levels = windows))

panel_intake <- ggplot(intake, aes(x = condition, y = mean, colour = condition)) +
  geom_errorbar(aes(ymin = lo, ymax = hi), width = 0.2, linewidth = 1) +
  geom_point(size = 4.5) +
  facet_wrap(~window, scales = "free_y") +
  scale_y_continuous(limits = c(0, NA), expand = expansion(mult = c(0, 0.1))) +
  scale_x_discrete(labels = c("Meat-free" = "Meat-\nfree", "Meat-inclusive" = "Meat-\ninclusive")) +
  scale_colour_manual(values = condition_colours) +
  labs(title = "No rebound in meat eating",
       subtitle = "Means and 95% CIs",
       x = NULL, y = "Meat eaten") +
  panel_theme

# Panel 3: acceptability --------------------------------------------------------
# Both buffet conditions pooled: neither the lunch ratings nor the catering items
# differed by condition (H4 and the attitudes section of the manuscript).

agree_items <- c(
  Debrief_lunch_tasty          = "The lunch\nwas tasty",
  Debrief_VegLunch_Inclusive   = "Veg catering\nis more\ninclusive",
  Debrief_VegLunch_Environment = "Veg catering\nhelps the\nenvironment",
  Debrief_VegLunch_Default     = "Veg default\nwith an\nopt-out"
)

acceptability <- dat_meat |>
  select(all_of(names(agree_items))) |>
  pivot_longer(everything(), names_to = "item", values_to = "rating") |>
  filter(!is.na(rating)) |>
  group_by(item) |>
  summarise(pct = 100 * mean(rating >= 4), .groups = "drop") |>
  mutate(item_label = factor(agree_items[item], levels = agree_items),
         is_lunch   = item == "Debrief_lunch_tasty")

panel_accept <- ggplot(acceptability, aes(x = item_label, y = pct, fill = is_lunch)) +
  geom_col(width = 0.65) +
  geom_text(aes(label = paste0(round(pct), "%")), vjust = -0.4,
            fontface = "bold", size = 4.5) +
  scale_fill_manual(values = c("TRUE" = "grey45", "FALSE" = "#2E7D32")) +
  scale_y_continuous(limits = c(0, 100), breaks = seq(0, 100, 25),
                     labels = function(x) paste0(x, "%"),
                     expand = expansion(mult = c(0, 0.02))) +
  labs(title = "Meat-eaters found it acceptable",
       subtitle = "Agreed or strongly agreed",
       x = NULL, y = NULL) +
  panel_theme +
  theme(axis.text.x = element_text(size = 10.5, lineheight = 0.9))

# Assemble ----------------------------------------------------------------------

graphical_abstract <- panel_design + panel_intake + panel_accept +
  plot_layout(widths = c(1, 1.1, 1.2)) &
  theme(plot.margin = margin(10, 14, 10, 14))

ggsave('./results/graphical-abstract.png', graphical_abstract,
       width = 13.28, height = 5.31, dpi = 200, bg = "white")
