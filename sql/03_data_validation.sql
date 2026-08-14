-- DATA VALIDATION :                                                                                     
-- -------------------------------------------------------------------------------------------------------

-- We will now validate the cleaned dataset before performing EDA
-- We will follow this typical validation area checks:
-- 1. Structural Validation
-- 2. Missing Value Validation
-- 3. Duplicate Validation
-- 4. Text data Validation
-- 5. Date Validation
-- 6. Numeric Range Validation
-- 7. Logical and Record Validation
-- 8. Outlier Validation
-- 9. Final Dataset Sanity Checks

-- ===============================
-- 1. STRUCTURAL VALIDATION
-- ===============================

-- 1.1 : We check the final table structure
DESC layoffs_staging_2;

-- 1.2 : We check the total number of records
SELECT COUNT(*) AS total_records
FROM layoffs_staging_2;

-- 1.3 : We check the total number of columns
SELECT COUNT(*) AS total_columns
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_NAME = 'layoffs_staging_2';
  
-- ======================================
-- 2. MISSING VALUE VALIDATION
-- ======================================

-- 2.1 : We check NULL values in all important attributes
SELECT COUNT(*) AS total_records,
    SUM(company IS NULL) AS null_company,
    SUM(location IS NULL) AS null_location,
    SUM(industry IS NULL) AS null_industry,
    SUM(total_laid_off IS NULL) AS null_total_laid_off,
    SUM(percentage_laid_off IS NULL) AS null_percentage_laid_off,
    SUM(`date` IS NULL) AS null_date,
    SUM(stage IS NULL) AS null_stage,
    SUM(country IS NULL) AS null_country,
    SUM(funds_raised_millions IS NULL) AS null_funds
FROM layoffs_staging_2;

-- 2.2 : We check blank strings in text columns
SELECT *
FROM layoffs_staging_2
WHERE TRIM(company) = ''
   OR TRIM(location) = ''
   OR TRIM(industry) = ''
   OR TRIM(stage) = ''
   OR TRIM(country) = '';
-- Result : No blank values remains as all the blanks were converted to NULL during cleaning.

-- ============================
-- 3. DUPLICATE VALIDATION
-- ============================

-- 3.1 : We check whether exact duplicate records still exist
SELECT *, COUNT(*) AS duplicate_count
FROM layoffs_staging_2
GROUP BY company,location,industry,total_laid_off,percentage_laid_off,`date`,stage,country,funds_raised_millions
HAVING COUNT(*) > 1;
-- Result : No exact duplicates exists as we removed them all during cleaning

-- ========================
-- 4. TEXT VALIDATION
-- ========================

-- 4.1 We check for leading/trailing spaces
SELECT *
FROM layoffs_staging_2
WHERE company <> TRIM(company)
   OR location <> TRIM(location)
   OR industry <> TRIM(industry)
   OR stage <> TRIM(stage)
   OR country <> TRIM(country);
-- Result : No rows are returned, as we removed all leading and trailing text values during cleaning

-- 4.2 We check Crypto spellings
SELECT DISTINCT industry
FROM layoffs_staging_2
WHERE LOWER(industry) LIKE '%crypto%';
-- Result : Only 'Crypto' appears as we standardized the inconsistent spellings

-- 4.3 We check country standardization
SELECT DISTINCT country
FROM layoffs_staging_2
WHERE country LIKE 'United States%';
-- Result : United States appears without a dot(.) as we standardized the inconsistent spellings

-- 4.4 We check for known encoding errors in location
SELECT DISTINCT location
FROM layoffs_staging_2
WHERE location IN ('DÃ¼sseldorf','FlorianÃ³polis');
-- Result : No rows are returned as we standardized the encoding errors

-- =======================
-- 5. DATE VALIDATION
-- =======================

-- 5.1 We confirm the date column datatype
SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'layoffs_staging_2' AND COLUMN_NAME = 'date';
-- Result : date column was correctly type casted to DATE

-- 5.2 We check NULL dates
SELECT *
FROM layoffs_staging_2
WHERE `date` IS NULL;
-- Only one NULL date was retrieved, potentially not deleted for keepsake purposes

-- 5.3 We check the overall temporal range
SELECT MIN(`date`) AS earliest_date, MAX(`date`) AS latest_date
FROM layoffs_staging_2;
-- 	Result : 2020/3/11 to 2023/3/6

-- 5.4 We check whether dates are valid and stored as DATE values
SELECT *
FROM layoffs_staging_2
WHERE `date` IS NOT NULL AND YEAR(`date`) IS NULL;
-- Result : No rows returned, hence, cleaned well

-- ================================
-- 6. NUMERIC DATA VALIDATION
-- ================================

-- 6.1 We check datatypes of numerical columns
SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_NAME = 'layoffs_staging_2'
  AND COLUMN_NAME IN ('total_laid_off','percentage_laid_off','funds_raised_millions');

-- 6.2 We verify total_laid_off and funds_raised_millions should not be negative
SELECT *
FROM layoffs_staging_2
WHERE total_laid_off < 0 OR funds_raised_millions < 0;
-- Result : No rows, hence, all correct

-- 6.3 Also, percentage_laid_off must be between 0 and 1
SELECT *
FROM layoffs_staging_2
WHERE percentage_laid_off < 0 OR percentage_laid_off > 1;
-- Result : No rows, hence, all correct

-- ========================================
-- 7. LOGICAL AND RECORD VALIDATION
-- ========================================

-- 7.1 We count complete layoffs
SELECT
    COUNT(*) AS complete_layoff_records
FROM layoffs_staging_2
WHERE percentage_laid_off = 1;
-- Result : The cleaning analysis identified 116 such records, but, these should NOT automatically be treated as errors.

-- 7.2 We calculate missingness percentage
SELECT
    ROUND(SUM(company IS NULL) / COUNT(*) * 100, 2) AS company_missing_pct,
    ROUND(SUM(location IS NULL) / COUNT(*) * 100, 2) AS location_missing_pct,
    ROUND(SUM(industry IS NULL) / COUNT(*) * 100, 2) AS industry_missing_pct,
    ROUND(SUM(total_laid_off IS NULL) / COUNT(*) * 100, 2) AS total_laid_off_missing_pct,
    ROUND(SUM(percentage_laid_off IS NULL) / COUNT(*) * 100, 2) AS percentage_laid_off_missing_pct,
    ROUND(SUM(`date` IS NULL) / COUNT(*) * 100, 2) AS date_missing_pct,
    ROUND(SUM(stage IS NULL) / COUNT(*) * 100, 2) AS stage_missing_pct,
    ROUND(SUM(country IS NULL) / COUNT(*) * 100, 2) AS country_missing_pct,
    ROUND(SUM(funds_raised_millions IS NULL) / COUNT(*) * 100, 2) AS funds_missing_pct
FROM layoffs_staging_2;

-- 7.3 We calculate no. of records containing both primary layoff measures
SELECT
    COUNT(*) AS records_with_layoff_information
FROM layoffs_staging_2
WHERE total_laid_off IS NOT NULL AND percentage_laid_off IS NOT NULL;
-- Result : 1194 records contains both primary layoff measures

-- 7.4 We calculate no. of records missing both layoff measures
SELECT
    COUNT(*) AS records_missing_both_layoff_measures
FROM layoffs_staging_2
WHERE total_laid_off IS NULL AND percentage_laid_off IS NULL;
-- Result : 0 records -> We cleaned them


-- 7.5 We calculate no. of records with at least one layoff measure
SELECT
    COUNT(*) AS usable_layoff_records
FROM layoffs_staging_2
WHERE total_laid_off IS NOT NULL OR percentage_laid_off IS NOT NULL;
-- Result : 1995 records contains atleast one primary layoff measures
   
-- ===================================
-- 8. LAYOFF OUTLIER VALIDATION
-- ===================================

-- 8.1 We try to identify unusually large layoff events
SELECT company,total_laid_off,percentage_laid_off,`date`,country,industry
FROM layoffs_staging_2
WHERE total_laid_off >= 10000
ORDER BY total_laid_off DESC;
-- Result : We can investigate using source data if these high values are genuine or data entry errors
-- Outliers and logical anomalies should be investigated, so we do not automatically delete them merely because they are unusual.

-- ============================================================
-- 9. FINAL DATASET SUMMARY
-- ============================================================

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT company) AS unique_companies,
    COUNT(DISTINCT country) AS unique_countries,
    COUNT(DISTINCT industry) AS unique_industries,
    COUNT(DISTINCT stage) AS unique_stages,
    MIN(`date`) AS earliest_date,
    MAX(`date`) AS latest_date,
    SUM(total_laid_off) AS total_layoffs, 
    MIN(total_laid_off) AS minimum_layoff,
    MAX(total_laid_off) AS maximum_layoff,
    MIN(percentage_laid_off) AS minimum_percentage,
    MAX(percentage_laid_off) AS maximum_percentage,
    MIN(funds_raised_millions) AS minimum_funding,
    MAX(funds_raised_millions) AS maximum_funding
FROM layoffs_staging_2;

-- Conclusion : All validation checked. The dataset is ready for EDA.