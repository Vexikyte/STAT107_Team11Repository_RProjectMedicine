
# 06_funct_RegionAnalysis.R

# Need to extend this later with parameter explanations.

# Prepare data for anatomical region analysis
prepare_region_data <- function(data, regions) {
  
  screen_yes <- !is.na(data$back_pain) &
    data$back_pain == "Yes"
  
  complete_regions <- complete.cases(data[, regions])
  
  region_data <- data[screen_yes & complete_regions, ]
  
  region_data[regions] <- lapply(
    region_data[regions],
    as.integer
  )
  
  return(region_data)
}


# Fit multiple linear regression models
fit_region_models <- function(data, regions, measurements) {
  
  models <- lapply(measurements, function(variable) {
    
    model_data <- data[
      complete.cases(data[, c(regions, variable)]),
    ]
    
    formula <- as.formula(
      paste(variable, "~", paste(regions, collapse = " + "))
    )
    
    lm(formula, data = model_data)
  })
  
  names(models) <- measurements
  
  return(models)
}


# Extract regional coefficients and statistical results
extract_region_results <- function(models, regions) {
  
  results <- lapply(names(models), function(variable) {
    
    model <- models[[variable]]
    coefficients <- summary(model)$coefficients
    intervals <- confint(model)
    
    data.frame(
      measurement = variable,
      region = regions,
      estimate = coefficients[regions, "Estimate"],
      std_error = coefficients[regions, "Std. Error"],
      ci_Lower = intervals[regions, 1],
      ci_Upper = intervals[regions, 2],
      p_value = coefficients[regions, "Pr(>|t|)"]
    )
  })
  
  results <- do.call(rbind, results)
  
  # Holm adjustment across all regional coefficients
  results$Adjusted_P_Value <- p.adjust(
    results$p_value,
    method = "holm"
  )
  
  return(results)
}


# Plot regression diagnostic panels
plot_region_diagnostics <- function(models) {
  
  old_par <- par(no.readonly = TRUE)
  on.exit(par(old_par))
  
  for (variable in names(models)) {
    
    cat("\nDiagnostics:", variable, "\n")
    
    par(mfrow = c(2, 2))
    plot(models[[variable]])
  }
}


# Calculate correlations between anatomical region indicators
calculate_region_correlations <- function(data, regions) {
  
  correlations <- cor(
    data[, regions],
    use = "complete.obs"
  )
  
  return(round(correlations, 3))
}
