# Makefile for the BigMatch project

# Variables
PYTHON=python3
CSV_SCRIPTS_DIR=CSV/scripts
CSV_OUTPUT_DIR=CSV/output
SQL_DIR=sql
DB_NAME=bigmatch
PSQL=psql

.PHONY: all csv sql import clean help

# Run everything
all: csv sql import

# Run all CSV generators
csv:
	@echo "Generating CSV files..."
	$(PYTHON) run_all_generators.py

# Initialize the database schema
sql:
	@echo "Initializing database schema..."
	$(PSQL) -d $(DB_NAME) -f $(SQL_DIR)/init.sql

# Import CSV data into the database
import:
	@echo "Importing CSV data..."
	$(PSQL) -d $(DB_NAME) -f $(SQL_DIR)/import_data.sql

# Clean generated CSV files
clean:
	@echo "Cleaning generated CSVs..."
	rm -f $(CSV_OUTPUT_DIR)/*.csv

# Help command
help:
	@echo "Available targets:"
	@echo "  all      - Run CSV generation, DB init, and data import"
	@echo "  csv      - Generate all CSV files"
	@echo "  sql      - Run init.sql to set up schema"
	@echo "  import   - Import CSV data into the DB"
	@echo "  clean    - Remove all generated CSV files"
	@echo "  help     - Show this help message"

