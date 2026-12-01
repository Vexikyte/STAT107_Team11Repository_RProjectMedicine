# ====================================

# 05_funct_SymptomAnalysis.R
# All the functions we use in 31_SymptomAnalysis.Rmd to look at how people
# described their symptoms (morning stiffness, rest, exercise, waking up
# at night, etc.) and compare that to their spinal measurements.

# ====================================


# add_symptom_features()
# What it does: Makes TRUE/FALSE columns for the 4 inflammatory back pain
#   signs from the Berlin criteria (Rudwaleit et al., 2006), then counts
#   how many each person has.
# Inputs:
#   data - our cleaned data from 12_DataSaving.RData
# Outputs: The same data with these new columns added:
#   long_stiffness   - morning stiffness lasts more than 30 min
#   exercise_helps   - pain gets better with exercise but not with rest
#   wakes_late       - pain wakes them up after 4+ hours of sleep
#   alternating_pain - buttock pain switches sides
#   ibp_score        - how many of the 4 signs they have (0 to 4)
#   ibp_group        - "Inflammatory-type" if they have 2 or more, if not "Other"
#   If someone wasn't asked a question, we count it as them not having that sign.
add_symptom_features <- function(data) {
  data$long_stiffness <- data$morning_stiffness %in%
    c("31-60 min", "1-4 hours", "Over 4 hours")
  data$exercise_helps <- data$better_with_exercise %in% "Yes" &
    !(data$pain_with_rest %in% "Decreases")
  data$wakes_late <- data$wakes_after_4_hours %in% "Yes"
  data$alternating_pain <- data$buttock_pain_switches %in% "Yes"

  data$ibp_score <- data$long_stiffness + data$exercise_helps +
    data$wakes_late + data$alternating_pain

  data$ibp_group <- factor(
    ifelse(data$ibp_score >= 2, "Inflammatory-type", "Other"),
    levels = c("Other", "Inflammatory-type")
  )

  return(data)
}


# plot_symptom_bar()
# What it does: Makes a bar plot showing how people answered one symptom question.
# Inputs:
#   data     - the dataset
#   variable - the symptom column name (in quotes)
#   label    - the title for the plot
# Outputs: A bar plot of how many people picked each answer. Missing answers
#   are left out.
plot_symptom_bar <- function(data, variable, label) {
  counts <- table(data[[variable]])
  old_mar <- par("mar")
  par(mar = c(9, 5, 4, 2))

  barplot(
    counts,
    main = label,
    ylab = "Number of Participants",
    col = "darkblue",
    las = 2,
    cex.names = 0.8
  )

  par(mar = old_mar)
}


# plot_measure_by_symptom()
# What it does: Makes boxplots of a spinal measurement for each answer to a
#   symptom question, so we can compare the groups side by side.
# Inputs:
#   data          - the dataset
#   symptom       - the symptom column name (in quotes)
#   measure       - the measurement column name (in quotes)
#   symptom_label - what to call the symptom in the title
#   measure_label - what to call the measurement on the axis
# Outputs: A boxplot.
plot_measure_by_symptom <- function(data, symptom, measure,
                                    symptom_label, measure_label) {
  old_mar <- par("mar")
  par(mar = c(9, 5, 4, 2))

  boxplot(
    data[[measure]] ~ data[[symptom]],
    main = paste(measure_label, "by", symptom_label),
    xlab = "",
    ylab = measure_label,
    col = "lightblue",
    las = 2,
    cex.axis = 0.8
  )

  par(mar = old_mar)
}


# summarize_measure_by_group()
# What it does: Finds the summary stats of a measurement for each group.
# Inputs:
#   data    - the dataset
#   group   - the column we're splitting people by (in quotes)
#   measure - the measurement column name (in quotes)
# Outputs: A table with the count, mean, median and SD for each group.
summarize_measure_by_group <- function(data, group, measure) {
  values <- split(data[[measure]], data[[group]])

  data.frame(
    Group  = names(values),
    Count  = sapply(values, function(x) sum(!is.na(x))),
    Mean   = sapply(values, function(x) round(mean(x, na.rm = TRUE), 2)),
    Median = sapply(values, function(x) round(median(x, na.rm = TRUE), 2)),
    SD     = sapply(values, function(x) round(sd(x, na.rm = TRUE), 2)),
    row.names = NULL
  )
}


# test_symptom_effect()
# What it does: Checks if a symptom is related to a measurement after we
#   account for age, sex and BMI. It compares a model with just the
#   demographics to a model with the demographics plus the symptom, using
#   the same people in both so it's a fair comparison.
# Inputs:
#   data    - the dataset
#   measure - the measurement column name (in quotes)
#   symptom - the symptom column name (in quotes)
# Outputs: A one-row table with the symptom's effect in cm and its 95%
#   confidence interval, the p-value from the ANOVA comparing the two models,
#   how much the adjusted R-squared changed, and how many people were used.
#   If the question has more than 2 answers there isn't one single effect,
#   so the effect and interval just show NA and the p-value tests all the
#   answers together.
test_symptom_effect <- function(data, measure, symptom) {
  columns <- c(measure, symptom, "age_years", "sex", "bmi")
  model_data <- data[complete.cases(data[, columns]), columns]
  model_data <- droplevels(model_data)

  demographic_model <- lm(
    reformulate(c("age_years", "sex", "bmi"), measure),
    data = model_data
  )
  symptom_model <- lm(
    reformulate(c(symptom, "age_years", "sex", "bmi"), measure),
    data = model_data
  )

  one_effect <- length(coef(symptom_model)) - length(coef(demographic_model)) == 1
  estimate <- if (one_effect) coef(symptom_model)[2] else NA
  interval <- if (one_effect) confint(symptom_model)[2, ] else c(NA, NA)

  data.frame(
    Symptom = symptom,
    Effect_cm = round(unname(estimate), 3),
    CI_lower = round(unname(interval[1]), 3),
    CI_upper = round(unname(interval[2]), 3),
    P_value = signif(anova(demographic_model, symptom_model)$`Pr(>F)`[2], 3),
    Change_in_adj_R2 = round(summary(symptom_model)$adj.r.squared -
                               summary(demographic_model)$adj.r.squared, 4),
    N = nrow(model_data),
    row.names = NULL
  )
}


# symptom_effect_table()
# What it does: Runs test_symptom_effect() for a bunch of symptoms at once and
#   adjusts the p-values since we're running a lot of tests (Holm method).
# Inputs:
#   data     - the dataset
#   measure  - the measurement column name (in quotes)
#   symptoms - a list of symptom column names (in quotes)
# Outputs: A table with one row per symptom, plus a Holm-adjusted p-value column.
symptom_effect_table <- function(data, measure, symptoms) {
  results <- do.call(rbind, lapply(symptoms, function(symptom) {
    test_symptom_effect(data, measure, symptom)
  }))

  results$Holm_P_value <- signif(p.adjust(results$P_value, method = "holm"), 3)

  return(results)
}


# test_occiput_symptom()
# What it does: Checks if a symptom is related to having any occiput-to-wall
#   distance (more than 0 cm) after accounting for age, sex and BMI. We use
#   logistic regression here since most people are just 0.
# Inputs:
#   data    - the dataset
#   symptom - the symptom column name (in quotes)
# Outputs: A one-row table with the odds ratio, its 95% confidence interval,
#   the p-value, and how many people were used.
test_occiput_symptom <- function(data, symptom) {
  columns <- c("occiput_wall_cm", symptom, "age_years", "sex", "bmi")
  model_data <- data[complete.cases(data[, columns]), columns]
  model_data$any_distance <- model_data$occiput_wall_cm > 0

  model <- glm(
    reformulate(c(symptom, "age_years", "sex", "bmi"), "any_distance"),
    data = model_data,
    family = binomial
  )

  estimate <- coef(summary(model))[2, ]
  interval <- exp(estimate[["Estimate"]] + c(-1.96, 1.96) * estimate[["Std. Error"]])

  data.frame(
    Symptom = symptom,
    Odds_ratio = round(exp(estimate[["Estimate"]]), 2),
    CI_lower = round(interval[1], 2),
    CI_upper = round(interval[2], 2),
    P_value = signif(estimate[["Pr(>|z|)"]], 3),
    N = nrow(model_data),
    row.names = NULL
  )
}
