# =====================================================
# Test Script for EDA Report Generator
# =====================================================
# This script demonstrates how to use the EDA report generator

# Load the EDA report generator script
source("../eda_report_generator.R")

# =====================================================
# Example 1: Generate report from CSV file
# =====================================================

cat("\n=== Example 1: Generate EDA Report from CSV File ===\n")

# Generate report with default settings
result <- generate_eda_report(
  data_input = "example_dataset.csv",
  output_dir = "../output",
  output_format = "html",
  report_title = "Customer Purchase Analysis - Example Dataset",
  generate_plots = TRUE,
  max_plots = 30
)

cat("\nReport generation completed!\n")
cat("JSON summary:", result$json_path, "\n")
cat("Number of plots generated:", length(result$plot_files), "\n")
cat("Total processing time:", result$elapsed_time, "seconds\n")

# =====================================================
# Example 2: Using individual functions
# =====================================================

cat("\n\n=== Example 2: Using Individual Functions ===\n")

# Load data
data <- load_data("example_dataset.csv")

# Analyze data types
col_types <- analyze_data_types(data)

# Check missingness
missingness <- check_missingness(data)

# Compute summary statistics
summary_stats <- compute_summary_stats(data, col_types)

# Calculate correlations
correlations <- calculate_correlations(data, col_types)

# Detect data quality issues
quality_flags <- detect_data_quality_issues(data, col_types, summary_stats, missingness)

# Generate insights
insights <- generate_insights(data, col_types, summary_stats, correlations, quality_flags)

# Print insights
cat("\n--- Key Insights ---\n")
for (i in seq_along(insights)) {
  cat(paste0(i, ". ", insights[[i]], "\n"))
}

# =====================================================
# Example 3: Generate report from data frame
# =====================================================

cat("\n\n=== Example 3: Generate Report from Data Frame ===\n")

# Create a sample data frame
set.seed(42)
sample_df <- data.frame(
  feature_a = rnorm(100, mean = 50, sd = 10),
  feature_b = rnorm(100, mean = 100, sd = 20),
  feature_c = sample(c("A", "B", "C"), 100, replace = TRUE),
  feature_d = sample(c(TRUE, FALSE), 100, replace = TRUE),
  feature_e = rnorm(100, mean = 75, sd = 15)
)

# Add some missing values
sample_df$feature_a[sample(1:100, 10)] <- NA
sample_df$feature_c[sample(1:100, 5)] <- NA

# Generate report
result2 <- generate_eda_report(
  data_input = sample_df,
  output_dir = "../output/sample_report",
  output_format = "html",
  report_title = "Synthetic Dataset Analysis",
  generate_plots = TRUE
)

cat("\nSecond report generation completed!\n")

# =====================================================
# Example 4: Export only JSON (no plots or report)
# =====================================================

cat("\n\n=== Example 4: Export JSON Summary Only ===\n")

# Load and analyze data
data <- load_data("example_dataset.csv")
col_types <- analyze_data_types(data)
missingness <- check_missingness(data)
summary_stats <- compute_summary_stats(data, col_types)
correlations <- calculate_correlations(data, col_types)
quality_flags <- detect_data_quality_issues(data, col_types, summary_stats, missingness)

# Export JSON only
json_path <- export_json_summary(
  data = data,
  col_types = col_types,
  summary_stats = summary_stats,
  missingness = missingness,
  correlations = correlations,
  quality_flags = quality_flags,
  output_path = "../output/quick_summary.json"
)

cat("\nJSON summary exported to:", json_path, "\n")

cat("\n\n=== All Examples Completed Successfully! ===\n")
