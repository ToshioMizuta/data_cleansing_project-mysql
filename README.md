SQL Data Cleansing and Standardization Pipeline
Overview
This project demonstrates a data cleaning workflow in MySQL using a layoffs dataset.
The goal was to transform a raw table into a cleaner and more reliable dataset that is easier to analyze and better structured for downstream use.

The project was built as part of a transition into Data Engineering, with a focus on practicing core SQL, data quality, and data preparation concepts.

Project Goals
The main goals of this project were to:

- preserve the raw dataset;

- create a safe staging workflow;

- identify and remove duplicate records;

- standardize text fields;

- handle null and blank values;

- convert data into more appropriate types;

- create a final clean table for analysis.

Dataset
The dataset contains layoff records from different companies and includes fields such as:

- company name;

- location;

- industry;

- total laid off;

- percentage laid off;

- date;

- company stage;

- country;

- funds raised.

Tech Stack
- MySQL
- SQL
- Common Table Expressions (CTEs)
- Window Functions
- Data Cleaning and Standardization Techniques

Workflow
The cleaning process follows a staged approach:

1. Inspect the raw table.

2. Create a staging table to preserve the original dataset.

3. Identify duplicate records using ROW_NUMBER().

4. Load the ranked data into a second staging table.

5. Remove duplicate rows where row_num > 1.

6. Standardize text fields such as company, industry, and country.

7. Convert date from text to SQL DATE format.

8. Replace blank industry values with NULL.

9. Fill missing industry values using records with the same company and location.

10. Remove rows with no useful layoff information.

11. Convert percentage_laid_off from text to decimal.

12. Create a final layoffs_clean table.

Data Quality Rules Applied
The following cleaning rules were applied during the project:

- Leading and trailing spaces were removed from company names.
- Different Crypto labels were standardized into a single value.
-Country names with trailing punctuation were cleaned.
- Text dates were converted into the DATE type.
- Blank industry values were changed to NULL.
- Missing industry values were filled only when a matching company and location record already had a valid value.
- Rows where both total_laid_off and percentage_laid_off were NULL were removed because they do not provide useful layoff information.
- percentage_laid_off was converted from TEXT to DECIMAL using a validation step before replacing the original column.

Duplicate Handling
Duplicate detection was done with the ROW_NUMBER() window function.
Rows were grouped by the main business columns, and records with row_num > 1 were treated as duplicates and removed.

This project uses a staging-table approach for duplicate removal instead of deleting directly from the original table.
That helps preserve the raw data and makes the process easier to validate and explain.

Validation Steps
Validation queries were included throughout the workflow to inspect the impact of the transformations.
These checks were used to review duplicate rows, inspect null values, compare old and converted percentage values, and verify the final cleaned table.

Examples of validation included:

- checking duplicate candidates before deletion;

- reviewing rows with missing industry values;

- comparing percentage_laid_off and percentage_laid_off_decimal before replacing the column;

- verifying rows that could not be converted;

- confirming the final output table.

Final Output
The final cleaned dataset is stored in the layoffs_clean table.
This table is intended to be more consistent and more ready for analytical use than the original raw dataset.

Skills Demonstrated
This project demonstrates practical skills in:

- SQL querying;

- staging table design;

- duplicate detection and removal;

- use of CTEs and window functions;

- text standardization;

- null handling;

- data type conversion;

- validation of data transformations;

- preparation of a cleaned dataset for analysis.

Key Learnings
Some of the main lessons from this project were:

- preserving raw data is important during cleaning workflows;

- data type issues can appear during import and need careful validation;

- data cleaning is not only about syntax, but also about making reasonable business decisions;

- even simple SQL projects become stronger when they include validation and documentation.

Possible Improvements
Future improvements for this project may include:

- adding row counts before and after each major transformation;

- creating data quality checks to prevent future duplicates;

- porting the workflow to a larger pipeline using Python, PySpark, or Airflow;

- storing the project in a more modular structure with separate SQL files for each stage.

How to Run
Create or import the raw layoffs table.

Run the SQL script in MySQL.

Review the validation queries during execution.

Inspect the final layoffs_clean table.

Why This Project
This project was created to practice foundational tasks that are common in data work, especially SQL-based cleaning, transformation, and validation.
It was also designed to serve as a portfolio project for junior Data Engineering opportunities.
