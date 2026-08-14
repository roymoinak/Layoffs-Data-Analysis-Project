-- DATA CLEANING :
-- Preliminary exploration of the dataset
USE world_layoffs;
DESC layoffs;
SELECT * 
FROM layoffs 
LIMIT 100;
-- Observations : 
-- 1. The attributes date and percentage_laid_off are not in the correct data type, should be DATE and DECIMAL respectively
-- 2. There are many NULLs and blank spaces. Duplicates MAY exist.  

-- Workflow:
-- 1. Create temp table (layoff_staging) for cleaning
-- 2. Remove duplicates -> Row Number > 1 = Duplicate
-- 3. Text Standardization -> Data types + String cleaning + Potential Imputation
-- 4. Date Standardization -> Correcting Format and Data Type 
-- 5. NULL value handling
-- 6. Numerical Data Validation -> Range Handling + Invalid data + Logical Errors + Potential Imputation 
-- 7. Remove unusable record and temporary column

-- =============================
-- 2. Handling duplicate values 
-- =============================

-- Firstly, we will find the duplicates using row number partitioning over all the rows
WITH dup_table AS (
	SELECT *,
		ROW_NUMBER() OVER(
			PARTITION BY company,location,industry,total_laid_off,percentage_laid_off,`date`,stage,country,funds_raised_millions) 
		AS row_num
	FROM layoffs_staging)
SELECT *
FROM dup_table
WHERE dup_table.row_num > 1;

-- We create a separate table where we will put the row numbers to identify the duplicates -> layoffs_staging_2
SELECT * 
FROM layoffs_staging_2;

-- We delete all the rows where row_num > 1
DELETE FROM layoffs_staging_2
WHERE row_num >= 2;
-- Checking if success
SELECT * FROM layoffs_staging_2
WHERE row_num >= 2;
-- All duplicates removed successfully

-- ==========================
-- 3. Text Data Standardizing
-- ==========================
-- We will look into the attributes one by one checking for mismatch in data types, expected formats or other errors
SELECT * FROM layoffs_staging_2;
 
-- company attribute
SELECT DISTINCT company FROM layoffs_staging_2;
SELECT DISTINCT company FROM layoffs_staging_2
	WHERE company <> TRIM(company);
-- Problem : We can observe leading/trailing white spaces

UPDATE layoffs_staging_2
SET company = TRIM(company);
SELECT DISTINCT company FROM layoffs_staging_2;

-- location attribute
SELECT DISTINCT location FROM layoffs_staging_2 ORDER BY 1;
SELECT DISTINCT location FROM layoffs_staging_2
	WHERE location <> TRIM(location) ORDER BY 1;
-- Problem 1 : There are leading/trailing spaces
-- Problem 2 : Some values have numbers in fractions and power -> Encoding errors
-- Potential Errors found : DÃ¼sseldorf should be Düsseldorf, FlorianÃ³polis should be 'Florianópolis

UPDATE layoffs_staging_2
SET location = 'Florianópolis'
WHERE location = 'FlorianÃ³polis';

UPDATE layoffs_staging_2
SET location = 'Düsseldorf'
WHERE location = 'DÃ¼sseldorf';

UPDATE layoffs_staging_2
SET location = TRIM(location);
SELECT DISTINCT location FROM layoffs_staging_2 ORDER BY 1;

-- industry attribute
SELECT DISTINCT industry FROM layoffs_staging_2 ORDER BY 1;
SELECT DISTINCT industry FROM layoffs_staging_2
	WHERE industry <> TRIM(industry);
SELECT DISTINCT industry FROM layoffs_staging_2 
	WHERE industry IS NULL OR industry = ''
    ORDER BY 1;
-- Problem 1 : There is a blank -> We will convert it to NULL
-- Problem 2 : Crypto is written in 3 different ways -> We standardize to 'Crypto'

UPDATE layoffs_staging_2
SET industry = NULL
WHERE TRIM(industry) = '';

UPDATE layoffs_staging_2
SET industry = 'Crypto'
WHERE industry LIKE '%Crypto%';

-- stage attribute
SELECT DISTINCT stage FROM layoffs_staging_2 ORDER BY 1;
-- NULL value : We will retain the NULL values and not creating arbitrary assumptions without external supervision

-- country attribute
SELECT DISTINCT country FROM layoffs_staging_2 ORDER BY 1;
SELECT DISTINCT country FROM layoffs_staging_2 
	WHERE country <> TRIM(country) ORDER BY 1;
-- Problem : United States has a dot after 

UPDATE layoffs_staging_2
SET country = TRIM(TRAILING '.' FROM country)
WHERE country LIKE 'United States%';
SELECT DISTINCT country FROM layoffs_staging_2 ORDER BY 1;

-- B. Potential Imputations : 
-- 1. We can impute the industry if the same company is present in another row
-- 2. We can't impute the percentage_laid_off or total_laid_off as we don't have any total company population needed for calculation
-- 3. Other attributes are not potentially imputable 

SELECT * FROM layoffs_staging_2
WHERE industry IS NULL OR industry = '';
-- Four companies' found with NULL values in industry, we look for potential values for them 

SELECT * FROM layoffs_staging_2
WHERE company LIKE 'Airbnb%';
-- We found Airbnb is 'Travel' industry -> We fill Travel in NULL space

SELECT * FROM layoffs_staging_2
WHERE company LIKE 'Bally%' ;
-- Industry value NOT available -> Cannot be imputed

SELECT * FROM layoffs_staging_2
WHERE company LIKE 'Carvana%';
-- We found Carvana is 'Transportation' industry -> We fill 'Transporatation' in NULL space

SELECT * FROM layoffs_staging_2
WHERE company LIKE 'Juul%';
-- We found Juul is 'Consumer' industry -> We fill 'Consumer' in NULL space

-- As only 4 companies had imputable industry, we can automatically impute values using the query below
-- We use self join : Any NULL industry will be mapped to all other rows of the same company where potential values may exist
SELECT *
FROM layoffs_staging_2 t1
	JOIN layoffs_staging_2 t2
		ON t1.company = t2.company
WHERE t1.industry IS NULL
AND t2.industry IS NOT NULL;

UPDATE layoffs_staging_2 t1
	JOIN layoffs_staging_2 t2
		ON t1.company = t2.company
SET t1.industry = t2.industry
WHERE t1.industry IS NULL AND t2.industry IS NOT NULL;

-- ======================
-- 4.Date Standardization
-- ======================
-- Date column must be in DATE dtype : We first convert the texts to appropriate date format
SELECT DISTINCT `date` FROM layoffs_staging_2;
SELECT DISTINCT `date` FROM layoffs_staging_2 
	WHERE `date` IS NULL;
    
UPDATE layoffs_staging_2
SET `date` = str_to_date(`date`,'%m/%d/%Y');

-- We change the data type of the date column from TEXT to DATE
ALTER TABLE layoffs_staging_2
MODIFY COLUMN `date` DATE;
DESC layoffs_staging_2;

SELECT DISTINCT `date` FROM layoffs_staging_2;
SELECT DISTINCT `date` FROM layoffs_staging_2 
	WHERE `date` IS NULL;

-- ======================
-- 5. NULL Value handling
-- ======================
-- The NULL values in total_laid_off, percentage_laid_off and funds_raised_millions have normal NULL values AND also lack additional
-- information so that we could possibly impute data in them
-- We keep them as it is, we can handle them in EDA session

-- ==========================
-- 6. Numeric Data Validation
-- ==========================
SELECT total_laid_off, percentage_laid_off, funds_raised_millions FROM layoffs_staging_2;

-- A. Data Type Validation
DESC layoffs_staging_2;
SELECT DISTINCT percentage_laid_off FROM layoffs_staging_2 
ORDER BY 1;
-- Problem : percentage_laid_off has TEXT dtype, ideally, should be DECIMAL

ALTER TABLE layoffs_staging_2
MODIFY COLUMN percentage_laid_off DECIMAL(5,4);
DESC layoffs_staging_2;

-- B. Range Validation
-- total_laid_off cannot be a negative number
SELECT total_laid_off
FROM layoffs_staging_2
WHERE total_laid_off < 0;

-- percentage_laid_off should be between 0 and 1 
SELECT percentage_laid_off
FROM layoffs_staging_2
WHERE percentage_laid_off < 0
	OR percentage_laid_off > 1;

-- funds_raised_millions cannot be a negative number
SELECT funds_raised_millions
FROM layoffs_staging_2
WHERE funds_raised_millions < 0;

-- Hence, All numeric attributes have valid ranges

-- We also check the extent of NULL values in our data
SELECT 
	COUNT(*),
    SUM(total_laid_off IS NULL) AS missing_laid_off,
    SUM(percentage_laid_off IS NULL) AS missing_percent_laid_off,
    SUM(funds_raised_millions IS NULL) AS missing_funds
FROM layoffs_staging_2;

-- C. Logical Validation
-- Check : 0 total_laid_off means 0 percentage_laid_off
SELECT *
FROM layoffs_staging_2
WHERE total_laid_off = 0 AND percentage_laid_off > 0;
-- No records : Hence, valid

-- Check : Positive total_laid_off must generally mean positive percentage_laid_off
SELECT *
FROM layoffs_staging_2
WHERE total_laid_off > 0 AND percentage_laid_off = 0;
-- Finding : One record found -> Potential Anomaly
-- Conclusion : Need to investigate the source data or have additional information before modifying. We retain until further investigation

-- Checking : Are there any 100% laid_offs
SELECT COUNT(*)
FROM layoffs_staging_2
WHERE percentage_laid_off = 1;
-- Finding : Total 116 complete laid_offs out of 2356
-- Conclusion : Can be valid comapnies which ceases their operations completely
-- Since, total workforce is unavailable, the percentages cannot be verified without the source data or additional information
	
-- D. Outlier 
-- Checking : Unusally large laid_offs
SELECT total_laid_off
FROM layoffs_staging_2
ORDER BY 1 DESC;
-- Finding: Maximum total_laid_off = 12,000.
-- Action: We need to investigate the source; we will retain if verified.

-- or funds_raised_millions, We check 
SELECT funds_raised_millions
FROM layoffs_staging_2
ORDER BY 1 DESC;
-- Finding: Maximum funds_raised_millions = 121900 = 121.9 Billion
-- Action: We need to investigate the source; we will retain if verified.

-- ============================================================
-- 7. Removing redundant/not-needed/misleading rows and columns
-- ============================================================
SELECT * FROM layoffs_staging_2;

-- A. We need to remove row_num column, as we don't need it now
ALTER TABLE layoffs_staging_2
DROP COLUMN row_num;

-- B. We can also remove those rows where both total_laid_off and percentage_laid_off are NULL as we potentially require both in EDA
-- Both having NULL values are generally not required to analyze -> NOT BAD DATA but MISSING INFO
SELECT * FROM layoffs_staging_2
WHERE total_laid_off IS NULL AND percentage_laid_off IS NULL;

DELETE FROM layoffs_staging_2
WHERE total_laid_off IS NULL AND percentage_laid_off IS NULL;

SELECT * FROM layoffs_staging_2;

