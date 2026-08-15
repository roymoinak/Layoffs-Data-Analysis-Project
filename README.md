# 📊 Global Layoffs Data Analysis — SQL Project

> An end-to-end SQL-driven data analysis project investigating global layoffs through *data cleaning, validation, exploratory analysis, temporal trends, company concentration, recurring layoffs, and funding relationships*.

---

## 📌 Project Overview

The global layoffs dataset contains information about workforce reductions across companies, industries, countries, funding stages, and time periods.

This project uses **MySQL** to transform the raw dataset into a clean, validated, and analytically useful dataset, followed by an  exploratory analysis to uncover meaningful patterns in global layoffs.

The project focuses not only on *how many employees were laid off*, but also on:

- Which companies, industries and countries were most affected?
- Whether layoffs were concentrated among a small number of companies?
- Which companies experienced repeated layoffs?
- How layoffs changed year-over-year?
- Whether highly funded companies accounted for a disproportionate share of layoffs?
- How funding levels relate to the scale of workforce reductions? \
etc.

The project emphasizes practical data cleaning, validation testing, analytical SQL, and data storytelling through metrics and visualizations.

---

## 🎯 Objectives

The primary objectives of this project are:

1. Clean and standardize the raw layoffs dataset.
2. Identify and remove duplicate records.
3. Handle missing, inconsistent, and incorrectly formatted values.
4. Validate numerical and logical consistency within the dataset.
5. Perform exploratory and advanced data analysis using SQL, identify patterns and investigate reccurence, relationships and concentration of events.
6. Generate meaningful insights and visualizations from the cleaned data.

---

## 🛠️ Tech Stack

- **MySQL** : Data cleaning, validation & exploratory analysis
- **Python / Jupyter Notebook** : Visualization and interpretation
- **Pandas / NumPy** : Data manipulation
- **Matplotlib / Seaborn** : Visualization
- **Git / GitHub** : Version control

---

# 🗂️ Repository Structure

```text
layoffs-data-analysis-project/
│
├── 📁 data/
│   ├── 📁 raw/
│   │   └── layoffs.csv
│   │
│   └── 📁 cleaned/
│       └── layoffs_cleaned.csv
│
├── 📁 sql/
│   ├── 01_data_cleaning.sql
│   ├── 02_data_validation.sql
│   └── 03_exploratory_analysis.sql
│
├── 📁 notebooks/
│   └── visualization.ipynb
│
├── 📁 charts/
│   ├── yearly_layoffs.png
│   ├── monthly_rolling_layoffs.png
│   ├── top_companies.png
│   ├── top_countries.png
│   ├── industry_layoffs.png
│   ├── layoff_severity.png
│   ├── layoff_concentration.png
│   ├── funding_vs_layoffs.png
│   └── recurring_layoffs.png
│
├── 📁 docs/
│   ├── methodology.md
│   ├── data_dictionary.md
│   └── insights.md
│
├── 📄 README.md
└── 📄 .gitignore
```

# 🗂️ Project Workflow

```text
      Raw Dataset
           │
           ▼
┌──────────────────────┐
│ 01. Data Cleaning    │
│                      │
│ • Duplicates         │
│ • Text standardizing │
│ • Encoding errors    │
│ • Date conversion    │
│ • NULL handling      │
│ • Imputation         │
└──────────┬───────────┘
           │
           ▼
    Cleaned Dataset
           │
           ▼
┌──────────────────────┐
│ 02. Data Validation  │
│                      │
│ • NULL checks        │
│ • Range checks       │
│ • Logical checks     │
│ • Outlier checks     │
│ • Severity checks    │
└──────────┬───────────┘
           │
           ▼
    Validated Dataset
           │
           ▼
┌──────────────────────────┐
│ 03. Exploratory Analysis │
│                          │
│ • Temporal trends        │
│ • Company analysis       │
│ • Country analysis       │
│ • Industry analysis      │
│ • Funding analysis       │
│ • Recurring layoffs      │
│ • Concentration          │
│ • Yearly rankings        │
└──────────┬───────────────┘
           │
           ▼
    Analytical Results
           │
           ▼
┌──────────────────────────┐
│ Visualization Notebook   │
│                          │
│ Pandas + Matplotlib +    │
│ Seaborn                  │
└──────────┬───────────────┘
           │
           ▼
        Charts
           │
           ▼
   Insights & Conclusions
   ```

---
## 📖 Documentation

For detailed methodology and analytical reasoning, see:

- `methodology.md` : Complete methodology and analytical framework
- `insights.md` : Detailed findings and interpretation
- `data_dictionary.md` : Dataset columns and definitions
- `visualizations.ipynb` : Visual exploration of the cleaned data

## Key Figures Derived 

- **12,000 employees** — largest single recorded layoff event.
- **116 records** — complete workforce layoffs (`percentage_laid_off = 1`).
- **January 2023** — highest monthly layoffs, approximately 84,714.
- **United States** — approximately **66.87%** of recorded layoffs.
- **Consumer** — highest absolute industry layoffs at approximately **45,182**.
- **Finance** — highest number of recorded layoff events.
- **Post-IPO** — highest stage-level recorded layoffs, approximately **204,132**.
- **Top 10 companies** — approximately **25.69%** of all recorded layoffs.
- **Loft** — highest number of separate recorded layoff events, with **6 events**.
- **Very High Funding companies** — highest average recorded layoffs, approximately **442.56 per record**.

Other important figures and insights are documented in the `insights.md`, `02_data_cleaning.sql`, `04_exploratory_analysis.sql`, and `visualization.ipynb ` files.
