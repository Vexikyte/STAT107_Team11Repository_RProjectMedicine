# -----------------------------------------
# Demographic plots and summaries
# -----------------------------------------

# Makes a scatterplot comparing two numerical variables.
# Input a dataset, two variables, and their display labels.
# Outputs a scatterplot with a fitted regression line.

plot_demographic_scatter <- function(data, x, y, x_label, y_label) {
  
  x_values <- data[[x]]
  y_values <- data[[y]]
  
  plot(
    x_values, y_values,
    main = paste(y_label, "vs.", x_label),
    xlab = x_label,
    ylab = y_label,
    pch = 16,
    cex = 0.5,
    col = "steelblue"
  )
  
  model <- lm(y_values ~ x_values)
  abline(model, col = "red", lwd = 2)
}


# Makes a boxplot comparing a numerical variable across demographic groups.
# Input a dataset, category, measurement, and their display labels.
# Horizontal is defaulted to FALSE.
# Outputs a boxplot comparing the different groups.

plot_demographic_box <- function(data, category, measurement,
                                 category_label, measurement_label,
                                 horizontal = FALSE) {
  
  if (horizontal) {
    old_mar <- par("mar")
    par(mar = c(5, 12, 4, 2))
    
    boxplot(
      data[[measurement]] ~ data[[category]],
      horizontal = TRUE,
      las = 1,
      main = paste(measurement_label, "by", category_label),
      xlab = measurement_label,
      ylab = "",
      col = "lightblue"
    )
    
    par(mar = old_mar)
    
  } else {
    boxplot(
      data[[measurement]] ~ data[[category]],
      main = paste(measurement_label, "by", category_label),
      xlab = category_label,
      ylab = measurement_label,
      col = "lightblue"
    )
  }
}


# Summarizes a numerical measurement across demographic groups.
# Input a dataset, category, and measurement.
# Outputs a data frame containing the count, mean, and median for each group.

demographic_group_summary <- function(data, category, measurement) {
  
  groups <- unique(data[[category]])
  groups <- groups[!is.na(groups)]
  
  results <- lapply(groups, function(group) {
    values <- data[[measurement]][data[[category]] == group]
    values <- values[!is.na(values)]
    
    data.frame(
      Group = group,
      Count = length(values),
      Mean = if (length(values) > 0) round(mean(values), 2) else NA_real_,
      Median = if (length(values) > 0) round(median(values), 2) else NA_real_
    )
  })
  
  return(do.call(rbind, results))
}


# -----------------------------------------
# Regression models
# -----------------------------------------

# Prepares the dataset for the regression models.
# Input a dataset, measurement, and any additional variables.
# Removes rows with missing values in the selected variables.
# Outputs a dataset containing the participants used in the models.

prepare_model_data <- function(data, measurement, extra = character(0)) {
  
  columns <- unique(c(
    measurement,
    "back_pain",
    "age_years",
    "bmi",
    "sex",
    "race_ethnicity",
    extra
  ))
  
  model_data <- data[, columns]
  model_data <- na.omit(model_data)
  model_data <- droplevels(model_data)
  
  model_data$back_pain <- factor(
    model_data$back_pain,
    levels = c("No", "Yes")
  )
  
  return(model_data)
}


# Compares three regression models using the same participants.
# Input a dataset and the measurement to examine.
# Compares symptoms, demographics, and both combined.
# Outputs a comparison table, ANOVA test, and the regression models.

compare_demographic_models <- function(data, measurement) {
  
  model_data <- prepare_model_data(data, measurement)
  
  pain_model <- lm(
    reformulate("back_pain", measurement),
    data = model_data
  )
  
  demo_model <- lm(
    reformulate(c("age_years", "bmi", "sex", "race_ethnicity"),
                measurement),
    data = model_data
  )
  
  both_model <- lm(
    reformulate(c("back_pain", "age_years", "bmi", "sex", "race_ethnicity"),
                measurement),
    data = model_data
  )
  
  comparison <- data.frame(
    Model = c("Symptoms only", "Demographics only", "Both"),
    N = nrow(model_data),
    Adjusted_R2 = round(c(
      summary(pain_model)$adj.r.squared,
      summary(demo_model)$adj.r.squared,
      summary(both_model)$adj.r.squared
    ), 4)
  )
  
  print(comparison)
  
  cat("\nDoes adding reported symptoms improve the demographic model?\n")
  anova(demo_model, both_model)
  
  return(list(
    pain = pain_model,
    demographics = demo_model,
    combined = both_model,
    comparison = comparison,
    data = model_data
  ))
}