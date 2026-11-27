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