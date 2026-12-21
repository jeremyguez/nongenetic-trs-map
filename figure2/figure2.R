# Figure 2. Intergenerational correlations in progeny size across birth cohorts.
# Run Rscript figure2/figure2.R from the repository root, or Rscript figure2.R
# from this directory. When sourcing interactively, use the figure2 directory.
library(ggplot2)

args <- grep("^--file=", commandArgs(trailingOnly = FALSE), value = TRUE)
folder <- if (length(args)) dirname(normalizePath(sub("^--file=", "", args[1]))) else "."
pts <- read.csv(file.path(folder, "figure2.csv"), fileEncoding = "UTF-8",
                colClasses = c(id = "character"))
groups <- c("Total births", "Historical", "Surviving kin")
counts <- as.integer(table(factor(pts$symbol, levels = groups)))
stopifnot(nrow(pts) == 69, !anyDuplicated(pts$id), all(is.finite(pts$year)),
          all(is.finite(pts$corr)), all(abs(pts$corr) <= 1),
          all(pts$status == "Included"), sum(counts) == nrow(pts))

# Each point has equal weight. Several estimates can come from one study.
rho <- cor(pts$year, pts$corr, method = "spearman")
cat(sprintf("%d estimates, Spearman rho = %.8f\n", nrow(pts), rho))
fit <- nls(corr ~ L * plogis(k * (year - x0)), data = pts,
           control = nls.control(maxiter = 2000, minFactor = 1e-10),
           start = list(L = .5, k = .013, x0 = 2010))
print(coef(fit))
pred <- data.frame(year = seq(min(pts$year), max(pts$year), length.out = 501))
pred$corr <- predict(fit, pred)

# Coordinates of selected labels and endpoints of their leader lines.
ids <- c("16", "15", "48", "49", "15_1", "43", "19", "21", "22", "1")
stopifnot(all(ids %in% pts$id))
lab <- pts[match(ids, pts$id), ]
lab$tx <- c(1877, 1959, 1954, 1882, 1875, 1952, 1747, 1786, 1796, 1718)
lab$ty <- c(.340, .339, .288, .257, -.046, -.021, .068, -.014, .102, .121)
lab$tag <- c(
  "Pullum & Wolf (1991)\nCanada, 1923",
  "Pullum & Wolf (1991)\nCanada, 1928",
  "Murphy & Wang (2001)\nItaly, ages 40–44",
  "Murphy & Wang (2001)\nItaly, ages 45–49",
  "Pullum & Wolf (1991)\nCanada, 1908",
  "Murphy & Wang (2001)\nGreat Britain, ages 55–64",
  "Langford & Wilson (1985)\nEngland, c. 1700",
  "Bocquet-Appel & Jakobi (1993)\nFrance, c. 1800",
  "Williams & Williams (1974)\nBritain, c. 1810",
  "Gagnon & Heyer (2001)\nQuébec, c. 1680"
)
lab$ex <- c(1909, 1938, 1954, 1914, 1897, 1933, 1728, 1796, 1803, 1705)
lab$ey <- c(.336, .326, .276, .252, -.054, -.009, .055, -.002, .090, .110)
group_names <- c("Total births", "Total births, reconstructed dates", "Surviving kin")

# The shaded birth cohorts are illustrative (Frejka 2017, section 3.1, Fig. 1).
# The shading does not enter either the rank correlation or the logistic fit.
p <- ggplot(pts, aes(year, corr)) +
  annotate("rect", xmin = 1850, xmax = 1910, ymin = -Inf, ymax = Inf,
           fill = "grey40", alpha = .115) +
  annotate("text", x = 1880, y = .376, label = "Demographic\ntransition",
           size = 4.35, lineheight = .97, colour = "#000000", fontface = "italic") +
  geom_hline(yintercept = 0, linewidth = .32, colour = "grey80", linetype = "dashed") +
  geom_segment(data = lab, aes(xend = ex, yend = ey), colour = "grey52", linewidth = .36) +
  geom_line(data = pred, col = "#238d80", linewidth = 1.15) +
  geom_point(aes(shape = symbol), size = 2.6, stroke = .82, fill = "white", colour = "#000000") +
  scale_shape_manual(values = c("Total births" = 16, "Surviving kin" = 21, "Historical" = 17),
                     breaks = groups, labels = sprintf("%s (%d)", group_names, counts)) +
  geom_text(data = lab, aes(tx, ty, label = tag), size = 4, lineheight = 1.04) +
  annotate("text", x = 1680, y = .377, label = sprintf("Spearman ρ = %.2f", rho),
           size = 6, hjust = 0) +
  annotate("text", x = 1680, y = .353, label = paste(nrow(pts), "estimates"),
           size = 4.6, hjust = 0) +
  scale_x_continuous(breaks = seq(1700, 1950, 50), limits = c(1670, 1991), expand = c(0, 0)) +
  scale_y_continuous(breaks = seq(-.05, .35, .05), labels = function(x) sprintf("%.2f", x),
                     limits = c(-.072, .397), expand = c(0, 0)) +
  labs(x = "Approximate birth year of the offspring generation",
       y = "Parent–offspring correlation in progeny size", shape = NULL) +
  theme_classic(base_size = 16) +
  theme(legend.position = "bottom", legend.text = element_text(size = 13),
        axis.text = element_text(colour = "#000000"), axis.title = element_text(size = 17),
        axis.title.x = element_text(margin = margin(t = 10)),
        axis.title.y = element_text(margin = margin(r = 12)),
        axis.line = element_line(linewidth = .45), plot.margin = margin(10, 12, 5, 10))

pdf_device <- if (capabilities("cairo")) cairo_pdf else grDevices::pdf
ggsave(file.path(folder, "figure2.pdf"), p, width = 10, height = 10, device = pdf_device)
ggsave(file.path(folder, "figure2.png"), p, width = 10, height = 10, dpi = 300)
