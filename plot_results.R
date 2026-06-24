# Plot variant detection counts across subsampling tiers

library(ggplot2)

depths <- c(100, 50, 25)
counts <- c(
  as.numeric(readLines("results/count_1.00.txt")),
  as.numeric(readLines("results/count_0.50.txt")),
  as.numeric(readLines("results/count_0.25.txt"))
)

df <- data.frame(Sequencing_Depth_Percent = depths, Variants_Detected = counts)

p <- ggplot(df, aes(x = Sequencing_Depth_Percent, y = Variants_Detected)) +
  geom_line(color = "#2c3e50", linewidth = 1.2) +
  geom_point(color = "#e74c3c", size = 4) +
  theme_minimal(base_size = 14) +
  labs(
    title = "Impact of Sequencing Subsampling on Variant Discovery",
    x = "Subsampling Fraction (% of Original Depth)",
    y = "Total Variant Calls Detected"
  ) +
  scale_x_reverse(breaks = c(100, 50, 25)) +
  theme(plot.title = element_text(size = 13, hjust = 0.5))

ggsave("subsampling_variant_plot.png", plot = p, width = 8, height = 5, dpi = 150)
cat("Plot saved as subsampling_variant_plot.png\n")
