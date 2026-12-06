# ====================================

# 07_funct_DemographicEDA.R
# All the functions we use in 20_DemographicEDA.Rmd to compare demographics
# (age, sex, race/ethnicity and BMI) with reported prolonged pain or
# stiffness and the spinal measurements.

# ====================================


# add_demographic_groups()
# What it does: Splits age and BMI into groups so we can compare them like
#   categories. We use the same cutoffs as 30_DemographicAnalysis.Rmd.
# Inputs:
#   data - our cleaned data from 12_DataSaving.RData
# Outputs: The same data with two new columns added:
#   age_group - 20-29, 30-39, 40-49, 50-59 or 60-69
#   bmi_group - Under 18.5, 18.5-24.9, 25-29.9 or 30+
add_demographic_groups <- function(data) {
  data$age_group <- cut(
    data$age_years,
    breaks = c(20, 30, 40, 50, 60, 70),
    labels = c("20-29", "30-39", "40-49", "50-59", "60-69"),
    right = FALSE
  )

  data$bmi_group <- cut(
    data$bmi,
    breaks = c(-Inf, 18.5, 25, 30, Inf),
    labels = c("Under 18.5", "18.5-24.9", "25-29.9", "30+"),
    right = FALSE
  )

  return(data)
}


# pain_rate_by_group()
# What it does: Finds how many people in each group said Yes to prolonged
#   pain or stiffness, and what percent that is.
# Inputs:
#   data  - the dataset
#   group - the demographic column we're splitting people by (in quotes)
# Outputs: A table with each group's total, how many said Yes, and the
#   percent who said Yes. People missing the group or the answer are left out.
pain_rate_by_group <- function(data, group) {
  data <- data[!is.na(data[[group]]) & !is.na(data$back_pain), ]
  counts <- table(data[[group]], data$back_pain)

  data.frame(
    Group = rownames(counts),
    Total = as.vector(rowSums(counts)),
    Reported_Pain = as.vector(counts[, "Yes"]),
    Percent_Pain = round(100 * as.vector(counts[, "Yes"]) / as.vector(rowSums(counts)), 1),
    row.names = NULL
  )
}


# plot_pain_rate()
# What it does: Makes a bar plot of the percent of people in each group who
#   reported prolonged pain or stiffness.
# Inputs:
#   data  - the dataset
#   group - the demographic column name (in quotes)
#   label - what to call the group in the title
# Outputs: A bar plot with the percent written on top of each bar.
plot_pain_rate <- function(data, group, label) {
  rates <- pain_rate_by_group(data, group)
  old_mar <- par("mar")
  par(mar = c(9, 5, 4, 2))

  bars <- barplot(
    rates$Percent_Pain,
    names.arg = rates$Group,
    main = paste("Reported Pain or Stiffness by", label),
    ylab = "Percent Who Said Yes",
    ylim = c(0, max(rates$Percent_Pain) * 1.2),
    col = "darkred",
    las = 2,
    cex.names = 0.8
  )
  text(bars, rates$Percent_Pain, labels = paste0(rates$Percent_Pain, "%"),
       pos = 3, cex = 0.8)

  par(mar = old_mar)
}


# compare_pain_within_groups()
# What it does: Inside each demographic group, compares the average spinal
#   measurement of people who said Yes to prolonged pain or stiffness with
#   people who said No.
# Inputs:
#   data    - the dataset
#   group   - the demographic column we're splitting people by (in quotes)
#   measure - the measurement column name (in quotes)
# Outputs: A table with each group's mean for the No and Yes groups, how many
#   people are in each, and the difference (Yes minus No) in cm.
compare_pain_within_groups <- function(data, group, measure) {
  data <- data[!is.na(data[[group]]) & !is.na(data$back_pain) &
                 !is.na(data[[measure]]), ]
  groups <- levels(droplevels(factor(data[[group]])))

  results <- lapply(groups, function(g) {
    no_values  <- data[[measure]][data[[group]] == g & data$back_pain == "No"]
    yes_values <- data[[measure]][data[[group]] == g & data$back_pain == "Yes"]

    data.frame(
      Group = g,
      N_No = length(no_values),
      N_Yes = length(yes_values),
      Mean_No = round(mean(no_values), 2),
      Mean_Yes = round(mean(yes_values), 2),
      Difference = round(mean(yes_values) - mean(no_values), 2)
    )
  })

  return(do.call(rbind, results))
}


# plot_pain_within_groups()
# What it does: Makes side-by-side boxplots of a spinal measurement for the
#   No and Yes pain groups inside each demographic group, so we can see if
#   the pain groups still differ once people are the same age, sex or BMI.
# Inputs:
#   data          - the dataset
#   group         - the demographic column name (in quotes)
#   measure       - the measurement column name (in quotes)
#   group_label   - what to call the demographic group in the title
#   measure_label - what to call the measurement on the axis
# Outputs: A boxplot, with No in blue and Yes in red.
plot_pain_within_groups <- function(data, group, measure,
                                    group_label, measure_label) {
  data <- data[!is.na(data[[group]]) & !is.na(data$back_pain), ]
  data[[group]] <- droplevels(factor(data[[group]]))
  n_groups <- nlevels(data[[group]])
  old_mar <- par("mar")
  par(mar = c(9, 5, 4, 2))

  boxplot(
    data[[measure]] ~ data$back_pain + data[[group]],
    main = paste(measure_label, "by Reported Pain and", group_label),
    xlab = "",
    ylab = measure_label,
    col = rep(c("darkred", "lightblue"), n_groups),
    names = rep(levels(data[[group]]), each = 2),
    las = 2,
    cex.axis = 0.75,
    at = rep(seq(1, by = 3, length.out = n_groups), each = 2) + c(0, 1)
  )
  legend("topright", legend = c("Yes", "No"), fill = c("darkred", "lightblue"),
         title = "Reported Pain", cex = 0.8, bg = "white")

  par(mar = old_mar)
}
