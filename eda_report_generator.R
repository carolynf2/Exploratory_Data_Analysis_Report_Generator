# =====================================================
# EDA Report Generator
# =====================================================
# Automatically generates comprehensive exploratory data analysis reports
# with statistics, visualizations, and insights.

# Load required packages
library(readr)
library(dplyr)
library(ggplot2)
library(skimr)
library(corrplot)
library(rmarkdown)
library(tidyr)
library(jsonlite)

# =====================================================
# DATA LOADING FUNCTIONS
# =====================================================

#' Load data from file or accept data frame
#'
#' @param data_input Either a file path (CSV/TSV) or a data frame
#' @param delimiter Delimiter for file reading (default: auto-detect)
#' @return A data frame
load_data <- function(data_input, delimiter = NULL) {
  tryCatch({
    if (is.character(data_input)) {
      # It's a file path
      if (!file.exists(data_input)) {
        stop(paste("File not found:", data_input))
      }

      # Auto-detect delimiter if not specified
      if (is.null(delimiter)) {
        # Check file extension
        ext <- tolower(tools::file_ext(data_input))
        if (ext == "tsv") {
          delimiter <- "\t"
        } else {
          delimiter <- ","
        }
      }

      # Read file
      if (delimiter == "\t") {
        data <- read_tsv(data_input, show_col_types = FALSE)
      } else {
        data <- read_csv(data_input, show_col_types = FALSE)
      }

      message(paste("Successfully loaded", nrow(data), "rows and", ncol(data), "columns"))
      return(as.data.frame(data))

    } else if (is.data.frame(data_input)) {
      message(paste("Using provided data frame with", nrow(data_input), "rows and", ncol(data_input), "columns"))
      return(as.data.frame(data_input))

    } else {
      stop("data_input must be either a file path or a data frame")
    }
  }, error = function(e) {
    stop(paste("Error loading data:", e$message))
  })
}

# =====================================================
# DATA TYPE DETECTION
# =====================================================

#' Analyze and categorize column data types
#'
#' @param data A data frame
#' @return A list with categorized column names by type
analyze_data_types <- function(data) {
  col_types <- list(
    numeric = c(),
    categorical = c(),
    datetime = c(),
    text = c(),
    logical = c()
  )

  for (col in names(data)) {
    col_data <- data[[col]]

    # Check for logical
    if (is.logical(col_data)) {
      col_types$logical <- c(col_types$logical, col)
    }
    # Check for datetime
    else if (inherits(col_data, c("Date", "POSIXct", "POSIXlt"))) {
      col_types$datetime <- c(col_types$datetime, col)
    }
    # Check for numeric
    else if (is.numeric(col_data)) {
      col_types$numeric <- c(col_types$numeric, col)
    }
    # Check for character/factor
    else if (is.character(col_data) || is.factor(col_data)) {
      # Distinguish between categorical and text
      non_missing <- col_data[!is.na(col_data)]
      if (length(non_missing) > 0) {
        unique_count <- length(unique(non_missing))
        total_count <- length(non_missing)

        # If unique ratio < 0.5 and < 50 unique values, treat as categorical
        if (unique_count < 50 && (unique_count / total_count) < 0.5) {
          col_types$categorical <- c(col_types$categorical, col)
        } else {
          # Try to detect if it might be a datetime string
          sample_vals <- head(non_missing, 100)
          datetime_like <- sum(grepl("\\d{4}-\\d{2}-\\d{2}|\\d{2}/\\d{2}/\\d{4}", sample_vals)) / length(sample_vals)

          if (datetime_like > 0.8) {
            col_types$datetime <- c(col_types$datetime, col)
          } else {
            col_types$text <- c(col_types$text, col)
          }
        }
      } else {
        col_types$text <- c(col_types$text, col)
      }
    }
  }

  message(paste("Data types detected:",
                length(col_types$numeric), "numeric,",
                length(col_types$categorical), "categorical,",
                length(col_types$datetime), "datetime,",
                length(col_types$text), "text,",
                length(col_types$logical), "logical"))

  return(col_types)
}

# =====================================================
# MISSINGNESS ANALYSIS
# =====================================================

#' Check for missing values and analyze patterns
#'
#' @param data A data frame
#' @return A list with missingness statistics
check_missingness <- function(data) {
  n_rows <- nrow(data)

  missingness <- lapply(names(data), function(col) {
    missing_count <- sum(is.na(data[[col]]))
    missing_percent <- (missing_count / n_rows) * 100

    list(
      column = col,
      missing_count = missing_count,
      missing_percent = round(missing_percent, 2)
    )
  })

  names(missingness) <- names(data)

  # Identify problematic columns
  all_missing <- sapply(missingness, function(x) x$missing_percent == 100)
  high_missing <- sapply(missingness, function(x) x$missing_percent > 50 & x$missing_percent < 100)

  result <- list(
    by_column = missingness,
    all_missing_columns = names(data)[all_missing],
    high_missing_columns = names(data)[high_missing],
    total_missing_cells = sum(is.na(data)),
    total_cells = n_rows * ncol(data)
  )

  message(paste("Missingness check:",
                length(result$all_missing_columns), "all-missing columns,",
                length(result$high_missing_columns), "high-missing columns (>50%)"))

  return(result)
}

# =====================================================
# SUMMARY STATISTICS
# =====================================================

#' Compute comprehensive summary statistics
#'
#' @param data A data frame
#' @param col_types Column type categorization from analyze_data_types()
#' @return A list with summary statistics
compute_summary_stats <- function(data, col_types) {
  stats <- list(
    numeric = list(),
    categorical = list(),
    datetime = list()
  )

  # Numeric summaries
  for (col in col_types$numeric) {
    col_data <- data[[col]][!is.na(data[[col]])]
    if (length(col_data) > 0) {
      stats$numeric[[col]] <- list(
        count = length(col_data),
        mean = round(mean(col_data), 3),
        median = round(median(col_data), 3),
        sd = round(sd(col_data), 3),
        min = round(min(col_data), 3),
        max = round(max(col_data), 3),
        q25 = round(quantile(col_data, 0.25), 3),
        q75 = round(quantile(col_data, 0.75), 3),
        skewness = round(moments::skewness(col_data), 3),
        zeros = sum(col_data == 0)
      )
    }
  }

  # Categorical summaries
  for (col in col_types$categorical) {
    col_data <- data[[col]][!is.na(data[[col]])]
    if (length(col_data) > 0) {
      freq_table <- table(col_data)
      top_5 <- head(sort(freq_table, decreasing = TRUE), 5)

      stats$categorical[[col]] <- list(
        count = length(col_data),
        unique = length(unique(col_data)),
        top_categories = as.list(top_5),
        mode = names(top_5)[1],
        mode_freq = as.numeric(top_5[1])
      )
    }
  }

  # Datetime summaries
  for (col in col_types$datetime) {
    col_data <- data[[col]][!is.na(data[[col]])]
    if (length(col_data) > 0) {
      if (is.character(col_data)) {
        col_data <- as.Date(col_data)
      }
      stats$datetime[[col]] <- list(
        count = length(col_data),
        min_date = as.character(min(col_data)),
        max_date = as.character(max(col_data)),
        range_days = as.numeric(difftime(max(col_data), min(col_data), units = "days"))
      )
    }
  }

  message(paste("Summary statistics computed for",
                length(stats$numeric), "numeric,",
                length(stats$categorical), "categorical,",
                length(stats$datetime), "datetime variables"))

  return(stats)
}

# =====================================================
# CORRELATION ANALYSIS
# =====================================================

#' Calculate correlation matrix and identify top correlations
#'
#' @param data A data frame
#' @param col_types Column type categorization
#' @param top_n Number of top correlations to report (default: 10)
#' @return A list with correlation results
calculate_correlations <- function(data, col_types, top_n = 10) {
  if (length(col_types$numeric) < 2) {
    message("Not enough numeric variables for correlation analysis")
    return(list(
      matrix = NULL,
      top_positive = list(),
      top_negative = list(),
      message = "Less than 2 numeric variables available"
    ))
  }

  # Select only numeric columns with non-zero variance
  numeric_data <- data[, col_types$numeric, drop = FALSE]
  numeric_data <- numeric_data[, sapply(numeric_data, function(x) sd(x, na.rm = TRUE) > 0), drop = FALSE]

  if (ncol(numeric_data) < 2) {
    return(list(
      matrix = NULL,
      top_positive = list(),
      top_negative = list(),
      message = "Not enough numeric variables with non-zero variance"
    ))
  }

  # Compute correlation matrix
  cor_matrix <- cor(numeric_data, use = "pairwise.complete.obs")

  # Extract top correlations (excluding diagonal)
  cor_long <- data.frame(
    var1 = rep(rownames(cor_matrix), each = ncol(cor_matrix)),
    var2 = rep(colnames(cor_matrix), times = nrow(cor_matrix)),
    correlation = as.vector(cor_matrix)
  ) %>%
    filter(var1 != var2) %>%
    distinct(correlation, .keep_all = TRUE) %>%
    arrange(desc(abs(correlation)))

  # Top positive correlations
  top_pos <- cor_long %>%
    filter(correlation > 0) %>%
    head(top_n) %>%
    mutate(correlation = round(correlation, 3))

  # Top negative correlations
  top_neg <- cor_long %>%
    filter(correlation < 0) %>%
    arrange(correlation) %>%
    head(top_n) %>%
    mutate(correlation = round(correlation, 3))

  message(paste("Correlation analysis completed for", ncol(numeric_data), "numeric variables"))

  return(list(
    matrix = cor_matrix,
    top_positive = top_pos,
    top_negative = top_neg,
    numeric_data = numeric_data
  ))
}

# Add moments package check
if (!requireNamespace("moments", quietly = TRUE)) {
  message("Note: 'moments' package not installed. Skewness calculation will be skipped.")
}

# =====================================================
# VISUALIZATION FUNCTIONS
# =====================================================

#' Generate univariate plots for all variables
#'
#' @param data A data frame
#' @param col_types Column type categorization
#' @param output_dir Directory to save plots (default: "output")
#' @param max_plots Maximum number of plots to generate per type (default: 30)
#' @return A list of plot file paths
generate_univariate_plots <- function(data, col_types, output_dir = "output", max_plots = 30) {
  if (!dir.exists(output_dir)) {
    dir.create(output_dir, recursive = TRUE)
  }

  plot_files <- list()

  # Numeric variables - histograms with density and boxplots
  if (length(col_types$numeric) > 0) {
    num_cols <- head(col_types$numeric, max_plots)
    for (col in num_cols) {
      # Skip if all missing
      if (all(is.na(data[[col]]))) next

      # Histogram with density
      tryCatch({
        p_hist <- ggplot(data, aes(x = .data[[col]])) +
          geom_histogram(aes(y = after_stat(density)), bins = 30, fill = "steelblue", alpha = 0.7) +
          geom_density(color = "darkred", linewidth = 1) +
          theme_minimal() +
          labs(title = paste("Distribution of", col),
               x = col, y = "Density")

        filename <- file.path(output_dir, paste0("hist_", make.names(col), ".png"))
        ggsave(filename, p_hist, width = 6, height = 4, dpi = 100)
        plot_files[[paste0("hist_", col)]] <- filename
      }, error = function(e) {
        message(paste("Could not create histogram for", col, ":", e$message))
      })

      # Boxplot
      tryCatch({
        p_box <- ggplot(data, aes(y = .data[[col]])) +
          geom_boxplot(fill = "lightblue", outlier.color = "red") +
          theme_minimal() +
          labs(title = paste("Boxplot of", col),
               y = col)

        filename <- file.path(output_dir, paste0("box_", make.names(col), ".png"))
        ggsave(filename, p_box, width = 4, height = 5, dpi = 100)
        plot_files[[paste0("box_", col)]] <- filename
      }, error = function(e) {
        message(paste("Could not create boxplot for", col, ":", e$message))
      })
    }
  }

  # Categorical variables - bar charts
  if (length(col_types$categorical) > 0) {
    cat_cols <- head(col_types$categorical, max_plots)
    for (col in cat_cols) {
      if (all(is.na(data[[col]]))) next

      tryCatch({
        # Limit to top 15 categories for readability
        top_cats <- data %>%
          filter(!is.na(.data[[col]])) %>%
          count(.data[[col]]) %>%
          arrange(desc(n)) %>%
          head(15)

        p_bar <- ggplot(top_cats, aes(x = reorder(.data[[col]], n), y = n)) +
          geom_bar(stat = "identity", fill = "coral") +
          coord_flip() +
          theme_minimal() +
          labs(title = paste("Frequency of", col),
               x = col, y = "Count")

        filename <- file.path(output_dir, paste0("bar_", make.names(col), ".png"))
        ggsave(filename, p_bar, width = 6, height = 5, dpi = 100)
        plot_files[[paste0("bar_", col)]] <- filename
      }, error = function(e) {
        message(paste("Could not create bar chart for", col, ":", e$message))
      })
    }
  }

  # Correlation heatmap
  if (length(col_types$numeric) >= 2) {
    tryCatch({
      numeric_data <- data[, col_types$numeric, drop = FALSE]
      numeric_data <- numeric_data[, sapply(numeric_data, function(x) sd(x, na.rm = TRUE) > 0), drop = FALSE]

      if (ncol(numeric_data) >= 2) {
        # Limit to first 30 variables for readability
        if (ncol(numeric_data) > 30) {
          numeric_data <- numeric_data[, 1:30]
        }

        cor_matrix <- cor(numeric_data, use = "pairwise.complete.obs")

        filename <- file.path(output_dir, "correlation_heatmap.png")
        png(filename, width = 800, height = 800)
        corrplot(cor_matrix, method = "color", type = "upper",
                 tl.col = "black", tl.srt = 45,
                 addCoef.col = if(ncol(cor_matrix) <= 10) "black" else NULL,
                 number.cex = 0.7)
        dev.off()
        plot_files[["correlation_heatmap"]] <- filename
      }
    }, error = function(e) {
      message(paste("Could not create correlation heatmap:", e$message))
    })
  }

  message(paste("Generated", length(plot_files), "plots in", output_dir))

  return(plot_files)
}

# =====================================================
# DATA QUALITY CHECKS
# =====================================================

#' Detect various data quality issues
#'
#' @param data A data frame
#' @param col_types Column type categorization
#' @param summary_stats Summary statistics from compute_summary_stats()
#' @param missingness Missingness info from check_missingness()
#' @return A list of quality flags
detect_data_quality_issues <- function(data, col_types, summary_stats, missingness) {
  flags <- list()

  # Check for all-missing columns
  if (length(missingness$all_missing_columns) > 0) {
    flags <- c(flags, paste("WARNING: Found", length(missingness$all_missing_columns),
                           "column(s) with 100% missing values:",
                           paste(missingness$all_missing_columns, collapse = ", ")))
  }

  # Check for high missingness
  if (length(missingness$high_missing_columns) > 0) {
    flags <- c(flags, paste("WARNING: Found", length(missingness$high_missing_columns),
                           "column(s) with >50% missing values:",
                           paste(head(missingness$high_missing_columns, 5), collapse = ", ")))
  }

  # Check for zero variance columns (numeric)
  for (col in col_types$numeric) {
    if (!is.null(summary_stats$numeric[[col]])) {
      if (summary_stats$numeric[[col]]$sd == 0 || is.na(summary_stats$numeric[[col]]$sd)) {
        flags <- c(flags, paste("WARNING:", col, "has zero or near-zero variance"))
      }
    }
  }

  # Check for potential outliers (IQR method)
  for (col in col_types$numeric) {
    if (!is.null(summary_stats$numeric[[col]])) {
      q25 <- summary_stats$numeric[[col]]$q25
      q75 <- summary_stats$numeric[[col]]$q75
      iqr <- q75 - q25

      if (iqr > 0) {
        lower_bound <- q25 - 3 * iqr
        upper_bound <- q75 + 3 * iqr
        col_data <- data[[col]][!is.na(data[[col]])]
        outliers <- sum(col_data < lower_bound | col_data > upper_bound)

        if (outliers > 0) {
          outlier_pct <- round((outliers / length(col_data)) * 100, 1)
          if (outlier_pct > 1) {
            flags <- c(flags, paste("INFO:", col, "has", outliers, "potential outliers (",
                                   outlier_pct, "%)"))
          }
        }
      }
    }
  }

  # Check for highly skewed distributions
  for (col in col_types$numeric) {
    if (!is.null(summary_stats$numeric[[col]]) && !is.null(summary_stats$numeric[[col]]$skewness)) {
      skew <- summary_stats$numeric[[col]]$skewness
      if (abs(skew) > 2) {
        flags <- c(flags, paste("INFO:", col, "is highly skewed (skewness =",
                               round(skew, 2), ")"))
      }
    }
  }

  # Check for single-category variables
  for (col in col_types$categorical) {
    if (!is.null(summary_stats$categorical[[col]])) {
      if (summary_stats$categorical[[col]]$unique == 1) {
        flags <- c(flags, paste("WARNING:", col, "has only one unique value (constant)"))
      }
    }
  }

  message(paste("Quality check completed:", length(flags), "issues detected"))

  return(flags)
}

# =====================================================
# INSIGHT GENERATION
# =====================================================

#' Generate moderate-level insights from data analysis
#'
#' @param data A data frame
#' @param col_types Column type categorization
#' @param summary_stats Summary statistics
#' @param correlations Correlation analysis results
#' @param quality_flags Data quality flags
#' @return A list of insight strings
generate_insights <- function(data, col_types, summary_stats, correlations, quality_flags) {
  insights <- list()

  # Dataset overview
  insights <- c(insights, paste("Dataset contains", nrow(data), "observations and",
                               ncol(data), "variables"))

  # Data type summary
  type_summary <- paste0(
    length(col_types$numeric), " numeric, ",
    length(col_types$categorical), " categorical, ",
    length(col_types$datetime), " datetime, ",
    length(col_types$text), " text, ",
    length(col_types$logical), " logical"
  )
  insights <- c(insights, paste("Variable types:", type_summary))

  # Missingness insights
  total_missing_pct <- round((sum(is.na(data)) / (nrow(data) * ncol(data))) * 100, 2)
  if (total_missing_pct > 20) {
    insights <- c(insights, paste("HIGH MISSINGNESS: Overall", total_missing_pct,
                                 "% of data points are missing"))
  } else if (total_missing_pct > 5) {
    insights <- c(insights, paste("Moderate missingness:", total_missing_pct,
                                 "% of data points are missing"))
  } else {
    insights <- c(insights, paste("Low missingness:", total_missing_pct,
                                 "% of data points are missing"))
  }

  # Distribution insights
  for (col in col_types$numeric) {
    if (!is.null(summary_stats$numeric[[col]])) {
      stats <- summary_stats$numeric[[col]]

      # Check for skewness
      if (!is.null(stats$skewness)) {
        if (stats$skewness > 2) {
          insights <- c(insights, paste(col, "shows strong right skew (positive skew =",
                                       round(stats$skewness, 2), ")"))
        } else if (stats$skewness < -2) {
          insights <- c(insights, paste(col, "shows strong left skew (negative skew =",
                                       round(stats$skewness, 2), ")"))
        }
      }

      # Check for zeros
      if (stats$zeros / stats$count > 0.3) {
        zero_pct <- round((stats$zeros / stats$count) * 100, 1)
        insights <- c(insights, paste(col, "contains many zeros (", zero_pct, "%)"))
      }
    }
  }

  # Correlation insights
  if (!is.null(correlations$top_positive) && nrow(correlations$top_positive) > 0) {
    top_cor <- correlations$top_positive[1, ]
    if (top_cor$correlation > 0.7) {
      insights <- c(insights, paste("STRONG POSITIVE CORRELATION detected between",
                                   top_cor$var1, "and", top_cor$var2,
                                   "(r =", top_cor$correlation, ")"))
    } else if (top_cor$correlation > 0.5) {
      insights <- c(insights, paste("Moderate positive correlation between",
                                   top_cor$var1, "and", top_cor$var2,
                                   "(r =", top_cor$correlation, ")"))
    }
  }

  if (!is.null(correlations$top_negative) && nrow(correlations$top_negative) > 0) {
    top_neg_cor <- correlations$top_negative[1, ]
    if (top_neg_cor$correlation < -0.7) {
      insights <- c(insights, paste("STRONG NEGATIVE CORRELATION detected between",
                                   top_neg_cor$var1, "and", top_neg_cor$var2,
                                   "(r =", top_neg_cor$correlation, ")"))
    } else if (top_neg_cor$correlation < -0.5) {
      insights <- c(insights, paste("Moderate negative correlation between",
                                   top_neg_cor$var1, "and", top_neg_cor$var2,
                                   "(r =", top_neg_cor$correlation, ")"))
    }
  }

  # Categorical insights
  for (col in col_types$categorical) {
    if (!is.null(summary_stats$categorical[[col]])) {
      stats <- summary_stats$categorical[[col]]

      # Check for dominance
      if (stats$mode_freq / stats$count > 0.7) {
        dominance_pct <- round((stats$mode_freq / stats$count) * 100, 1)
        insights <- c(insights, paste(col, "is dominated by category '", stats$mode,
                                     "' (", dominance_pct, "% of values)"))
      }

      # Check for high cardinality
      if (stats$unique > 100) {
        insights <- c(insights, paste(col, "has high cardinality with",
                                     stats$unique, "unique categories"))
      }
    }
  }

  # Add quality warnings
  warning_count <- sum(grepl("^WARNING:", quality_flags))
  if (warning_count > 0) {
    insights <- c(insights, paste("DATA QUALITY ALERT:", warning_count,
                                 "warnings detected - see quality flags for details"))
  }

  message(paste("Generated", length(insights), "insights"))

  return(insights)
}

# =====================================================
# JSON EXPORT
# =====================================================

#' Export summary to JSON format
#'
#' @param data A data frame
#' @param col_types Column type categorization
#' @param summary_stats Summary statistics
#' @param missingness Missingness information
#' @param correlations Correlation results
#' @param quality_flags Quality check flags
#' @param output_path Path for JSON output (default: "output/eda_summary.json")
#' @return Path to exported JSON file
export_json_summary <- function(data, col_types, summary_stats, missingness,
                                correlations, quality_flags, output_path = "output/eda_summary.json") {

  # Create output directory if needed
  output_dir <- dirname(output_path)
  if (!dir.exists(output_dir)) {
    dir.create(output_dir, recursive = TRUE)
  }

  # Build JSON structure
  json_output <- list(
    dataset_info = list(
      rows = nrow(data),
      columns = ncol(data),
      types = list(
        numeric = length(col_types$numeric),
        categorical = length(col_types$categorical),
        datetime = length(col_types$datetime),
        text = length(col_types$text),
        logical = length(col_types$logical)
      ),
      column_names = list(
        numeric = col_types$numeric,
        categorical = col_types$categorical,
        datetime = col_types$datetime,
        text = col_types$text,
        logical = col_types$logical
      )
    ),

    missingness = lapply(missingness$by_column, function(x) {
      list(
        missing_count = x$missing_count,
        missing_percent = x$missing_percent
      )
    }),

    numeric_summary = summary_stats$numeric,

    categorical_summary = summary_stats$categorical,

    datetime_summary = summary_stats$datetime,

    correlations = list(
      top_positive = if (!is.null(correlations$top_positive) && nrow(correlations$top_positive) > 0) {
        as.list(transpose(correlations$top_positive))
      } else {
        list()
      },
      top_negative = if (!is.null(correlations$top_negative) && nrow(correlations$top_negative) > 0) {
        as.list(transpose(correlations$top_negative))
      } else {
        list()
      }
    ),

    quality_flags = quality_flags
  )

  # Write to JSON
  write_json(json_output, output_path, pretty = TRUE, auto_unbox = TRUE)

  message(paste("JSON summary exported to", output_path))

  return(output_path)
}

# =====================================================
# MAIN REPORT GENERATION FUNCTION
# =====================================================

#' Generate comprehensive EDA report
#'
#' @param data_input Either a file path (CSV/TSV) or a data frame
#' @param output_dir Directory for output files (default: "output")
#' @param output_format Format for report: "html" or "pdf" (default: "html")
#' @param report_title Title for the report (default: "Exploratory Data Analysis Report")
#' @param generate_plots Whether to generate visualizations (default: TRUE)
#' @param max_plots Maximum number of plots per variable type (default: 30)
#' @return Path to generated report
generate_eda_report <- function(data_input,
                                output_dir = "output",
                                output_format = "html",
                                report_title = "Exploratory Data Analysis Report",
                                generate_plots = TRUE,
                                max_plots = 30) {

  message("=== Starting EDA Report Generation ===")
  start_time <- Sys.time()

  # Step 1: Load data
  message("\n[1/9] Loading data...")
  data <- load_data(data_input)

  # Step 2: Analyze data types
  message("\n[2/9] Analyzing data types...")
  col_types <- analyze_data_types(data)

  # Step 3: Check missingness
  message("\n[3/9] Checking for missing values...")
  missingness <- check_missingness(data)

  # Step 4: Compute summary statistics
  message("\n[4/9] Computing summary statistics...")
  summary_stats <- compute_summary_stats(data, col_types)

  # Step 5: Calculate correlations
  message("\n[5/9] Calculating correlations...")
  correlations <- calculate_correlations(data, col_types)

  # Step 6: Detect quality issues
  message("\n[6/9] Checking data quality...")
  quality_flags <- detect_data_quality_issues(data, col_types, summary_stats, missingness)

  # Step 7: Generate insights
  message("\n[7/9] Generating insights...")
  insights <- generate_insights(data, col_types, summary_stats, correlations, quality_flags)

  # Step 8: Generate visualizations
  plot_files <- NULL
  if (generate_plots) {
    message("\n[8/9] Creating visualizations...")
    plot_files <- generate_univariate_plots(data, col_types, output_dir, max_plots)
  } else {
    message("\n[8/9] Skipping visualizations...")
  }

  # Step 9: Export JSON summary
  message("\n[9/9] Exporting JSON summary...")
  json_path <- file.path(output_dir, "eda_summary.json")
  export_json_summary(data, col_types, summary_stats, missingness,
                     correlations, quality_flags, json_path)

  # Generate R Markdown report
  message("\n[Final] Rendering report...")
  rmd_template <- file.path(dirname(sys.frame(1)$ofile), "eda_report_template.Rmd")

  # If template doesn't exist in script directory, try current directory
  if (!file.exists(rmd_template)) {
    rmd_template <- "eda_report_template.Rmd"
  }

  if (file.exists(rmd_template)) {
    output_file <- paste0("eda_report.", if (output_format == "pdf") "pdf" else "html")
    output_path <- file.path(output_dir, output_file)

    render(
      input = rmd_template,
      output_format = if (output_format == "pdf") "pdf_document" else "html_document",
      output_file = output_path,
      params = list(
        data = data,
        col_types = col_types,
        summary_stats = summary_stats,
        missingness = missingness,
        correlations = correlations,
        quality_flags = quality_flags,
        insights = insights,
        plot_files = plot_files,
        report_title = report_title
      ),
      quiet = TRUE
    )

    message(paste("\nReport successfully generated:", output_path))
  } else {
    message("\nNote: R Markdown template not found. Report not rendered.")
    message("JSON summary and plots have been generated successfully.")
  }

  end_time <- Sys.time()
  elapsed <- round(difftime(end_time, start_time, units = "secs"), 1)

  message(paste("\n=== EDA Report Generation Complete ==="))
  message(paste("Total time:", elapsed, "seconds"))
  message(paste("Output directory:", normalizePath(output_dir)))

  return(list(
    output_dir = output_dir,
    json_path = json_path,
    plot_files = plot_files,
    insights = insights,
    elapsed_time = elapsed
  ))
}
