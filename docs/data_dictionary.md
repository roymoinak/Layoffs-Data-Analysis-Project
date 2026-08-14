# Data Dictionary

## Dataset Overview

This dataset contains records of company layoffs, including information about the company, location, industry, number and percentage of employees laid off, funding, company stage, country, and date of the layoff event.

The dataset was cleaned and standardized using MySQL before being used for exploratory and advanced data analysis.

The final cleaned dataset is stored as:

`data/cleaned/layoffs_cleaned.csv`

---

## Data Dictionary

| Column | Data Type | Description | Null Allowed | Notes |
|---|---|---|---|---|
| `company` | TEXT | Name of the company conducting the layoff | Yes | Leading/trailing whitespace removed |
| `location` | TEXT | City or location associated with the layoff event | Yes | Known encoding issues such as Düsseldorf and Florianópolis were corrected |
| `industry` | TEXT | Industry or business sector of the company | Yes | Blank values converted to NULL; Crypto variants standardized to `Crypto`; some values imputed where reliable information existed |
| `total_laid_off` | INT | Number of employees laid off in the recorded event | Yes | Non-negative; NULL retained where the original source did not provide the value |
| `percentage_laid_off` | DECIMAL | Proportion of the company's workforce laid off in the event | Yes | Represented as a decimal between 0 and 1; e.g. `1` represents 100% |
| `date` | DATE | Date on which the layoff event was recorded | Yes | Converted from text to MySQL DATE format |
| `stage` | TEXT | Funding or business stage of the company at the time of the layoff | Yes | NULL values retained because stage could not be reliably inferred |
| `country` | TEXT | Country associated with the company/layoff event | Yes | Standardized country names; `United States.` corrected to `United States` |
| `funds_raised_millions` | DECIMAL | Total funds raised by the company, expressed in millions of the relevant currency | Yes | NULL retained where funding information was unavailable |

---

## Important Variable Interpretations

### `total_laid_off`

Represents the absolute number of employees laid off in a recorded event.

For example:

`500` → 500 employees were laid off.

This variable is used extensively in the analysis of total layoffs, company rankings, country rankings, industry trends, and rolling layoffs.

---

### `percentage_laid_off`

Represents the proportion of the company's workforce that was laid off.

The values are stored as decimals:

| Value | Interpretation |
|---:|---|
| `0.10` | 10% |
| `0.25` | 25% |
| `0.50` | 50% |
| `1.00` | 100% |

A value of `1` therefore indicates a complete workforce layoff according to the dataset.

---

### `funds_raised_millions`

Represents funding raised by the company in millions dollars.

For example:

`500` → 500 million dollars.

This variable is used to investigate relationships between company funding and layoffs.

When comparing company-level funding, the maximum available funding value is preferred over summing repeated funding values across multiple layoff records, since funding may represent a cumulative company-level figure rather than funding associated with each individual layoff event.

---

### `date`

The original date field was converted from text into the MySQL `DATE` data type.

This allows reliable:

- Yearly analysis
- Monthly analysis
- Year-over-year (YoY) comparisons
- Rolling calculations
- Time-gap calculations between layoffs

---

## Data Cleaning Decisions

The following transformations were applied during the cleaning process.

### Duplicate Records

Exact duplicate records were identified using `ROW_NUMBER()` with partitioning across the complete set of dataset attributes.

Duplicate records beyond the first occurrence were removed.

---

### Text Standardization

#### Company

Leading and trailing whitespace was removed using `TRIM()`.

#### Location

Known character-encoding errors were corrected:

| Original | Corrected |
|---|---|
| `DÃ¼sseldorf` | `Düsseldorf` |
| `FlorianÃ³polis` | `Florianópolis` |

#### Industry

Blank industry values were converted to `NULL`.

Different representations of the Crypto industry were standardized to: `Crypto`

#### Country

`United States.` was standardized to: `United States`

---

### Missing Industry Values

Where a company had a missing industry value but another record for the same company contained a reliable non-NULL industry, the missing value was imputed using the available company-level information.

Companies for which a reliable industry could not be determined were left as `NULL`.

---

### Missing Numeric Values

Missing values in:

- `total_laid_off`
- `percentage_laid_off`
- `funds_raised_millions`

were retained as `NULL` when no sufficiently reliable information was available.

These values are handled appropriately during subsequent exploratory analysis rather than being replaced with arbitrary assumptions.

---

### Records with No Layoff Measures

Records where both:

- `total_laid_off`
- `percentage_laid_off`

were NULL were removed because they provide no usable information for the primary layoff analysis.

---

## Validation Rules

The cleaned dataset was validated using the following checks:

1. Exact duplicate records
2. Blank textual values
3. Known character-encoding errors
4. Correct data types
5. Valid date range
6. Non-negative total layoffs
7. Percentage laid off between 0 and 1
8. Non-negative funding values
9. Logical consistency Extreme layoff or funding values investigation
10. Missing-value proportions
11. Records missing both primary layoff measures

Unusual observations were investigated rather than automatically removed, as extreme values may represent genuine events.

---

## Dataset Limitations

The dataset contains missing information for several variables. In particular, `total_laid_off`, `percentage_laid_off`, `industry`, `stage`, and `funds_raised_millions` may contain NULL values.

The dataset should therefore be interpreted as a record of **reported layoff events**, rather than a complete census of all layoffs.

A NULL value does not necessarily indicate that the underlying quantity was zero; it indicates that the information was unavailable or not recorded.

Similarly, a 100% layoff percentage does not imply that the company was large or small. The absolute size of the workforce must be interpreted using `total_laid_off` where available.

---

## Analytical Usage

The variables are used in the project's analysis as follows:

| Analysis | Primary Variables |
|---|---|
| Overall layoffs | `total_laid_off`, `date` |
| Layoff trends | `date`, `total_laid_off` |
| Company rankings | `company`, `total_laid_off` |
| Country rankings | `country`, `total_laid_off` |
| Industry analysis | `industry`, `total_laid_off` |
| Stage analysis | `stage`, `total_laid_off` |
| Funding analysis | `company`, `funds_raised_millions` |
| Layoff severity | `percentage_laid_off` |
| Complete layoffs | `percentage_laid_off = 1` |
| Recurring layoffs | `company`, `date` |
| Yearly rankings | `year(date)`, `company`, `country`, `total_laid_off` |
| Rolling layoffs | `date`, `total_laid_off` |