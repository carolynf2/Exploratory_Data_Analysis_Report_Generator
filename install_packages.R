# =====================================================
# Package Installation Script
# EDA Report Generator
# =====================================================
# This script installs all required R packages for the EDA report generator

cat("=== Installing Required Packages for EDA Report Generator ===\n\n")

# List of required packages
required_packages <- c(
  "readr",       # Reading CSV/TSV files
  "dplyr",       # Data manipulation
  "ggplot2",     # Visualization
  "skimr",       # Summary statistics
  "corrplot",    # Correlation plots
  "rmarkdown",   # Report rendering
  "tidyr",       # Data tidying
  "jsonlite",    # JSON export
  "knitr",       # Report rendering
  "kableExtra",  # Enhanced tables in reports
  "moments"      # Skewness and kurtosis calculations
)

# Function to install packages if not already installed
install_if_missing <- function(package_name) {
  if (!requireNamespace(package_name, quietly = TRUE)) {
    cat(paste("Installing package:", package_name, "...\n"))
    install.packages(package_name, dependencies = TRUE, repos = "https://cran.r-project.org")
    cat(paste("✓", package_name, "installed successfully\n\n"))
  } else {
    cat(paste("✓", package_name, "is already installed\n"))
  }
}

# Install all required packages
for (pkg in required_packages) {
  tryCatch({
    install_if_missing(pkg)
  }, error = function(e) {
    cat(paste("✗ Error installing", pkg, ":", e$message, "\n\n"))
  })
}

# Verify installations
cat("\n=== Verifying Package Installations ===\n\n")

all_installed <- TRUE
for (pkg in required_packages) {
  if (requireNamespace(pkg, quietly = TRUE)) {
    cat(paste("✓", pkg, "- OK\n"))
  } else {
    cat(paste("✗", pkg, "- NOT INSTALLED\n"))
    all_installed <- FALSE
  }
}

if (all_installed) {
  cat("\n✓ All required packages are installed successfully!\n")
  cat("You can now use the EDA Report Generator.\n\n")
  cat("To get started, run:\n")
  cat("  source('eda_report_generator.R')\n")
  cat("  generate_eda_report('your_data.csv')\n\n")
} else {
  cat("\n✗ Some packages failed to install.\n")
  cat("Please install them manually using:\n")
  cat("  install.packages(c('package1', 'package2', ...))\n\n")
}

# Display R session information
cat("\n=== R Session Information ===\n")
print(sessionInfo())
