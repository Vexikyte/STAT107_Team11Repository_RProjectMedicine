
# 06_funct_RegionAnalysis.R

# Need to extend this later with parameter explanations.

# Prepare data for anatomical region analysis
prepare_region_data <- function(data, regions) {
  
  screen_yes <- !is.na(data$back_pain) & data$back_pain == "Yes"
  complete_regions <- complete.cases(data[, regions])
  region_data <- data[screen_yes & complete_regions, ]
  region_data[regions] <- lapply(region_data[regions], as.integer)
  
  return(region_data)
}


# Fit multiple linear regression models
fit_region_models <- function(data, regions, measurements) {
  
  models <- lapply(measurements, function(variable) {
    
    model_data <- data[complete.cases(data[, c(regions, variable)]), ]
    
    formula <- as.formula(paste(variable, "~", paste(regions, collapse = " + ")))
    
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
  
  correlations <- cor(data[, regions], use = "complete.obs")
  
  return(round(correlations, 3))
}


# Add the number of reported anatomical regions
add_region_count <- function(data, regions) {
  
  if (!all(regions %in% names(data))) {
    stop("One or more regional variables are missing from the dataset.")
  }
  
  if (anyNA(data[, regions])) {
    stop("Region count requires complete responses across all regions.")
  }
  
  data$region_count <- rowSums(data[, regions])
  
  return(data)
}


# Prepare complete data for a region-count analysis
prepare_region_count_data <- function(data, measurement) {
  
  columns <- c("region_count", measurement)
  
  model_data <- data[
    complete.cases(data[, columns]),
    columns
  ]
  
  model_data$region_count <- as.integer(model_data$region_count)
  
  if (length(unique(model_data$region_count)) < 2) {
    stop(paste("Insufficient region-count groups for", measurement))
  }
  
  return(model_data)
}


# Calculate Spearman correlations between region count and measurements
test_region_count_spearman <- function(data, measurements) {
  
  results <- lapply(measurements, function(measurement) {
    
    model_data <- prepare_region_count_data(data, measurement)
    
    test <- cor.test(
      model_data$region_count,
      model_data[[measurement]],
      method = "spearman",
      exact = FALSE
    )
    
    data.frame(
      measurement = measurement,
      N = nrow(model_data),
      rho = unname(test$estimate),
      p_value = test$p.value
    )
  })
  
  results <- do.call(rbind, results)
  
  # Adjust across the three measurement tests
  results$Adjusted_P_Value <- p.adjust(
    results$p_value,
    method = "holm"
  )
  
  return(results)
}


# Compare mobility measurements across region-count groups
test_region_count_anova <- function(data, measurements) {
  
  results <- lapply(measurements, function(measurement) {
    
    model_data <- prepare_region_count_data(data, measurement)
    
    model_data$region_group <- factor(model_data$region_count)
    
    test <- oneway.test(
      model_data[[measurement]] ~ model_data$region_group,
      var.equal = FALSE
    )
    
    data.frame(
      measurement = measurement,
      N = nrow(model_data),
      groups = nlevels(droplevels(model_data$region_group)),
      F_statistic = unname(test$statistic),
      df_between = unname(test$parameter[1]),
      df_within = unname(test$parameter[2]),
      p_value = test$p.value
    )
  })
  
  results <- do.call(rbind, results)
  
  # Adjust across the three measurement tests
  results$Adjusted_P_Value <- p.adjust(results$p_value, method = "holm")
  
  return(results)
}


# Summarize measurements within each region-count group
summarize_region_count <- function(data, measurements) {
  
  results <- lapply(measurements, function(measurement) {
    model_data <- prepare_region_count_data(data, measurement)
    groups <- sort(unique(model_data$region_count))
    summaries <- lapply(groups, function(group) {
      values <- model_data[[measurement]][
        model_data$region_count == group
      ]
      
      data.frame(
        measurement = measurement,
        region_count = group,
        N = length(values),
        Mean = mean(values),
        Median = median(values),
        SD = sd(values)
      )
    })
    
    do.call(rbind, summaries)
  })
  return(do.call(rbind, results))
}


















