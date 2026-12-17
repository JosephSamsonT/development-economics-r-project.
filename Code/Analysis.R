##############################################################################
# EC2303 Data Project (2026)
# Analysis.R
#
# This is the only file you need to run to get all the results.
# It reads the data from /Input, cleans and merges it and saves
# tables and figures in /Output.
#
# DATA: LSMS 2012 (Albania), two files.
# Modul_7_Subjective_Poverty.sav has one row per respondent, meaning
# one chosen person per household answered module 7. The person is
# identified by psu, hh and idcode.
# Modul_1A_householdroster.sav has one row per household member,
# identified by the same three keys, and it includes age.
#
# RESEARCH QUESTION:
# Is there a link between age and how satisfied people are with their
# current life? This comes from the question "Satisfied with current
# life", variable M7_Q10.
#
# This is a purely descriptive and correlational analysis. A link
# between age and life satisfaction could come from many other things
# that have nothing to do with aging itself, for example income, health,
# generation or cohort effects or the fact that less satisfied people
# may on average not live as long. So we do not make any causal claims.
# We only describe the relationship as it shows up in the data.
#
# NOTE ON PACKAGES: this script only uses functions that already come
# with R, including the foreign package, which is part of a normal R
# install and lets us read SPSS (.sav) files. Nothing extra needs to
# be installed.
##############################################################################


# ============================================================================
# 0. Setup: file path
# ============================================================================
# This is the only line in the whole script with a full file path.
# Just change the path below to wherever you saved the DataProject
# folder, then run the whole script in one go.
#
# On Windows your path normally has backslashes, like
# C:\Users\name\Desktop\DataProject
# R needs forward slashes instead, so type it like this:
# C:/Users/name/Desktop/DataProject

setwd("/home/claude/DataProject")     # <-- CHANGE ONLY THIS LINE, use forward slashes

library(foreign)   # reads SPSS (.sav) files, comes with base R

# Figure 2 uses a bit of random jitter to spread out overlapping points.
# Setting a seed here means that random jitter looks exactly the same
# every time the script runs, on any computer.
set.seed(2303)


# ============================================================================
# 1. Load data
# ============================================================================
# Module 7 has one row per respondent, including M7_Q10, the question
# about being satisfied with current life. Setting to.data.frame = TRUE
# means the value labels, like "Fully satisfied", get read in as text
# instead of just numbers.
mod7 <- read.spss("Input/Modul_7_Subjective_Poverty.sav",
                   to.data.frame = TRUE, use.value.labels = TRUE)

# Module 1A is the household roster, one row per household member.
# It includes age (m1a_q05y, which means Age in Years) and sex
# (m1a_q02).
mod1a <- read.spss("Input/Modul_1A_householdroster.sav",
                    to.data.frame = TRUE, use.value.labels = TRUE)

cat("Module 7 (respondents):", nrow(mod7), "rows\n")
cat("Module 1A (household members):", nrow(mod1a), "rows\n")


# ============================================================================
# 2. Clean data
# ============================================================================
# psu (the sampling area), hh (household number) and idcode (respondent
# id) together point to exactly one person, in both module 7 and module
# 1A. This matches what the instructions describe about linking data
# through id variables.

key_vars <- c("psu", "hh", "idcode")

# Clean the satisfaction variable.
# M7_Q10 has 6 levels. 1 is Fully satisfied and 4 is Not at all
# satisfied, and there is also 5 Don't know and 6 Refuse to answer.
# Those last two are not real answers on the satisfaction scale, so we
# set them to NA, which means missing.
mod7$satisfaction_label <- as.character(mod7$M7_Q10)
mod7$satisfaction_label[mod7$satisfaction_label %in%
                           c("Don't know", "Refuse to answer")] <- NA

# This makes a numeric version where a higher number means more
# satisfied. That is easier to read than the original coding, where 1
# was the most satisfied. Here 4 is Fully satisfied and 1 is Not at all
# satisfied.
satisfaction_map <- c("Fully satisfied" = 4,
                       "Rather satisfied" = 3,
                       "Less than satisfied" = 2,
                       "Not at all satisfied" = 1)
mod7$satisfaction_score <- satisfaction_map[mod7$satisfaction_label]

# Keep only the columns we need from module 7
mod7_clean <- mod7[, c(key_vars, "satisfaction_label", "satisfaction_score")]

# Clean the age variable
mod1a_clean <- mod1a[, c(key_vars, "m1a_q05y", "m1a_q02")]
names(mod1a_clean)[names(mod1a_clean) == "m1a_q05y"] <- "age"
names(mod1a_clean)[names(mod1a_clean) == "m1a_q02"] <- "sex"


# ============================================================================
# 3. Merge module 7 and module 1A
# ============================================================================
# This is a one to one merge, meaning one respondent in module 7 matches
# exactly one person in the household roster. We match them using psu,
# hh and idcode together. This is the same idea the Tips section in the
# instructions describes about linking data through id variables.

merged <- merge(mod7_clean, mod1a_clean, by = key_vars, all.x = TRUE)

cat("\nNumber of respondents after merge:", nrow(merged), "\n")
cat("Missing age after merge:", sum(is.na(merged$age)), "\n")
cat("Missing valid satisfaction answer (Don't know/Refuse removed):",
    sum(is.na(merged$satisfaction_score)), "\n")

# Create age groups, this makes the figures easier to read
merged$age_group <- cut(merged$age,
                         breaks = c(-Inf, 29, 44, 59, Inf),
                         labels = c("18-29", "30-44", "45-59", "60+"))

write.csv(merged, "Output/merged_age_satisfaction_data.csv", row.names = FALSE)


# ============================================================================
# 4. Descriptive statistics
# ============================================================================
cat("\nAge distribution\n")
print(summary(merged$age))

cat("\nDistribution of satisfied with current life\n")
sat_table <- table(merged$satisfaction_label, useNA = "no")
print(sat_table)

desc_stats <- data.frame(
  n_respondents         = sum(!is.na(merged$age) & !is.na(merged$satisfaction_score)),
  mean_age               = mean(merged$age, na.rm = TRUE),
  sd_age                 = sd(merged$age, na.rm = TRUE),
  mean_satisfaction_score = mean(merged$satisfaction_score, na.rm = TRUE),
  share_fully_satisfied   = mean(merged$satisfaction_label == "Fully satisfied", na.rm = TRUE),
  share_not_at_all_satisfied = mean(merged$satisfaction_label == "Not at all satisfied", na.rm = TRUE)
)
print(desc_stats)
write.csv(desc_stats, "Output/table1_descriptive_statistics.csv", row.names = FALSE)

# Average satisfaction per age group, a simple table for the presentation
sat_by_agegroup <- aggregate(satisfaction_score ~ age_group, data = merged, FUN = mean)
names(sat_by_agegroup) <- c("age_group", "mean_satisfaction_score")
print(sat_by_agegroup)
write.csv(sat_by_agegroup, "Output/table2_satisfaction_by_agegroup.csv", row.names = FALSE)


# ============================================================================
# 5. Correlation analysis
# ============================================================================
# Important note. A correlation only shows an association, not
# causation. Check the comment at the top of this script for examples
# of other explanations, like income, health, cohort effects or
# survivorship.
#
# satisfaction_score is an ordinal variable, meaning it is a ranking
# and the distance between each level is not necessarily equal. So we
# report two numbers. Pearson correlation is the most common one but it
# was really built for continuous variables. Spearman correlation is
# rank based and fits ordinal data like this better.

cor_pearson  <- cor(merged$age, merged$satisfaction_score,
                     use = "complete.obs", method = "pearson")
cor_spearman <- cor(merged$age, merged$satisfaction_score,
                     use = "complete.obs", method = "spearman")

correlations <- data.frame(
  method      = c("Pearson", "Spearman (rank-based - more appropriate here)"),
  correlation = c(cor_pearson, cor_spearman)
)
print(correlations)
write.csv(correlations, "Output/table3_correlations.csv", row.names = FALSE)


# ============================================================================
# 6. Regression models
# ============================================================================
# These two models give another way to look at the same relationship as
# the correlation above. Still descriptive, not causal.
#
# model1 fits a straight line through age and satisfaction_score.
#
# model2 adds age squared, written as I(age^2). This lets the line bend
# instead of staying straight. We include this because research on age
# and wellbeing often finds a U shape, meaning satisfaction is higher
# among younger and older people and lower in middle age. A straight
# line correlation close to zero, like ours above, can still hide a U
# shape underneath, since the rise and the fall cancel each other out.

model1 <- lm(satisfaction_score ~ age, data = merged)
cat("\nSimple linear model, satisfaction by age\n")
print(summary(model1))
capture.output(summary(model1), file = "Output/table4_regression_linear.txt")

model2 <- lm(satisfaction_score ~ age + I(age^2), data = merged)
cat("\nQuadratic model, satisfaction by age and age squared\n")
print(summary(model2))
capture.output(summary(model2), file = "Output/table5_regression_quadratic.txt")


# ============================================================================
# 7. Figures
# ============================================================================

# Figure 1 is a bar chart of average satisfaction per age group
png("Output/figure1_satisfaction_by_agegroup.png", width = 1400, height = 1000, res = 200)
bp <- barplot(sat_by_agegroup$mean_satisfaction_score,
              names.arg = sat_by_agegroup$age_group,
              col = "#1f78b4",
              ylim = c(0, 4),
              xlab = "Age group",
              ylab = "Mean satisfaction (1 = not at all, 4 = fully satisfied)",
              main = "Life satisfaction by age group\n(correlation - no causal claim)")
text(bp, sat_by_agegroup$mean_satisfaction_score + 0.1,
     round(sat_by_agegroup$mean_satisfaction_score, 2))
dev.off()

# Figure 2 shows age against satisfaction with a regression line. The
# points are jittered a little because satisfaction only has 4 whole
# number levels, so without jitter many points would sit on top of
# each other.
png("Output/figure2_age_vs_satisfaction_scatter.png", width = 1400, height = 1000, res = 200)
plot(jitter(merged$age, amount = 0.5),
     jitter(merged$satisfaction_score, amount = 0.15),
     pch = 16, col = rgb(0, 0, 0, 0.25),
     xlab = "Age (years)",
     ylab = "Satisfaction (1 = not at all, 4 = fully satisfied) - jittered",
     main = "Age and life satisfaction\n(correlation - no causal claim)")
abline(lm(satisfaction_score ~ age, data = merged), col = "darkred", lwd = 2)
dev.off()

# Figure 3 is a boxplot showing the age spread within each satisfaction
# category
png("Output/figure3_age_distribution_by_satisfaction.png", width = 1400, height = 1000, res = 200)
sat_order <- c("Not at all satisfied", "Less than satisfied",
               "Rather satisfied", "Fully satisfied")
boxplot(age ~ factor(satisfaction_label, levels = sat_order), data = merged,
        col = "#a6cee3",
        xlab = "", ylab = "Age (years)",
        main = "Age distribution by satisfaction category")
dev.off()


# ============================================================================
# 8. Done
# ============================================================================
cat("\nDone! All results saved in Output/:\n")
cat(" - merged_age_satisfaction_data.csv\n")
cat(" - table1_descriptive_statistics.csv\n")
cat(" - table2_satisfaction_by_agegroup.csv\n")
cat(" - table3_correlations.csv\n")
cat(" - table4_regression_linear.txt\n")
cat(" - table5_regression_quadratic.txt\n")
cat(" - figure1_satisfaction_by_agegroup.png\n")
cat(" - figure2_age_vs_satisfaction_scatter.png\n")
cat(" - figure3_age_distribution_by_satisfaction.png\n")
