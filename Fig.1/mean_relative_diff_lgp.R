# Calculate mean relative difference and Cohen's d effect size in lgp
# for each strain: Bacteria-treated vs NB-treated samples
# Arranged in increasing order of mean relative difference
library(readxl)
library(dplyr)
library(tidyr)

# Load Sheet1
df <- read_excel("summary.xlsx", sheet = "Sheet1")

# Filter relevant rows
df_filt <- df %>%
  filter(!is.na(lgp), Treatment %in% c("NB", "Bacteria"))

# Per-strain stats needed for Cohen's d: mean, sd, n
strain_stats <- df_filt %>%
  group_by(strains, Treatment) %>%
  summarise(
    mean_lgp = mean(lgp, na.rm = TRUE),
    sd_lgp   = sd(lgp, na.rm = TRUE),
    n        = n(),
    .groups  = "drop"
  )

# Pivot wide
stats_wide <- strain_stats %>%
  pivot_wider(
    names_from  = Treatment,
    values_from = c(mean_lgp, sd_lgp, n)
  )

# Cohen's d using pooled SD, then Hedges' g correction
# pooled_sd = sqrt(((n1-1)*sd1^2 + (n2-1)*sd2^2) / (n1+n2-2))
# d = (mean_Bacteria - mean_NB) / pooled_sd
# J = 1 - 3 / (4*df - 1), df = n1 + n2 - 2
# hedges_g = J * d
result <- stats_wide %>%
  mutate(
    mean_relative_diff = (mean_lgp_Bacteria - mean_lgp_NB) / mean_lgp_NB,
    pooled_sd          = sqrt(
      ((n_Bacteria - 1) * sd_lgp_Bacteria^2 + (n_NB - 1) * sd_lgp_NB^2) /
        (n_Bacteria + n_NB - 2)
    ),
    cohens_d           = (mean_lgp_Bacteria - mean_lgp_NB) / pooled_sd,
    df                 = n_Bacteria + n_NB - 2,
    J                  = 1 - 3 / (4 * df - 1),
    hedges_g           = J * cohens_d
  ) %>%
  select(strains, mean_lgp_NB, mean_lgp_Bacteria,
         n_NB, n_Bacteria, mean_relative_diff, pooled_sd,
         cohens_d, hedges_g) %>%
  arrange(mean_relative_diff)

print(result, n = Inf)

# Save to CSV
write.table(result, "mean_relative_diff_lgp2.tsv", sep = "\t")


