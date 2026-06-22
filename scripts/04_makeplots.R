setwd("~/Desktop/ADC Market Analysis")
library(tidyverse)
library(scales)
library(pheatmap)
library(ggrepel)

df <- read_csv("df_categorized_filtered.csv")

#exclude 2026 because not full data year yet
#consolidate phases into more clear boundaries
df <- df %>%
  filter(start_year < 2026) %>%
  mutate(consolidated_phase = case_when(
    status %in% c("WITHDRAWN", "UNKNOWN", "TERMINATED","SUSPENDED") ~ "Stopped Early",
    status %in% c("ACTIVE_NOT_RECRUITING", "ENROLLING_BY_INVITATION", 
                  "RECRUITING", "NOT_YET_RECRUITING") ~ "Active",
    status == "COMPLETED" ~ "Completed",
    TRUE ~ "Unknown"
  ))

table(df$consolidated_phase)

####Trial Volume over Time###########

status_colors <- c(
  "Active" = "#2E8B57",        # green — ongoing/positive
  "Completed" = "#4682B4",     # blue — neutral, finished
  "Stopped Early" = "#D62728", # red — flags attention
  "Unknown" = "grey70"         # gray — no signal either way
)

trial_vol_time <- ggplot(df, aes(x = start_year)) +
  geom_bar(aes(fill = consolidated_phase), color = "black") + 
  scale_fill_manual(values = status_colors) +
  scale_x_continuous(breaks = scales::breaks_width(5)) +
  labs(title = "Number of Clinical Trials Involving ADCs per Year",
       subtitle = "Fill Color by Trial Status",
       caption = "Source: ClinicalTrials.gov, pulled June 20, 2026") +
  theme_minimal()
trial_vol_time





###Top Sponsors#######

#get top 20 sponsors: 
top_10_sponsors <- as.data.frame(sort(table(df$sponsor), decreasing = TRUE)) %>%
  head(10) %>%
  dplyr::rename(top_sponsors = Var1)

#sum of top 10 sponsored trials = 147
num_top_spon_trials <- sum(top_10_sponsors$Freq)
#percentage of top 10 of total = 28.88%
num_top_spon_trials/nrow(df)*100

#categorize sponsors into falling into top 10 group or other, for plotting
df$sponsor_grouped <- ifelse(df$sponsor %in% top_10_sponsors$top_sponsors, 
                             df$sponsor, "Other")
#change factor order for cleaner plotting
df$sponsor_grouped <- forcats::fct_relevel(df$sponsor_grouped, "Other", after = Inf)

top_sponsors_only <- df %>%
  filter(sponsor %in% top_10_sponsors$top_sponsors)


categories <- setdiff(unique(df$sponsor_grouped), "Other")  # everyone except "Other"
auto_colors <- scales::hue_pal()(length(categories))         # ggplot's default palette, same length
color_map <- setNames(auto_colors, categories)
color_map["Other"] <- "gray"

#top sponsors only
sponsor_bar_plot <- ggplot(top_sponsors_only, aes(x = start_year)) +
  geom_bar(aes(fill = sponsor), color = "black") + 
  scale_x_continuous(breaks = scales::breaks_width(5)) +
  labs(title = "Top 10 Sponsor Trials over Time",
       subtitle = "Fill Color by Sponsor") +
  scale_fill_manual(values = color_map) +
  theme_minimal()
sponsor_bar_plot


#all sponsors, non top grouped as other
sponsor_grouped_plot <- ggplot(df, aes(x = start_year)) +
  geom_bar(aes(fill = sponsor_grouped), color = "black") + 
  scale_x_continuous(breaks = scales::breaks_width(5)) +
  labs(title = "All Trials over Time",
       subtitle = "Fill Color by Sponsor, top 10 sponsors highlighted") +
  scale_fill_manual(values = color_map) +
  annotate("text", x = 2000, y = 90, label = "Top 10 sponsors: 28.9% of all trials", hjust = 0)+
  theme_minimal()
sponsor_grouped_plot



# sponsor_share <- data.frame(
#   group = c("Top 10 Sponsors", "All Other Sponsors"),
#   n = c(sum(top_10_sponsors$Freq), nrow(df) - sum(top_10_sponsors$Freq))
# )
# 
# ggplot(sponsor_share, aes(x = "", y = n, fill = group)) +
#   geom_col() +
#   coord_flip()


########sponsor x phase matrix#########

#filter to top 10 sponsors, 
#take only higher phase if trial has multiple phases listed
heatmap_df <- df %>% 
  filter(sponsor %in% top_10_sponsors$top_sponsors) %>%
  mutate(collapsed_phase = if_else(
    str_detect(phase, ";"),
    str_split_i(phase, "; ", 2),
    phase
  )) %>%
  mutate(collapsed_phase = if_else(collapsed_phase == "", "Phase Not Reported", collapsed_phase))


heatmap_matrix <- table(heatmap_df$sponsor, heatmap_df$collapsed_phase)

p <- pheatmap(heatmap_matrix,
              cluster_cols =  FALSE,
              cluster_rows = FALSE,
              display_numbers = TRUE,
              number_format = "%.0f",
              main = "Top 10 Sponsor x Phase Matrix")


######conditions over time#######
conditions_long <- df %>%
  separate_rows(categorized_condition, sep = "; ")

conditions_summary <- as.data.frame(table(conditions_long$categorized_condition)) %>%
  arrange(desc(Freq)) %>%
  rename(Condition = Var1) %>%
  filter(! Condition == "Other")

top_10_conditions <- conditions_summary %>%
  head(10) %>%
  pull(Condition)


conditions_over_time <- ggplot(conditions_long, aes(x = start_year)) +
  geom_bar(aes(fill = categorized_condition), color = "black") +
  labs(
    title = "Clinical Trial Indications Over Time",
    x = "Trial Start Year",
    y = "Number of Trials"
  ) +
  theme_minimal()
conditions_over_time


conditions_long <- conditions_long %>%
  mutate(top_conditions = ifelse(
    categorized_condition %in% top_10_conditions,
    categorized_condition,
    "Other"
  ))

conditions_long$top_conditions <- forcats::fct_relevel(conditions_long$top_conditions, "Other", after = Inf)

categories <- setdiff(unique(conditions_long$top_conditions), "Other")  # everyone except "Other"
auto_colors <- scales::hue_pal()(length(categories))         # ggplot's default palette, same length
color_map <- setNames(auto_colors, categories)
color_map["Other"] <- "gray"

top_conditions_over_time <- ggplot(conditions_long, aes(x = start_year)) +
  geom_bar(aes(fill = top_conditions), color = "black") +
  scale_x_continuous(breaks = scales::breaks_width(5))+
  scale_fill_manual(values = color_map) +
  labs(
    title = "Clinical Trial Indications Over Time",
    x = "Trial Start Year",
    y = "Number of Trials"
  ) +
  theme_minimal()
top_conditions_over_time

#get counts of conditions per year for line graph
condition_counts <- conditions_long %>%
  filter(categorized_condition %in% top_10_conditions) %>%
  count(start_year, categorized_condition)

condition_line_plot <- ggplot(condition_counts, aes(x = start_year, 
                                                    y = n,
                                                    color = categorized_condition)) +
  geom_line() +
  facet_wrap(~ categorized_condition) +
  # geom_text_repel(data = last_points, 
  #                   aes(label = categorized_condition),
  #                   hjust = 0, size = 3, nudge_x = 0.3)+
  labs(title = "Top 10 Conditions over Time",
       x = "Trial Start Year",
       y = "Number of Trials",
       caption = "Source: ClinicalTrials.gov, pulled June 2026") +
  theme_minimal()
condition_line_plot


condition_bar_plot <- ggplot(condition_counts, aes(x = start_year)) +
  geom_bar(aes(fill = categorized_condition)) +
  # facet_wrap(~ categorized_condition, scales = "free_y") +
  # geom_text_repel(data = last_points, 
  #                   aes(label = categorized_condition),
  #                   hjust = 0, size = 3, nudge_x = 0.3)+
  labs(title = "Top 10 Conditions over Time",
       x = "Trial Start Year",
       y = "Number of Trials",
       caption = "Source: ClinicalTrials.gov, pulled June 2026") +
  theme_minimal()
condition_bar_plot


# last_points <- condition_counts %>%
#   group_by(categorized_condition) %>%
#   filter(start_year == max(start_year))




breast_only <- condition_counts %>%
  filter(categorized_condition == "Breast Cancer") %>%
  filter(start_year < 2026)

breast_only_plot <- ggplot(breast_only, aes (x = start_year, y = n)) +
  geom_line() +
  scale_x_continuous(breaks = scales::breaks_width(1)) +
  scale_y_continuous(breaks = scales::breaks_width(5))+
  geom_smooth() +
  theme_minimal()+
  labs(
    title = "Number of Breast Cancer ADC Trials over Time",
    x = "Trial Start Year",
    y = "Number of Trials",
    caption = "Source: ClinicalTrials.gov, pulled June 2026"
  )
breast_only_plot


######## total trials over time ##########
total_trials <- ggplot(df, aes(x= start_year)) +
  geom_bar() +
  scale_x_continuous(breaks = scales::breaks_width(5)) +
  theme_minimal()
total_trials
