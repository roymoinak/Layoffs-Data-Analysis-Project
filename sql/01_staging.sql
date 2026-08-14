-- SQL Project : Data Cleaning and EDA  
-- Staging File -> All database and table handling

-- We import the dataset from the Table Data Import Wizard
SELECT * FROM layoffs;
DESC layoffs;

-- We create a temporary table for all cleaning process -> Staging table
CREATE TABLE IF NOT EXISTS layoffs_staging
LIKE layoffs;
DESC layoffs_staging;
INSERT INTO layoffs_staging
	SELECT * 
	FROM layoffs;
    
SELECT * FROM layoffs_staging;

-- For simplicity, we will create a separate table where we will put the row numbers to identify the duplicates
CREATE TABLE IF NOT EXISTS layoffs_staging_2
LIKE layoffs_staging;
ALTER TABLE layoffs_staging_2              -- We add a column to store row_num to identify duplicates
ADD COLUMN row_num INT;

DESC layoffs_staging_2;

INSERT INTO layoffs_staging_2 
SELECT *,
		ROW_NUMBER() OVER(
			PARTITION BY company,location,industry,total_laid_off,percentage_laid_off,`date`,stage,country,funds_raised_millions) 
		AS row_num
FROM layoffs_staging;

SELECT * 
FROM layoffs_staging_2;
SELECT * 
FROM layoffs;




    



