# EDA Report Generator

An automated R-based tool for comprehensive Exploratory Data Analysis (EDA) that generates professional HTML/PDF reports with visualizations, statistics, and insights.

## Features

- **Automated Data Analysis**: Automatically detects data types, calculates statistics, and identifies patterns
- **Multiple Data Type Support**: Handles numeric, categorical, datetime, text, and logical variables
- **Missing Value Analysis**: Identifies and reports on missing data patterns
- **Correlation Analysis**: Computes correlation matrices and identifies top correlations
- **Data Quality Checks**: Detects outliers, high missingness, zero variance, and skewness
- **Automated Insights**: Generates moderate-level interpretations and recommendations
- **Visualizations**: Creates histograms, boxplots, bar charts, and correlation heatmaps
- **Multiple Output Formats**: Generates HTML/PDF reports, PNG figures, and JSON summaries
- **Edge Case Handling**: Gracefully handles many columns, mixed data types, and all-missing columns

## Installation

### Prerequisites

- R version 4.0.0 or higher
- RStudio (recommended but not required)

### Install Required Packages

Run the installation script to install all dependencies:

```r
source("install_packages.R")
```

This will install the following packages:
- `readr` - Reading CSV/TSV files
- `dplyr` - Data manipulation
- `ggplot2` - Visualization
- `skimr` - Summary statistics
- `corrplot` - Correlation plots
- `rmarkdown` - Report rendering
- `tidyr` - Data tidying
- `jsonlite` - JSON export
- `knitr` - Report rendering
- `kableExtra` - Enhanced tables
- `moments` - Skewness calculations

## Quick Start

### Basic Usage

```r
# Load the EDA report generator
source("eda_report_generator.R")

# Generate report from a CSV file
generate_eda_report("path/to/your/data.csv")
```

This will create:
- HTML report: `output/eda_report.html`
- JSON summary: `output/eda_summary.json`
- PNG plots: `output/*.png`

### Advanced Usage

```r
# Generate PDF report with custom settings
generate_eda_report(
  data_input = "data.csv",
  output_dir = "my_reports",
  output_format = "pdf",
  report_title = "My Custom EDA Report",
  generate_plots = TRUE,
  max_plots = 50
)

# Use with a data frame instead of a file
my_data <- read.csv("data.csv")
generate_eda_report(
  data_input = my_data,
  output_dir = "output",
  report_title = "Analysis of My Dataset"
)
```

## Function Reference

### Main Function

#### `generate_eda_report()`

Generate a comprehensive EDA report.

**Parameters:**
- `data_input` - Either a file path (CSV/TSV) or a data frame (required)
- `output_dir` - Directory for output files (default: "output")
- `output_format` - Format for report: "html" or "pdf" (default: "html")
- `report_title` - Title for the report (default: "Exploratory Data Analysis Report")
- `generate_plots` - Whether to generate visualizations (default: TRUE)
- `max_plots` - Maximum number of plots per variable type (default: 30)

**Returns:** List containing:
- `output_dir` - Path to output directory
- `json_path` - Path to JSON summary
- `plot_files` - List of generated plot files
- `insights` - List of insight strings
- `elapsed_time` - Processing time in seconds

### Individual Analysis Functions

You can also use individual functions for custom workflows:

```r
# Load data
data <- load_data("data.csv")

# Analyze data types
col_types <- analyze_data_types(data)

# Check for missing values
missingness <- check_missingness(data)

# Compute summary statistics
summary_stats <- compute_summary_stats(data, col_types)

# Calculate correlations
correlations <- calculate_correlations(data, col_types)

# Generate visualizations
plot_files <- generate_univariate_plots(data, col_types, "output")

# Detect data quality issues
quality_flags <- detect_data_quality_issues(data, col_types, summary_stats, missingness)

# Generate insights
insights <- generate_insights(data, col_types, summary_stats, correlations, quality_flags)

# Export to JSON
export_json_summary(data, col_types, summary_stats, missingness,
                   correlations, quality_flags, "output/summary.json")
```

## Output Files

### HTML/PDF Report

A comprehensive report containing:
- Executive summary with key insights
- Dataset overview and column information
- Missing value analysis with visualizations
- Summary statistics for all variable types
- Correlation analysis with heatmap
- Distribution plots for each variable
- Data quality report with warnings
- Recommendations for data preprocessing

### JSON Summary

A machine-readable JSON file with:
- Dataset information (rows, columns, types)
- Missingness statistics per column
- Summary statistics for numeric variables
- Top positive and negative correlations
- Data quality flags and warnings

### PNG Plots

Individual plot files for each variable:
- `hist_*.png` - Histograms with density curves for numeric variables
- `box_*.png` - Boxplots for numeric variables
- `bar_*.png` - Bar charts for categorical variables
- `correlation_heatmap.png` - Correlation matrix visualization

## Examples

See the `examples/` directory for detailed examples:

```r
# Run the test script to see all examples
source("examples/test_eda_generator.R")
```

### Example 1: Basic Report Generation

```r
source("eda_report_generator.R")
result <- generate_eda_report("examples/example_dataset.csv")
```

### Example 2: Custom Configuration

```r
result <- generate_eda_report(
  data_input = "data.csv",
  output_dir = "reports/analysis_2024",
  output_format = "pdf",
  report_title = "Q1 2024 Sales Analysis",
  max_plots = 20
)
```

### Example 3: Using Individual Functions

```r
# Load and analyze data step by step
data <- load_data("data.csv")
col_types <- analyze_data_types(data)
summary_stats <- compute_summary_stats(data, col_types)

# Access specific statistics
print(summary_stats$numeric$age)
# Output: mean, median, sd, min, max, q25, q75, skewness, zeros
```

## Data Type Detection

The tool automatically detects and categorizes variables:

- **Numeric**: Continuous numerical values (integers, floats)
- **Categorical**: Character/factor variables with < 50 unique values and < 50% uniqueness ratio
- **Datetime**: Date or datetime objects, including string dates matching common patterns
- **Text**: High-cardinality character variables
- **Logical**: Boolean TRUE/FALSE values

## Data Quality Checks

The tool automatically detects:

- Columns with 100% missing values
- Columns with > 50% missing values
- Zero variance columns
- Potential outliers (using IQR method)
- Highly skewed distributions (|skewness| > 2)
- Single-category variables
- High-cardinality categorical variables (> 100 unique values)

## Insights Generated

The tool provides moderate-level insights including:

- Dataset size and structure
- Overall missingness levels
- Distribution characteristics (skewness, zeros)
- Strong correlations (positive and negative)
- Categorical variable patterns
- Data quality alerts

## Performance Considerations

- **Large Datasets**: For datasets with millions of rows, consider sampling before analysis
- **Many Columns**: The tool limits correlation plots to 30 variables for readability
- **Plot Generation**: Set `generate_plots = FALSE` to skip visualization for faster processing
- **Memory**: Large datasets may require increased memory allocation in R

## Troubleshooting

### Common Issues

**Error: Package not installed**
```r
# Install missing packages manually
install.packages("package_name")
# Or run the installation script
source("install_packages.R")
```

**Error: R Markdown template not found**
- Ensure `eda_report_template.Rmd` is in the same directory as `eda_report_generator.R`
- Or place it in your working directory

**PDF rendering fails**
- Install LaTeX: For Windows, install MiKTeX or TinyTeX
```r
# Install TinyTeX from R
install.packages("tinytex")
tinytex::install_tinytex()
```

**Out of memory errors**
- Reduce `max_plots` parameter
- Sample your dataset before analysis
- Increase R memory limit: `memory.limit(size = 16000)` (Windows)

## Project Structure

```
eda_report_generator/
├── eda_report_generator.R      # Main script with all functions
├── eda_report_template.Rmd     # R Markdown template for reports
├── install_packages.R          # Package installation script
├── README.md                   # This file
├── examples/
│   ├── example_dataset.csv     # Sample dataset
│   └── test_eda_generator.R    # Test and example script
└── output/                     # Default output directory (created automatically)
    ├── eda_report.html
    ├── eda_summary.json
    └── *.png
```

## Requirements

- **R Version**: 4.0.0 or higher
- **Operating System**: Windows, macOS, or Linux
- **RAM**: Minimum 4GB (8GB+ recommended for large datasets)
- **Disk Space**: Varies with dataset size and number of plots

## License

This tool is provided as-is for educational and professional use.

## Contributing

Contributions, bug reports, and feature requests are welcome!

## Changelog

### Version 1.0.0
- Initial release
- Automatic data type detection
- Missing value analysis
- Summary statistics for all data types
- Correlation analysis
- Data quality checks
- Automated insight generation
- HTML/PDF report generation
- JSON export functionality
- Support for many columns and mixed data types
- Graceful handling of edge cases

## Contact

For questions, issues, or feedback, please refer to the project documentation.

---

**Generated by EDA Report Generator v1.0.0**
