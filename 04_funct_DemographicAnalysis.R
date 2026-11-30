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


# Estimates prediction error using cross-validation.
# Input a dataset, regression formula, and number of folds.
# Folds is defaulted to 5.
# Outputs the root mean squared error (RMSE).

cv_rmse <- function(data, formula, folds = 5) {
  
  fold_id <- sample(rep(1:folds, length.out = nrow(data)))
  errors <- c()
  response <- all.vars(formula)[1]
  
  for (i in 1:folds) {
    train <- data[fold_id != i, ]
    test <- data[fold_id == i, ]
    
    model <- lm(formula, data = train)
    predicted <- predict(model, newdata = test)
    
    errors <- c(errors, (test[[response]] - predicted)^2)
  }
  
  return(sqrt(mean(errors)))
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
    ), 4),
    CV_RMSE = round(c(
      cv_rmse(model_data, formula(pain_model)),
      cv_rmse(model_data, formula(demo_model)),
      cv_rmse(model_data, formula(both_model))
    ), 3)
  )
  
  print(comparison)
  
  cat("\nDoes adding reported symptoms improve the demographic model?\n")
  print(anova(demo_model, both_model))
  
  return(list(
    pain = pain_model,
    demographics = demo_model,
    combined = both_model,
    comparison = comparison,
    data = model_data
  ))
}


# Displays diagnostic plots for a regression model.
# Input a fitted regression model.
# Outputs a residual plot and a normal Q-Q plot.

plot_demographic_diagnostics <- function(model) {
  
  old_layout <- par("mfrow")
  par(mfrow = c(1, 2))
  
  plot(model, which = 1)
  plot(model, which = 2)
  
  par(mfrow = old_layout)
}


# -----------------------------------------
# Sensitivity analysis
# -----------------------------------------

# Checks whether adding height changes the regression model.
# Input a dataset and the measurement to examine.
# Outputs a comparison table for the models with and without height.

check_height_adjustment <- function(data, measurement) {
  
  model_data <- prepare_model_data(data, measurement, "height_cm")
  
  model1 <- lm(
    reformulate(c("back_pain", "age_years", "bmi", "sex", "race_ethnicity"),
                measurement),
    data = model_data
  )
  
  model2 <- lm(
    reformulate(c("back_pain", "age_years", "bmi", "sex", "race_ethnicity",
                  "height_cm"), measurement),
    data = model_data
  )
  
  results <- data.frame(
    Model = c("Without height", "With height"),
    N = nrow(model_data),
    Adjusted_R2 = round(c(
      summary(model1)$adj.r.squared,
      summary(model2)$adj.r.squared
    ), 4),
    Pain_Coefficient = round(c(
      coef(model1)["back_painYes"],
      coef(model2)["back_painYes"]
    ), 3)
  )
  
  print(results)
  
  return(results)
}


# Checks whether removing the highest 1% of BMI values changes the results.
# Input a dataset and the measurement to examine.
# Outputs a comparison table for the two regression models.

check_high_bmi <- function(data, measurement) {
  
  model_data <- prepare_model_data(data, measurement)
  
  cutoff <- quantile(model_data$bmi, 0.99)
  filtered_data <- model_data[model_data$bmi <= cutoff, ]
  
  model_formula <- reformulate(
    c("back_pain", "age_years", "bmi", "sex", "race_ethnicity"),
    measurement
  )
  
  model1 <- lm(model_formula, data = model_data)
  model2 <- lm(model_formula, data = filtered_data)
  
  results <- data.frame(
    Sample = c("All valid BMI", "Exclude top 1% BMI"),
    N = c(nrow(model_data), nrow(filtered_data)),
    Adjusted_R2 = round(c(
      summary(model1)$adj.r.squared,
      summary(model2)$adj.r.squared
    ), 4),
    Pain_Coefficient = round(c(
      coef(model1)["back_painYes"],
      coef(model2)["back_painYes"]
    ), 3)
  )
  
  cat("BMI cutoff for sensitivity check:", round(cutoff, 2), "\n")
  print(results)
  
  return(results)
}


# -----------------------------------------
# Logistic regression models
# -----------------------------------------

# Compares logistic regression models for occiput-to-wall measurements.
# Input a dataset containing occiput-to-wall measurements.
# Separates participants into two groups using a 0.05 cm cutoff.
# Outputs the logistic models, model comparison, and odds ratio.

compare_occiput_models <- function(data) {
  
  model_data <- prepare_model_data(data, "occiput_wall_cm")
  
  model_data$wall_positive <- ifelse(
    model_data$occiput_wall_cm > 0.05, 1, 0
  )
  
  cat("Occiput-to-wall groups (0.05 cm or less vs greater than 0.05 cm):\n")
  print(table(model_data$wall_positive))
  
  demo_model <- glm(
    wall_positive ~ age_years + bmi + sex + race_ethnicity,
    data = model_data,
    family = binomial()
  )
  
  both_model <- glm(
    wall_positive ~ back_pain + age_years + bmi + sex + race_ethnicity,
    data = model_data,
    family = binomial()
  )
  
  cat("\nAIC for each logistic model (lower is better):\n")
  print(AIC(demo_model, both_model))
  
  cat("\nDoes adding symptom screening improve the model?\n")
  print(anova(demo_model, both_model, test = "Chisq"))
  
  coefficients <- summary(both_model)$coefficients
  
  estimate <- coefficients["back_painYes", "Estimate"]
  standard_error <- coefficients["back_painYes", "Std. Error"]
  
  lower <- exp(estimate - 1.96 * standard_error)
  odds <- exp(estimate)
  upper <- exp(estimate + 1.96 * standard_error)
  
  odds_ratio <- c(
    Lower_95 = lower,
    Odds_Ratio = odds,
    Upper_95 = upper
  )
  
  cat("\nExploratory odds ratio for symptom screening (Yes vs No):\n")
  print(round(odds_ratio, 3))
  
  return(list(
    demographics = demo_model,
    combined = both_model,
    n = nrow(model_data)
  ))
}