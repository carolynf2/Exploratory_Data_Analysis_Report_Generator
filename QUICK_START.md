# Quick Start Guide - EDA Report Generator

## Installation (First Time Only)

```r
# Set working directory to the eda_report_generator folder
setwd("path/to/eda_report_generator")

# Install all required packages
source("install_packages.R")
```

## Basic Usage

### Step 1: Load the Tool

```r
source("eda_report_generator.R")
```

### Step 2: Generate Your Report

```r
# For CSV files
generate_eda_report("path/to/your/data.csv")

# For data frames
my_data <- read.csv("data.csv")
generate_eda_report(my_data)
```

### Step 3: View Your Report

Your report will be generated in the `output/` folder:
- Open `output/eda_report.html` in your web browser
- View plots in the `output/` folder
- Check `output/eda_summary.json` for raw statistics

## Try the Example

```r
# From the eda_report_generator directory
source("eda_report_generator.R")
generate_eda_report(
  "examples/example_dataset.csv",
  report_title = "My First EDA Report"
)
```

Then open: `output/eda_report.html`

## Common Options

```r
# Generate PDF instead of HTML
generate_eda_report("data.csv", output_format = "pdf")

# Save to a specific folder
generate_eda_report("data.csv", output_dir = "my_analysis")

# Custom title
generate_eda_report("data.csv", report_title = "Sales Analysis Q1 2024")

# Limit number of plots (for large datasets)
generate_eda_report("data.csv", max_plots = 10)

# Skip plot generation (faster)
generate_eda_report("data.csv", generate_plots = FALSE)
```

## What You Get

1. **HTML Report** with:
   - Summary statistics
   - Missing value analysis
   - Correlation analysis
   - Distribution plots
   - Data quality warnings
   - Automated insights

2. **JSON File** with all statistics in machine-readable format

3. **PNG Plots** for each variable

## Need Help?

- See full documentation in `README.md`
- Try the examples in `examples/test_eda_generator.R`
- Check for errors in the R console

## Typical Workflow

```r
# 1. Set working directory
setwd("C:/path/to/eda_report_generator")

# 2. Load the tool
source("eda_report_generator.R")

# 3. Generate report
result <- generate_eda_report(
  "C:/path/to/my/data.csv",
  output_dir = "C:/path/to/output",
  report_title = "My Analysis"
)

# 4. View results
cat("Report location:", result$output_dir, "\n")
cat("Processing time:", result$elapsed_time, "seconds\n")

# 5. Open the HTML report in your browser
browseURL(file.path(result$output_dir, "eda_report.html"))
```

## Troubleshooting

**"Package not found"**
→ Run `source("install_packages.R")`

**"File not found"**
→ Use full file paths: `"C:/Users/YourName/data.csv"`

**"Out of memory"**
→ Use `max_plots = 10` or `generate_plots = FALSE`

**PDF not generating**
→ Install LaTeX:
```r
install.packages("tinytex")
tinytex::install_tinytex()
```

---

That's it! You're ready to generate EDA reports.
