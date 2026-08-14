-- EXPLORATORY DATA ANALYSIS :
-- We will look into the cleaned dataset, and try to explore it and find meaningful insights
SELECT * FROM layoffs_staging_2;
DESC layoffs_staging_2;

-- We will divide our entire EDA workflow into numerous section and sub-sections for similar trend analysis
-- 1. Overall Layoffs and Fundings
-- 2. Companies with Highest Layoffs and Fundings
-- 3. Temporal Trends in Layoffs
-- 4. Layoff Trends Across Industries, Countries and Stages
-- 5. Layoff Severity and Complete Shutdowns
-- 6. Funding X Layoffs Trends
-- 7. Concentration of Layoffs and Recurring Layoffs Analysis
-- 8. Miscellaneous Rolling and Yearly Rankings

-- =====================================
-- 1. Overall Layoffs and Fundings
-- =====================================

-- 1.1 : We check the "temporal range" of the dataset
SELECT MIN(`date`), MAX(`date`)  
FROM layoffs_staging_2;
-- Result : The dataset contains the data about layoffs of various companies from 2020/3/11 to 2023/3/6

-- 1.2 : We check the overall "total layoffs" across this period
SELECT SUM(total_laid_off)
FROM layoffs_staging_2;
-- Result : A total of 383659 layoffs happened across various companies from 2020/3/11 to 2023/3/6

-- 1.3 : We check the "percentage" to find how big these layoffs were
SELECT MIN(percentage_laid_off), MAX(percentage_laid_off)
FROM layoffs_staging_2
	WHERE percentage_laid_off IS NOT NULL;
-- Result : Extreme observations exists -> 0% and 100% layoffs

-- 1.4 We check the "average layoff size per company" across this period
SELECT company, AVG(total_laid_off) AS avg_layoffs
FROM layoffs_staging_2
	GROUP BY company
	ORDER BY avg_layoffs DESC;
-- Result : Google has the highest average layoff size of 12000 across this period

-- 1.5 : We check the "lowest and highest funds" raised by the companies
SELECT MIN(funds_raised_millions), MAX(funds_raised_millions)
FROM layoffs_staging_2
WHERE funds_raised_millions IS NOT NULL;
-- Result : Lowest fund raised = 0 dollar(No fund raised); Highest fund raised = 121.9B dollars

-- 1.6 : We check the "overall funds raised" across this period
SELECT SUM(funds_raised_millions) 
FROM layoffs_staging_2;
-- Result : A total of 1601.45B dollar funds were raised across this period


-- ==================================================
-- 2. Companies with Highest Layoffs and Fundings
-- ==================================================

-- 2.1 : We check the top 10 companies with the "highest single layoffs"
SELECT company, total_laid_off FROM layoffs_staging_2
ORDER BY total_laid_off DESC
LIMIT 10;
-- Result : Google had the highest single layoff of 12000 employees

-- 2.2 : We check the "maximum single layoffs" ever seen in the dataset, and find the corresponding company 
SELECT MAX(total_laid_off)
FROM layoffs_staging_2;

SELECT company, industry, `date`, location, country FROM layoffs_staging_2
WHERE total_laid_off = (
	SELECT MAX(total_laid_off)
	FROM layoffs_staging_2);
-- Result : The maximum layoffs of 12000 employees was seen in Google US on 2023/1/20

-- 2.3 : We check the companies with the "highest cumulative layoffs"
SELECT company, SUM(total_laid_off) total_layoffs
FROM layoffs_staging_2
GROUP BY company
ORDER BY total_layoffs DESC;
-- Result : Amazon laid off the most employees between 2020/3/11 and 2023/3/6, which was 18150 layoffs

-- 2.4 : We check the company with the "highest funds raised in a single event"
SELECT company, funds_raised_millions,`date` FROM layoffs_staging_2
ORDER BY funds_raised_millions DESC
LIMIT 10;
-- Result : Netflix raised the highest fund in a single event on 2022/4/28

-- 2.5 : We check the company with the "highest cumulative funds raised"
SELECT company, SUM(funds_raised_millions) funds_raised
FROM layoffs_staging_2
	GROUP BY company
	ORDER BY funds_raised DESC;
-- Result : Netflix raised the highest total fund of 487.6B dollars between 2020/3/11 and 2023/3/6

-- 2.6 : We check the companies with the "highest number of separate layoff events" and the corresponding cumulative effected workforce
SELECT company, COUNT(*) AS layoff_events , SUM(total_laid_off) AS total_layoffs
FROM layoffs_staging_2
	WHERE total_laid_off IS NOT NULL
	GROUP BY company
	ORDER BY layoff_events DESC;
-- Result : Loft had the highest number of separate layoff events (6) effecting 1289 workforce across this period


-- ===============================
-- 3. Temporal Trends in Layoffs
-- ===============================

-- 3.1 We check "Total Layoffs by Year"
SELECT YEAR(`date`) AS `year`, SUM(total_laid_off) AS total_layoffs
FROM layoffs_staging_2
	GROUP BY `year`
    ORDER BY `year`;
-- Result : The yearly total layoffs were calculated

-- 3.2 We check "Average Layoff Size over the years"
SELECT YEAR(`date`) AS `year`,AVG(total_laid_off) AS average_layoff_size
FROM layoffs_staging_2
	GROUP BY `year`
    ORDER BY `year`;
-- Result : The yearly avaergae layoff size were calculated

-- 3.3 We check "Total Layoffs by Month-Year" and identify the month/year with the highest layoff
WITH month_year_layoffs AS(
	SELECT SUBSTRING(`date`,1,7) AS dates, SUM(total_laid_off) total_layoffs 
	FROM layoffs_staging_2
		GROUP BY dates
		ORDER BY dates)
SELECT dates, total_layoffs
FROM month_year_layoffs
	WHERE total_layoffs = (SELECT MAX(total_layoffs) 
						   FROM month_year_layoffs);
-- Result : January 2023 saw the highest layoffs of 84714

-- 3.4 We check the "Year-Over-Year (YoY) changes in layoffs"
WITH yearly_layoffs AS (
	SELECT 
		YEAR(`date`) AS `year`, 
		SUM(total_laid_off) AS total_layoffs
	FROM layoffs_staging_2
    WHERE `date` IS NOT NULL
		GROUP BY `year`),
yoy_growth AS (
	SELECT `year`,total_layoffs,
			total_layoffs - LAG(total_layoffs) OVER(ORDER BY `year`) AS YoY_changes,
			ROUND(((total_layoffs - LAG(total_layoffs) OVER(ORDER BY `year`))/(LAG(total_layoffs) OVER(ORDER BY `year`)))*100,2) 
				AS 'YoY_change_%'
	FROM yearly_layoffs)
SELECT `year`,
		total_layoffs, 
        YoY_changes, 
        `YoY_change_%`,
	CASE 
		WHEN YoY_changes < 0 THEN 'Decline'
        WHEN YoY_changes > 0 THEN 'Rise'
        WHEN YoY_changes = 0 THEN 'No Growth'
        ELSE NULL
	END AS trends
FROM yoy_growth
	ORDER BY `year`;
-- Result : The YoY trends in the total_laid_off was analyzed, accounting for absolute and percentage changes

-- 3.5 We check the "Rolling Totals of total_laid_off by month and year"
WITH month_year_layoffs AS (
	SELECT 
		SUBSTRING(`date`,1,7) AS dates,	
		SUM(total_laid_off) AS total_layoffs
	FROM layoffs_staging_2
	GROUP BY dates
	ORDER BY dates)
SELECT dates, total_layoffs,
	   SUM(total_layoffs) OVER(ORDER BY dates) AS rolling_total
FROM month_year_layoffs
ORDER BY `dates`;

-- 3.6 : We "rank the countries by the total layoffs per year", then find the top 5 companies per year with the highest total layoffs
WITH yearly_layoffs AS (
	SELECT company, 
		   YEAR(`date`) AS `year`, 
           SUM(total_laid_off) AS total_layoffs
	FROM layoffs_staging_2
		GROUP BY company, `year`),
yearly_ranks AS (
	SELECT company, `year`, total_layoffs, 
		DENSE_RANK() OVER(PARTITION BY `year` ORDER BY total_layoffs DESC) AS yearly_rank
	FROM yearly_layoffs)
SELECT *
FROM yearly_ranks
	WHERE yearly_rank <=5
		AND `year` IS NOT NULL
	ORDER BY `year`ASC, total_layoffs DESC;
-- Result : The top 5 companies with the highest layoffs were found per year


-- ====================================================
-- 4. Layoffs Across Industries, Countries and Stages
-- ====================================================

-- 4.1 : Industries
-- 4.1.1 : We check the "industry with the highest total layoffs"
SELECT industry, SUM(total_laid_off) AS total_layoffs
FROM layoffs_staging_2
WHERE industry IS NOT NULL
	GROUP BY industry
	ORDER BY total_layoffs DESC;
-- Result : Consumer industry saw the highest total layoffs of 45182 between 2020/3/11 and 2023/3/6

-- 4.1.2 : We check the "industry with the highest number of layoff events"
SELECT industry, COUNT(*) AS layoff_events
FROM layoffs_staging_2
WHERE industry IS NOT NULL
	GROUP BY industry
	ORDER BY layoff_events DESC;
-- Result : Finance industry saw the highest number of layoff events of 239 across this period

-- 4.1.3 : We check "Industry-wise layoffs across different years"
SELECT industry, YEAR(`date`) AS `year`, SUM(total_laid_off) AS total_layoffs
FROM layoffs_staging_2
WHERE industry IS NOT NULL
	GROUP BY industry, YEAR(`date`)
	ORDER BY industry;
-- Result : Industry-wise layoffs across different years was obtained
    
-- 4.2 : Country
-- 4.2.1 : We check the country with the "highest total layoffs"
SELECT country, SUM(total_laid_off) total_layoffs
FROM layoffs_staging_2
WHERE country IS NOT NULL
	GROUP BY country
	ORDER BY total_layoffs DESC;
-- Result : United States saw the highest total layoffs of 256559 between 2020/3/11 and 2023/3/6

-- 4.2.2 : We check the country with the "highest number of layoff events"
SELECT country, COUNT(*) layoffs_events
FROM layoffs_staging_2
WHERE country IS NOT NULL
	GROUP BY country
	ORDER BY layoffs_events DESC;
-- Result : United States saw the highest number of layoff events, totalling to 1294 across this period
    
--  4.2.3 : We check "Country-wise layoffs across different years"
SELECT country, YEAR(`date`) AS `year`, SUM(total_laid_off) AS total_layoffs
FROM layoffs_staging_2
WHERE country IS NOT NULL
	GROUP BY country, `year`
	ORDER BY country;
-- Result : Country-wise layoffs across different years was obtained
    
-- 4.2.4 We check the "Country-wise percentage contribution to global workforce layoffs"
SELECT country, 
	SUM(total_laid_off) AS country_layoff, 
    ROUND((SUM(total_laid_off) / SUM(SUM(total_laid_off)) OVER()) * 100,2) AS global_contribution_percentage
FROM layoffs_staging_2
WHERE country IS NOT NULL AND total_laid_off IS NOT NULL
	GROUP BY country
	ORDER BY global_contribution_percentage DESC;
-- Result : United States has the highest % contribution to global workforce layoff, accounting to 66.87 % of layoffs

-- 4.3 Company Stage
-- 4.3.1 We check the stage with the "highest total layoffs"
SELECT stage, SUM(total_laid_off) total_layoffs
FROM layoffs_staging_2
WHERE stage IS NOT NULL
	GROUP BY stage
	ORDER BY total_layoffs DESC;
-- Result : Companies at Post-IPO saw the highest total layoffs of 204132 between 2020/3/11 and 2023/3/6

-- 4.3.2 We check the company stage with the "highest number of layoff events"
SELECT country, COUNT(*) layoffs_events
FROM layoffs_staging_2
WHERE stage IS NOT NULL
	GROUP BY country
	ORDER BY layoffs_events DESC;
-- Result : United States saw the highest number of layoff events, totalling to 1291 across this period
    
--  4.3.3 : We check "Stage-wise layoffs across different years"
SELECT stage, YEAR(`date`) AS `year`, SUM(total_laid_off) AS total_layoffs
FROM layoffs_staging_2
WHERE stage IS NOT NULL
	GROUP BY stage, `year`
	ORDER BY stage;
-- Result : Stage-wise layoffs across different years was obtained


-- ============================================
-- 5. Layoff Severity and Complete Shutdowns
-- ============================================

-- 5.1 : We check the "distribution of layoffs by percentage severity"
SELECT 
	CASE WHEN percentage_laid_off <= 0.10 THEN 'Low'
		 WHEN percentage_laid_off <= 0.25 THEN 'Medium'
         WHEN percentage_laid_off <= 0.50 THEN 'High'
         WHEN percentage_laid_off < 1 THEN 'Very High'
         WHEN percentage_laid_off = 1 THEN 'Complete'
	END AS severity,
    COUNT(*) AS event_distribution,
    ROUND((COUNT(*) / SUM(COUNT(*)) OVER())*100,2) AS '%_contribution'
FROM layoffs_staging_2
WHERE percentage_laid_off IS NOT NULL
    GROUP BY severity
    ORDER BY 
		CASE WHEN severity = 'Low' THEN 1
			 WHEN severity = 'Medium' THEN 2
             WHEN severity = 'High' THEN 3
             WHEN severity = 'Very High' THEN 4
             ELSE 5
		END;
-- Result : Distributions of different severity level(defined for analytical classification and are NOT industry standards) was calculated

-- 5.2 : We check the "number of companies with 100% layoffs"
SELECT company, percentage_laid_off, total_laid_off
FROM layoffs_staging_2
WHERE percentage_laid_off = 1;

SELECT COUNT(*) total_layoff_counts
FROM layoffs_staging_2
WHERE percentage_laid_off = 1;
-- Result : About 116 companies completely laid_off and possibly went out of business 2020/3/11 and 2023/3/6

-- 5.3 : We analyze the "funding raised by the companies laid off completely" to see how big these companies were
SELECT company, percentage_laid_off, total_laid_off, funds_raised_millions
FROM layoffs_staging_2
WHERE percentage_laid_off = 1
	ORDER BY funds_raised_millions DESC;
-- Result : Britishvolt was the company with the highest funds raised but completely laid off employees

-- 5.4 : We identify the "industries with the highest number of complete layoffs"
SELECT industry, COUNT(*) AS layoffs_count
FROM layoffs_staging_2
WHERE percentage_laid_off = 1
	GROUP BY industry
    ORDER BY layoffs_count DESC;
-- Result : Retail and Food industries have the highest number of complete layoffs across this period, accounting both to 13

-- 5.5 : We identify the "countries with the highest number of complete layoffs"
SELECT country, COUNT(*) AS layoffs_count
FROM layoffs_staging_2
WHERE percentage_laid_off = 1
	GROUP BY country
    ORDER BY layoffs_count DESC;
-- Result : United States have the highest number of complete layoffs across this period, accounting both to 73

-- 5.6 : We compare the "funding raised by companies with complete layoffs v/s companies with non-complete layoffs"
SELECT 
	AVG(
		CASE WHEN percentage_laid_off = 1 THEN funds_raised_millions END
        ) AS funds_complete_layoffs,
	AVG(
		CASE WHEN percentage_laid_off <> 1 THEN funds_raised_millions END 
        ) AS funds_noncomplete_layoffs
FROM layoffs_staging_2;
-- Result : Companies with non-complete layoffs have a higher average funding share

-- 5.7 : We check companies with "severe layoff percentage but relatively small absolute layoffs"
-- We define High Severe Layoffs if percentage_laid_off >= 50% 
-- and Low Absolute Layoff if total_laid_off <= 50
SELECT *,
	CASE WHEN percentage_laid_off = 1 THEN 'Complete'
		 WHEN percentage_laid_off >= 0.75 THEN 'Very Severe'
         WHEN percentage_laid_off >= 0.5 THEN 'Severe'
	END AS severity
FROM layoffs_staging_2
WHERE percentage_laid_off >= 0.50 
	AND total_laid_off <= 50
ORDER BY percentage_laid_off DESC, total_laid_off ASC;
-- Result : Some companies saw severe workforce reductions by 50-100% but there absolute no. of effected workforce remain very small.
-- This suggests that these could be small startups or vulnerable organizations that were heavily downsized or completely shut down


-- ===============================
-- 6. Funding X Layoffs Trends
-- ===============================

-- 6.1 : We analyze the "Funding categories along with the average layoffs observed per category"
SELECT 
	CASE WHEN funds_raised_millions < 10 THEN 'Very Low Funding'
		 WHEN funds_raised_millions < 50 THEN 'Low Funding'
         WHEN funds_raised_millions < 100 THEN 'Moderate Funding'
         WHEN funds_raised_millions < 500 THEN 'High Funding'
         WHEN funds_raised_millions > 500 THEN 'Very High Funding'
         ELSE 'Unknown'
	END AS funding_categories,
    AVG(total_laid_off) AS average_layoffs
FROM layoffs_staging_2
	GROUP BY funding_categories
	ORDER BY 
		CASE WHEN funding_categories = 'Very Low Funding' THEN 1
			 WHEN funding_categories = 'Low Funding' THEN 2 
             WHEN funding_categories = 'Moderate Funding' THEN 3
             WHEN funding_categories = 'High Funding' THEN 4
             WHEN funding_categories = 'Very High Funding' THEN 5
             ELSE 6
		END;
-- Result : We observe Very High Funded category companies observed highest average layoffs, accounting to average 442.5590

-- 6.2 : We check the "companies with high funds and high layoffs"
-- We define, high funding : funds_raised_million > 500M dollars and high layoffs : total_laid_off >= 5000
SELECT company, SUM(total_laid_off) AS total_layoffs, SUM(funds_raised_millions) AS total_funds_raised_million
FROM layoffs_staging_2
	GROUP BY company
	HAVING total_layoffs >= 5000 AND total_funds_raised_million > 500
    ORDER BY total_layoffs DESC;
-- Result : Meta had the highest total_layoffs of 11000, despite raising very high funds of about 260B across this period

-- 6.3 : We analyze the "Layoffs per 1 million dollar per company"
WITH company_data AS (
	SELECT company,
		SUM(total_laid_off) AS total_layoffs,
		MAX(funds_raised_millions) AS max_funds
	FROM layoffs_staging_2
	WHERE total_laid_off IS NOT NULL AND funds_raised_millions IS NOT NULL
		GROUP BY company)
SELECT company, total_layoffs, max_funds,
	ROUND(total_layoffs / max_funds,2) AS layoff_per_million
FROM company_data 
WHERE max_funds > 0
	ORDER BY layoff_per_million DESC;
-- Result : Layoffs/Million funds was reported. 
-- The highest ratio reported was for Microsoft, accounting to 10000 layoff/million funds raised


-- =============================================================
-- 7. Concentration of Layoffs and Recurring Layoffs Analysis
-- =============================================================

-- For all rankings, we consider the top N companies only, and do not concern us with ties -> We will use row_number()
-- 7.1 : We analyze the "Percentage of Total Layoffs contributed by the Top 10 companies"
WITH company_ranks AS (
	SELECT company,
		SUM(total_laid_off) AS total_layoffs,
		ROW_NUMBER() OVER(ORDER BY SUM(total_laid_off) DESC) AS layoff_rank
	FROM layoffs_staging_2
	WHERE total_laid_off IS NOT NULL
		GROUP BY company)
SELECT 
	ROUND(SUM(total_layoffs) / (SELECT SUM(total_layoffs) FROM company_ranks)*100, 2) 
		AS percentage_share_layoffs
FROM company_ranks
WHERE layoff_rank <=10;
-- Result : The top 10 companies based on cumulative layoffs accounted for 25.69 %, roughly a quarter of all recorded layoffs.

-- 7.2 : Further, we analyze the "Cumulative contribution of the Top 5/10/20/50 companies in the layoff shares"
WITH company_ranks AS (
	SELECT company,
		SUM(total_laid_off) AS total_layoffs,
		ROW_NUMBER() OVER(ORDER BY SUM(total_laid_off) DESC) AS layoff_rank
	FROM layoffs_staging_2
	WHERE total_laid_off IS NOT NULL
		GROUP BY company
	)
SELECT 
	'Top 5' AS company_group,
    SUM(CASE WHEN layoff_rank <= 5 THEN total_layoffs ELSE 0 END) AS layoffs,
    ROUND((SUM(CASE WHEN layoff_rank <= 5 THEN total_layoffs ELSE 0 END) / SUM(total_layoffs))*100,2) AS share_percentage
FROM company_ranks
	UNION ALL
SELECT 
	'Top 10' AS company_group,
    SUM(CASE WHEN layoff_rank <= 10 THEN total_layoffs ELSE 0 END) AS layoffs,
    ROUND((SUM(CASE WHEN layoff_rank <= 10 THEN total_layoffs ELSE 0 END) / SUM(total_layoffs))*100,2) AS share_percentage
FROM company_ranks
	UNION ALL
SELECT 
	'Top 20' AS company_group,
    SUM(CASE WHEN layoff_rank <= 20 THEN total_layoffs ELSE 0 END) AS layoffs,
    ROUND((SUM(CASE WHEN layoff_rank <= 20 THEN total_layoffs ELSE 0 END) / SUM(total_layoffs))*100,2) AS share_percentage
FROM company_ranks
	UNION ALL
SELECT 
	'Top 50' AS company_group,
    SUM(CASE WHEN layoff_rank <= 50 THEN total_layoffs ELSE 0 END) AS layoffs,
    ROUND((SUM(CASE WHEN layoff_rank <= 50 THEN total_layoffs ELSE 0 END) / SUM(total_layoffs))*100,2) AS share_percentage
FROM company_ranks;
-- Result : Layoffs are significantly concentrated among the top small proportion of companies, where top 10 companies contributes 
-- to nearly 25% and top 5 contributes to nearly 16% of all the layoffs. Hence, a significant proportion of layoffs was driven by
-- a small group of companies rather than being distributed across all the companies.

-- 7.3 : We analyze companies with "repeated layoffs over the period" and summarize them
SELECT company,
	COUNT(*) AS layoffs_events,
    MIN(`date`) AS first_layoff,
    MAX(`date`) AS latest_layoff,
    DATEDIFF(MAX(`date`),MIN(`date`)) AS 'in_between_period(days)',
    SUM(total_laid_off) AS total_layoff
FROM layoffs_staging_2
	WHERE total_laid_off IS NOT NULL
	GROUP BY company
	HAVING COUNT(*) > 1
	ORDER BY layoffs_events DESC;
-- Result : We summarized the companies with repeated layoffs, accounting the first/latest layoff and the period between them
-- and the cumulative affected workforce in those layoffs

-- 7.4 : We analyze the "time interval between successive layoffs for each company"
WITH company_layoff AS (
    SELECT DISTINCT company,`date`
    FROM layoffs_staging_2
    WHERE `date` IS NOT NULL
), previous_layoff AS (
    SELECT company, `date`,	
		LAG(`date`) OVER(PARTITION BY company ORDER BY `date`) AS previous_date
    FROM company_layoff
)
SELECT company,`date` AS current_layoff, previous_date,
    DATEDIFF(`date`, previous_date) AS days_since_previous
FROM previous_layoff
WHERE previous_date IS NOT NULL
	ORDER BY company, `date`;
    
-- 7.5 : We "Identify companies with multiple layoffs within a short period"
-- We define : Short Period = Within 180 days
WITH company_layoff AS(
	SELECT company, `date`
	FROM layoffs_staging_2
	WHERE `date` IS NOT NULL
), previous_layoff AS (
	SELECT company, `date`,
		LAG(`date`) OVER(PARTITION BY company ORDER BY `date`) AS previous_layoff
	FROM company_layoff
), layoff_between_period AS (
	SELECT company, `date` AS current_layoff, previous_layoff,
		DATEDIFF(`date`, previous_layoff) AS days_in_between
	FROM previous_layoff
	WHERE previous_layoff IS NOT NULL
)
SELECT *,
	CASE WHEN days_in_between BETWEEN 0 AND 1 THEN 'Potentially same/closely related event'
		 WHEN days_in_between BETWEEN 2 AND 30 THEN 'Very short-interval layoffs'
         WHEN days_in_between BETWEEN 31 AND 180 THEN 'Short-term recurring layoffs'
	END 'Interpretation'
FROM layoff_between_period 
WHERE days_in_between <= 180
	ORDER BY days_in_between, company;
-- Result : We observe very short period of 0 to 1 days, that can suggest that some separate layoff events can be part of the same
-- workforce restructuring events or multi-phase layoffs rather than separate layoff events, hence, these should be classified 
-- as potentially same events or very closely related events


-- ===============================================
-- 8. Miscellaneous Rolling and Yearly Rankings
-- ===============================================

-- 8.1 We calculate the monthly rolling layoffs
WITH month_wise_layoffs AS (
	SELECT SUBSTRING(`date`,1,7) AS months, SUM(total_laid_off) AS monthly_layoffs
	FROM layoffs_staging_2
	GROUP BY SUBSTRING(`date`,1,7)
)
SELECT months, monthly_layoffs,
	   SUM(monthly_layoffs) OVER(ORDER BY months) AS monthly_rolling_total
FROM month_wise_layoffs
WHERE months IS NOT NULL;
-- Result : Monthly rolling total layoffs was calculated

-- 8.2 We calculate the yearly rolling layoffs
WITH year_wise_layoffs AS (
	SELECT YEAR(`date`) AS years, SUM(total_laid_off) AS yearly_layoffs
	FROM layoffs_staging_2
	GROUP BY YEAR(`date`) 
)
SELECT years, yearly_layoffs,
	   SUM(yearly_layoffs) OVER(ORDER BY years) AS yearly_rolling_total
FROM year_wise_layoffs
WHERE years IS NOT NULL;
-- Result : Yearly rolling total layoffs was calculated

-- 8.3 : We rank the countries by total layoffs within each year and check the top 5 countries per year
WITH country_yearly_layoffs AS (
	SELECT country, 
		YEAR(`date`) AS `year`,
		SUM(total_laid_off) AS total_layoffs
	FROM layoffs_staging_2
	GROUP BY country, `year`
), yearly_country_ranking AS (
SELECT `year`,country, total_layoffs,
	DENSE_RANK() OVER(PARTITION BY `year` ORDER BY total_layoffs DESC) AS ranking
FROM country_yearly_layoffs
WHERE `year` IS NOT NULL AND total_layoffs IS NOT NULL
)
SELECT *
FROM yearly_country_ranking
WHERE ranking <=5;
-- Result : Country wise ranking of total layoffs within each year was calculated and the top 5 country was identified

-- 8.4 : We identify the countries repeatedly appearing in yearly Top 5
WITH country_yearly_layoffs AS (
	SELECT country, 
		YEAR(`date`) AS `year`,
		SUM(total_laid_off) AS total_layoffs
	FROM layoffs_staging_2
	GROUP BY country, `year`
), yearly_country_ranking AS (
	SELECT `year`,country, total_layoffs,
		DENSE_RANK() OVER(PARTITION BY `year` ORDER BY total_layoffs DESC) AS ranking
	FROM country_yearly_layoffs
	WHERE `year` IS NOT NULL AND total_layoffs IS NOT NULL
), top_5_country AS (
	SELECT *
	FROM yearly_country_ranking
	WHERE ranking <=5
)
SELECT country, 
	COUNT(*) AS top_5_appearances,
    GROUP_CONCAT(`year` ORDER BY `year`)AS years_appeared
FROM top_5_country
GROUP BY country
	ORDER BY top_5_appearances DESC;
-- Result : We identified the countries that appeared repeatedly in top 5 across this period
-- India and United States appear the most number of times in top 5, accounting to 4 times each

-- 8.5 : Similarly, we identify the companies repeatedly appearing in yearly Top 5 by total layoffs each year
WITH company_yearly_layoffs AS (
	SELECT company, 
		YEAR(`date`) AS `year`,
		SUM(total_laid_off) AS total_layoffs
	FROM layoffs_staging_2
	GROUP BY company, `year`
), yearly_company_ranking AS (
	SELECT `year`,company, total_layoffs,
		DENSE_RANK() OVER(PARTITION BY `year` ORDER BY total_layoffs DESC) AS ranking
	FROM company_yearly_layoffs
	WHERE `year` IS NOT NULL AND total_layoffs IS NOT NULL
), top_5_company AS (
	SELECT *
	FROM yearly_company_ranking
	WHERE ranking <=5
)
SELECT company, 
	COUNT(*) AS top_5_appearances,
    GROUP_CONCAT(`year` ORDER BY `year`) AS years_appeared
FROM top_5_company
GROUP BY company
	ORDER BY top_5_appearances DESC;
-- Result : We identified the companies that appeared repeatedly in top 5 across this period
-- Amazon appear the most number of times in top 5, accounting to 2 times