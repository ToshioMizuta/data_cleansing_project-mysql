-- SQL data cleansing and standardization pipeline --

-- Inspect raw data
SELECT * 
FROM layoffs;

-- Create a staging table to preserve the raw dataset
CREATE TABLE layoffs_staging
LIKE layoffs;

-- visualizing if the table has been created.
SELECT *
FROM layoffs_staging;
-- inserting the data from raw table
INSERT layoffs_staging
SELECT *
FROM layoffs;

-- Removing duplicates
SELECT *,
ROW_NUMBER() OVER(
PARTITION BY company, industry, total_laid_off, percentage_laid_off, `date`) AS row_num
FROM layoffs_staging;

-- creating a CTE so we can filter the row_num column
-- Assign a sequential number to rows within groups of identical records.
-- Rows with row_num > 1 are duplicate copies and can be removed safely.
WITH duplicate_cte AS
( SELECT *,
ROW_NUMBER() OVER(
PARTITION BY company, location,  industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions) AS row_num
FROM layoffs_staging
)
SELECT *
from duplicate_cte
WHERE row_num > 1;

-- veryfying some of the duplicates
SELECT *
FROM layoffs_staging 
WHERE company = 'Casper';

-- Creating a new staging table to eliminate the duplicates, and adding a new 'row_num'column
CREATE TABLE `layoffs_staging2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` INT DEFAULT NULL,
  `percentage_laid_off` TEXT DEFAULT NULL,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` INT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Verifying if the table is correct
SELECT *
FROM layoffs_staging2;

-- Inserting the data on the new table
INSERT INTO layoffs_staging2
SELECT *,
ROW_NUMBER() OVER(
PARTITION BY company, location,  industry, total_laid_off, percentage_laid_off, 
`date`, stage, country, funds_raised_millions) AS row_num
FROM layoffs_staging;

-- deleting the duplicates
DELETE
FROM layoffs_staging2
WHERE row_num > 1;

-- verifying the duplicates were removed.
SELECT *
FROM layoffs_staging2;

-- Standardizing the Data

-- removing the white space from the company names
SELECT company, TRIM(company)
FROM layoffs_staging2;

UPDATE layoffs_staging2
SET company = TRIM(company);

-- Checking the industry column
SELECT DISTINCT industry
FROM layoffs_staging2;

-- Verifying the most used label for Crypto, so we can standardize it.
SELECT *
FROM layoffs_staging2
WHERE industry LIKE 'Crypto%';

-- Standardizing the Crypto label
UPDATE layoffs_staging2
SET industry = 'Crypto'
WHERE industry LIKE 'Crypto%';

-- Standardizing the country
SELECT DISTINCT country, TRIM(TRAILING '.' FROM country) -- TRAILING removes unwanted symbols at the end of the word.
FROM layoffs_staging2
ORDER BY 1;

-- Updating the country column, by removing the itens that contained a period after the name.
UPDATE layoffs_staging2
SET country = TRIM(TRAILING '.' FROM country)
WHERE country LIKE 'United States%';

-- using the STR_TO_DATE function to visualize how the date format will be at the end.
SELECT `date`,
str_to_date(`date`, '%m/%d/%Y')
FROM layoffs_staging2;

-- This update changes the format of the data, but it doesn't change the type.
UPDATE layoffs_staging2
SET `date` = str_to_date(`date`, '%m/%d/%Y');

-- Changing the data type
ALTER TABLE layoffs_staging2
MODIFY COLUMN `date` DATE;

-- Verifying columns that are important to the dataset and if they are both null values.
SELECT *
FROM layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

-- Verifying columns where the industry is blank or null
SELECT *
FROM layoffs_staging2
WHERE industry IS NULL
OR industry = '';

-- Updating the blank values to Null, so we can populate with correct existing data.
UPDATE layoffs_staging2
SET industry = NULL
WHERE industry = '';

-- Verifying some of the companies in witch the industry is NULL
SELECT *
FROM layoffs_staging2
WHERE company = 'Airbnb';

-- Visualizing if exists data that can complete the null or blank spaces.
SELECT t1.industry, t2.industry
FROM layoffs_staging2 t1
JOIN layoffs_staging2 t2
	ON t1.company = t2.company
    AND t1.location = t2.location
WHERE (t1.industry IS NULL OR t1.industry = '')
AND t2.industry IS NOT NULL;

-- Updating the null values to existing ones in the same category
UPDATE layoffs_staging2 t1
JOIN layoffs_staging2 t2
    ON t1.company = t2.company
   AND t1.location = t2.location
SET t1.industry = t2.industry
WHERE t1.industry IS NULL
  AND t2.industry IS NOT NULL;

-- Verifying the only company that has no industry to complete the blank
SELECT *
FROM layoffs_staging2
WHERE company LIKE 'Bally%';


-- Remove records where both total_laid_off and percentage_laid_off are NULL.
-- Since the dataset is intended to describe layoff events, rows without either value
-- do not contribute analytical value to the final cleaned dataset.
DELETE 
FROM layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

-- Removing the row_num column, used in the beggining to remove duplicates.
ALTER TABLE layoffs_staging2
DROP COLUMN row_num;

-- changing the type of the percentage_laid_off
-- Create a new decimal column
ALTER TABLE layoffs_staging2
ADD COLUMN percentage_laid_off_decimal DECIMAL(5,2) AFTER percentage_laid_off;

-- Convert text values into decimal
UPDATE layoffs_staging2
SET percentage_laid_off_decimal = CAST(percentage_laid_off AS DECIMAL(5,2))
WHERE percentage_laid_off IS NOT NULL;

-- Validating the changes
SELECT percentage_laid_off, percentage_laid_off_decimal
FROM layoffs_staging2
WHERE percentage_laid_off IS NOT NULL
LIMIT 50;

SELECT *
FROM layoffs_staging2
WHERE percentage_laid_off IS NOT NULL
  AND percentage_laid_off_decimal IS NULL;
  
-- modifying the table
ALTER TABLE layoffs_staging2
DROP COLUMN percentage_laid_off;

-- Renaming new column
ALTER TABLE layoffs_staging2
CHANGE COLUMN percentage_laid_off_decimal percentage_laid_off DECIMAL(5,2);

-- repositioning the column
ALTER TABLE layoffs_staging2
MODIFY COLUMN percentage_laid_off DECIMAL(5,2) AFTER total_laid_off;

SELECT *
FROM layoffs_staging2;

-- Creating a layoffs_clean table
CREATE TABLE layoffs_clean
LIKE layoffs_staging2;
-- Inserting the clean data
INSERT layoffs_clean
SELECT *
FROM layoffs_staging2;
-- Veryfing clean table
SELECT *
FROM layoffs_clean;



