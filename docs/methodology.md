# Methodology

## 1. Project Overview

This project analyzes a dataset of company layoffs using **MySQL (Primarily), Python and Jupyter Notebook** . \
The primary objective is to transform the raw dataset into a clean, validated dataset and perform exploratory and advanced SQL analysis to identify meaningful patterns in layoffs, funding, companies, industries, countries, and time.

The analysis follows this pipeline:

**Raw Dataset → Data Staging → Data Cleaning → Data Validation → Exploratory Analysis + Advanced Analysis → Python Visualization → Insights and Conclusion**

The project is organized into three SQL stages:

1. `01_data_cleaning.sql`
2. `02_data_validation.sql`
3. `03_exploratory_analysis.sql`

The project also uses `Python/Jupyter Notebook` to transform selected analytical outputs into visualizations, documented in:

1. `visualization.ipynb`
2. `..\charts`

## 2. Data Staging

The raw dataset is first loaded into staging tables so that transformations can be performed without modifying the original source data.
The primary staging tables are:

- `layoffs_staging` 
- `layoffs_staging_2`

`layoffs_staging_2` is used as the final cleaned working table for validation and analysis.
This staging approach will improve reproducibility and preserves the original staged data.

---

# 3. Data Cleaning

Data cleaning is performed in `01_data_cleaning.sql`.

The cleaning process consists of:

1. Duplicate detection and removal
2. Text standardization
3. Encoding-error correction
4. Categorical-value standardization
5. Date conversion
6. Missing-value handling
7. Justified imputations
8. Removal of unusable records
9. Removal of temporary columns

## 3.1 Duplicate Detection and Removal

Potential duplicate records are identified using the `ROW_NUMBER()` window function.

The following fields are used to determine duplicate records:

- `company`, `location`, `industry`, `total_laid_off`, `percentage_laid_off`, `date`, `stage`, `country`, `funds_raised_millions`

Records are partitioned across these attributes and assigned a row number.

The first occurrence is retained, while records with `row_num >= 2` are removed from `layoffs_staging_2`.

The dataset is subsequently checked to ensure that duplicate records have been successfully removed.

## 3.2 Text Standardization

Text fields are examined for inconsistent formatting, whitespace, spelling variations, and character-encoding problems.

### Company

Leading and trailing whitespace is removed using `TRIM()` to ensure consistent grouping of company names.

### Location

Known character-encoding errors are corrected:

| Incorrect Value | Correct Value |
|---|---|
| `DÃ¼sseldorf` | `Düsseldorf` |
| `FlorianÃ³polis` | `Florianópolis` |

Other unusual location values are retained unless a correction can be established with sufficient confidence.

### Industry

Blank industry values are converted to `NULL`.

Different representations of the Crypto industry are standardized to `Crypto`.

### Stage

Missing stage values are retained as `NULL` because there is insufficient information to reliably infer the correct stage.

### Country

Country names are standardized where formatting inconsistencies are identified.

For example: `United States.` → `United States`

---

# 4. Date Standardization

The original `date` field is converted from text into the MySQL `DATE` data type.

The conversion uses:

```sql
STR_TO_DATE(`date`, '%m/%d/%Y')
```

This allows reliable:

- Year and Month extraction
- Year-over-year calculations
- Rolling calculations
- Date-difference calculations
- Temporal trend analysis

---

# 5. Missing Value Handling

Missing values are handled according to the characteristics of each variable.

The principle we follow is:

> *A missing value is not replaced unless a reliable value can be inferred from the available data.*

## 5.1 Industry Imputation

If the same company appears in another record with a non-NULL industry, that known industry can be used to fill a missing industry value.

For example:

```text
Airbnb → Travel
Airbnb → NULL
```

can be standardized to:

```text
Airbnb → Travel
Airbnb → Travel
```

If no reliable industry value exists for a company, the value remains `NULL`.

## 5.2 Layoff Measures

Missing values in:

- `total_laid_off`
- `percentage_laid_off`

are not arbitrarily imputed.

Recovering one from the other would require additional information, such as the relevant company workforce size. Therefore, missing values are retained as `NULL`.

## 5.3 Funding

Missing values in `funds_raised_millions` are also retained as `NULL`.

A missing funding value is not interpreted as zero funding.

---

# 6. Removal of Unusable Records

Records where both primary layoff measures are missing:

- `total_laid_off IS NULL AND percentage_laid_off IS NULL`

are removed.

Such records contain no usable absolute or relative measure of the layoff event and therefore have limited value for the primary analysis.

Records containing at least one of these measures are retained.

---

# 7. Data Validation

The cleaned dataset is validated using `02_data_validation.sql`.

Validation determines whether the cleaned dataset is structurally correct, internally consistent, and suitable for exploratory analysis.

Validation covers:

- Table structure
- Data types
- Duplicate records
- Blank values
- Encoding errors
- Date validity
- Numeric ranges
- Logical consistency
- Missingness
- Outliers
- Record completeness

---

# 8. Exploratory Data Analysis

Basic exploratory and Advanced analysis is performed using `03_exploratory_analysis.sql`.

## 8.1 Overall Layoffs and Funding

The initial analysis establishes the scale and temporal coverage of the dataset.

It examines:

- Earliest and latest layoff dates
- Overall number of layoffs
- Minimum and maximum layoff percentages
- Minimum and maximum reported funding

## 8.2 Companies with Highest Layoffs and Funding

Companies are analyzed based on:

- Highest individual layoff events
- Maximum layoff event
- Highest cumulative layoffs
- Highest funding in a single record
- Substantial funding and substantial layoffs

## 8.3 Layoffs by Industry, Country and Stage

Layoffs are aggregated across:

- Industry
- Country
- Company stage

The primary measure is `SUM(total_laid_off)`. The analysis focuses on identifying whether layoffs are:

- Geographically concentrated
- Industry-specific
- Broadly distributed across sectors or disperesed
- Concentrated among particular company stages

## 8.4 Complete Workforce Layoffs

Records where `percentage_laid_off = 1` are analyzed separately.

The analysis considers the number of complete-layoff records, the absolute number of employees affected, and the funding associated with the complete layoffs.

## 8.5 Temporal and Rolling Layoff Analysis

Monthly and yearly layoffs are analyzed using the standardized `date` field.

The analysis includes:

- Monthly layoffs
- Rolling monthly totals
- Yearly totals
- Cumulative yearly layoffs
- Year-over-year changes
- Year-over-year percentage changes
- Rise/decline classification

The `LAG()` window function is used to compare a period with its preceding period.
YoY % change is calculated as:

```text 
((Current Year Layoffs - Previous Year Layoffs) / Previous Year Layoffs ) × 100
```         

---

# 9. Further Advanced Analysis

## 9.1 Recurring Layoffs

Companies with multiple layoff events are identified using the number of records associated with each company.

The analysis includes:

- Number of separate layoff events
- First recorded layoff
- Most recent recorded layoff
- Time between consecutive layoff events
- Total layoffs across recurring events

The `LAG()` function is used to compare each layoff event with the previous event for the same company.

Very short intervals, including 0–1 day gaps, are examined carefully because they may represent closely related announcements or multiple records associated with a single restructuring process.

## 9.2 Layoff Concentration

Companies are ranked according to total layoffs.

The cumulative contribution of the:

- Top 5
- Top 10
- Top 20
- Top 50

companies is calculated.

The concentration percentage is:

```text
Top-N Company Layoffs / Total Dataset Layoffs × 100
```

This determines whether a relatively small number of companies account for a disproportionate share of recorded layoffs.

## 9.3 Funding and Layoff Relationship

The analysis investigates:

- Highly funded companies with large layoffs
- Layoffs per $1M of funding
- Funding categories (based on our assumptions NOT a business standard)
- Companies with high layoff percentages but small absolute layoffs
- Whether highly funded companies account for a disproportionate share of layoffs

When funding is treated as a company-level cumulative figure, `MAX(funds_raised_millions)` is preferred for company-level comparisons rather than summing repeated funding values across multiple layoff records.

## 9.4 Funding Categories

Companies may be categorized as:

| Funding Range | Category |
|---|---|
| `< $10M` | Very Low Funding |
| `$10M–$50M` | Low Funding |
| `$50M–$100M` | Moderate Funding |
| `$100M–$500M` | High Funding |
| `> $500M` | Very High Funding |

These categories are used to compare layoff behavior across funding levels.

## 9.5 Yearly Country Rankings

Country-level layoffs are aggregated by year and ranked using window functions.

The analysis identifies:

- Country ranking within each year
- Top 5 countries per year
- Countries repeatedly appearing in yearly Top 5

`DENSE_RANK()` is used where tied values should share the same ranking. `ROW_NUMBER()` can be used when exactly five entries per year are required.

## 9.6 Yearly Company Rankings

Companies are ranked within each year based on total layoffs.

The analysis identifies:

- Yearly company rankings
- Top 5 companies per year
- Companies repeatedly appearing in yearly Top 5 rankings

---

# 10. Visualization

After the SQL analysis, selected analytical outputs are visualized using `visualizations.ipynb`.
Python is used primarily as a visualization layer only. The notebook uses the cleaned analytical data and selected SQL-derived results to generate charts that communicate major findings more effectively.

The visualizations include:

- Yearly and Monthly Rolling Layoff Trend
- Top Companies and Top Countries by Total Layoffs
- Layoff Severity Distribution
- Layoff Concentration 
- Funding v/s Total Layoffs
- Companies with the Most Separate Layoff Events

---

# 11. Interpretation Principles

## Absolute Layoffs vs. Layoff Percentage

`total_laid_off` and `percentage_laid_off` measure different dimensions of severity.

A large company may lay off thousands of employees while representing a relatively small percentage of its workforce. A small company may lay off fewer employees but represent 100% of its workforce.

Both measures are therefore analyzed separately.

## Layoff Frequency vs. Layoff Magnitude

The number of separate layoff events and total employees laid off are different measures.

A company with many small restructuring events may have fewer total layoffs than a company with one extremely large event.

Both measures are therefore analyzed separately.

## Missing Values

NULL values are not automatically interpreted as zero. They represent unavailable or unreported information.

## Outliers

Unusually large values are investigated rather than automatically removed. An extreme observation may still be a valid event.

## Correlation vs. Causation

Relationships observed between funding and layoffs are interpreted as associations within the dataset. 
The analysis does not establish that funding levels directly cause layoffs.

## Dataset Scope

The dataset represents recorded or reported layoff events and should not be interpreted as a complete census of every layoff occurring during the period.

---

# 11. Limitations

Several limitations was considered when interpreting the results, including:

- Missing Total Workforce Information to impute NULL values
- Missing Company Size to intepret severity of absolute layoffs
- Extreme Values can influence the statistics and visualizations

# 12. Reproducibility

The complete analysis can be reproduced by executing the SQL files in the following order:

```text
01_data_cleaning.sql
        ↓
02_data_validation.sql
        ↓
03_exploratory_analysis.sql
        ↓
visualizations.ipynb
        ↓
     Insights
```

The final cleaned dataset is exported as:

```text
data/cleaned/layoffs_cleaned.csv
```

The raw dataset is preserved separately as:

```text
data/raw/layoffs.csv
```

---

# 13. Project Workflow Summary

```text
                    RAW DATA
                       │
                       ▼
                 DATA STAGING
                       │
                       ▼
         DUPLICATE DETECTION AND REMOVAL
                       │
                       ▼
             TEXT STANDARDIZATION
                       │
                       ▼
               DATE CONVERSION
                       │
                       ▼
             MISSING VALUE HANDLING
                       │
                       ▼
             JUSTIFIED IMPUTATION
                       │
                       ▼
            REMOVE UNUSABLE RECORDS
                       │
                       ▼
                DATA VALIDATION
                       │
                       ▼
          ┌─────────────────────────────────┐
          │  EXPLORATORY + ADVANCED SQL     │
          │                                 │
          │ • Temporal Analysis             │
          │ • Company Analysis              │
          │ • Industry Analysis             │
          │ • Country Analysis              │
          │ • Severity Analysis             │
          │ • Recurring Layoffs             │
          │ • Concentration Analysis        │
          │ • Funding Analysis              │
          │ • Yearly Rankings               │
          └────────────────┬────────────────┘
                           │
                           ▼
                PYTHON VISUALIZATION
                           │
                           ▼
                  CHARTS & NOTEBOOK
                           │
                           ▼
                BUSINESS INTERPRETATION
                           │
                           ▼
                    FINAL INSIGHTS
```

---

# 13. SQL Files and Their Roles

| File | Purpose |
|---|---|
| `01_data_cleaning.sql` | Duplicate removal, standardization, datatype conversion, missing-value handling, imputation and removal of unusable records |
| `02_data_validation.sql` | Structural, numerical, logical, missing-value, duplicate and outlier validation |
| `03_exploratory_analysis.sql` | Descriptive analysis of layoffs, companies, industries, countries, stages, funding and temporal trends, recurring layoffs, concentration analysis, rolling trends, yearly rankings and funding-related analysis |


The methodology ensures that conclusions are derived from a cleaned, validated and systematically analyzed dataset while retaining genuine observations and explicitly documenting data limitations.
