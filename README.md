<div align="center">

# Netflix Movies & TV Shows — Content Library Analysis

**An end-to-end data analytics project using Python, Pandas, PostgreSQL and SQL**

[![Python](https://img.shields.io/badge/Python-Data%20Analysis-3776AB?logo=python&logoColor=white)](https://www.python.org/)
[![Pandas](https://img.shields.io/badge/Pandas-Data%20Preparation-150458?logo=pandas&logoColor=white)](https://pandas.pydata.org/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-Database-4169E1?logo=postgresql&logoColor=white)](https://www.postgresql.org/)
[![Jupyter](https://img.shields.io/badge/Jupyter-Notebooks-F37626?logo=jupyter&logoColor=white)](https://jupyter.org/)
[![Seaborn](https://img.shields.io/badge/Seaborn-Visualization-4C72B0)](https://seaborn.pydata.org/)

</div>

---

## Table of Contents

- [Project Overview](#project-overview)
- [Business Problem and Objectives](#business-problem-and-objectives)
- [Dataset](#dataset)
- [Project Workflow](#project-workflow)
- [Repository Structure](#repository-structure)
- [Data Cleaning and Preparation](#data-cleaning-and-preparation)
- [Exploratory Data Analysis and Results](#exploratory-data-analysis-and-results)
- [SQL Analysis](#sql-analysis)
- [Database Design](#database-design)
- [Key Findings](#key-findings)
- [Limitations and Considerations](#limitations-and-considerations)
- [How to Run the Project](#how-to-run-the-project)
- [Technical Details](#technical-details)

---

## Project Overview

This project explores Netflix's historical Movies and TV Shows catalog to understand its composition and metadata patterns. It follows a practical data analytics workflow, from initial dataset inspection and preprocessing to exploratory analysis, PostgreSQL database design, and SQL-based analysis.

The analysis focuses on the distribution of Movies and TV Shows, original release years, recorded Netflix addition dates, genres, countries, maturity ratings, movie runtimes, and TV Show season counts.

> **Project scope:** This project analyzes the composition and metadata of the catalog snapshot. It does not attempt to measure Netflix Originals versus licensed content because the selected dataset does not contain a reliable title-level field for that classification.

## Business Problem and Objectives

The objective is to understand the historical composition of Netflix's content catalog and identify patterns across different content attributes.

The project addresses the following analytical questions:

1. **Content composition:** What is the distribution of Movies and TV Shows in the catalog?
2. **Release-year distribution:** How are titles distributed across their original release years, and how does this differ by content type?
3. **Content addition trends:** How have titles in the dataset been distributed across their recorded Netflix addition years?
4. **Genre distribution:** Which Netflix categories are most represented, and how do they differ between Movies and TV Shows?
5. **Country distribution:** Which countries have the highest title representation, and how does the distribution differ by content type?
6. **Content duration:** What are the runtime characteristics of Movies and the season-count distribution of TV Shows?

The questions are answered using Python for data preparation and exploratory analysis, and PostgreSQL for relational querying and analytical SQL.

## Dataset

**Source:** [Netflix Movies and TV Shows — Kaggle](https://www.kaggle.com/datasets/shivamb/netflix-shows)
**Dataset creator:** Shivam Bansal
**File:** `netflix_titles.csv`

### Dataset snapshot

| Attribute | Value |
|---|---:|
| Total titles | 8,807 |
| Original columns | 12 |
| Movies | 6,131 |
| TV Shows | 2,676 |
| Movie share | 69.62% |
| TV Show share | 30.38% |
| Original release-year range | 1925–2021 |
| Recorded `date_added` range | January 1, 2008 – September 25, 2021 |

The dataset is a historical catalog snapshot. It should not be treated as a live or complete record of Netflix's current catalog.

### Main dataset fields

| Column | Description |
|---|---|
| `show_id` | Identifier for a title |
| `type` | Movie or TV Show |
| `title` | Title name |
| `director` | Director information |
| `cast` | Cast information |
| `country` | Country or countries associated with the title |
| `date_added` | Recorded date the title was added to Netflix |
| `release_year` | Original release year |
| `rating` | Maturity classification |
| `duration` | Movie runtime or TV Show season count, stored as text |
| `listed_in` | Netflix catalog categories / genres |
| `description` | Title description |

Two numeric fields are derived during preprocessing: `duration_minutes` for Movies and `number_of_seasons` for TV Shows.

## Project Workflow

```text
Raw Netflix CSV
      |
      v
Dataset Exploration
      |
      v
Data Cleaning and Preprocessing
      |
      +------------------------------+
      |                              |
      v                              v
Cleaned Titles Dataset        Country/Genre Mapping
      |                              |
      +---------------+--------------+
                      |
                      v
             Exploratory Data Analysis
                      |
                      v
              PostgreSQL Database
                      |
                      v
                SQL Analysis
                      |
                      v
             Findings and README
```

## Repository Structure

```text
netflix-content-library-analysis/
|
+-- data/
|   +-- raw/
|   |   +-- netflix_titles.csv
|   |
|   +-- processed/
|       +-- netflix_titles_cleaned.csv
|       +-- title_countries.csv
|       +-- title_genres.csv
|
+-- notebooks/
|   +-- 01_dataset_exploration.ipynb
|   +-- 02_data_cleaning.ipynb
|   +-- 03_exploratory_data_analysis.ipynb
|
+-- sql/
|   +-- 01_create_tables.sql
|   +-- 02_data_validation.sql
|   +-- 03_content_composition.sql
|   +-- 04_addition_trends.sql
|   +-- 05_genre_analysis.sql
|   +-- 06_country_analysis.sql
|   +-- 07_duration_analysis.sql
|
+-- docs/
|   +-- images/
|       +-- EDA chart images
|
+-- README.md
+-- requirements.txt
```

## Data Cleaning and Preparation

The original CSV was preserved, and cleaning operations were applied to a separate working DataFrame.

### Cleaning steps

- Inspected dataset dimensions, column types, non-null counts, and initial data quality.
- Checked for exact duplicate rows and duplicate `show_id` values. No duplicates were found.
- Recovered three movie runtime values (`66 min`, `74 min`, and `84 min`) that were incorrectly stored in the `rating` column. The incorrect rating entries were set to missing rather than guessed.
- Removed leading and trailing whitespace from text columns. The inspection identified 88 affected `date_added` values and one affected title.
- Converted `date_added` from text to a datetime value.
- Preserved genuinely unavailable director, cast, country, date, and rating information rather than inventing replacement values or dropping those titles.
- Split the multi-value `country` and `listed_in` fields into separate title-to-country and title-to-genre mapping datasets. The original fields remain available in the cleaned title table.
- Extracted numeric movie runtimes and TV Show season counts into separate fields. The original `duration` field was retained.

### Missing values after cleaning

| Column | Missing values | Treatment |
|---|---:|---|
| `director` | 2,634 | Preserved as missing |
| `cast` | 825 | Preserved as missing |
| `country` | 831 | Preserved as missing; excluded from country mapping |
| `date_added` | 10 | Preserved as missing; excluded from date-based calculations |
| `rating` | 7 | Preserved as missing |
| `duration_minutes` | 2,676 | Not applicable to TV Shows |
| `number_of_seasons` | 6,131 | Not applicable to Movies |

The missing values in `duration_minutes` and `number_of_seasons` are intentional: each metric applies only to its corresponding content type.

### Processed datasets

| File | Description |
|---|---|
| `netflix_titles_cleaned.csv` | Cleaned title-level records, including derived duration fields |
| `title_countries.csv` | One row per title-country association |
| `title_genres.csv` | One row per title-category association |

### Validation results

The cleaned datasets passed the implemented validation checks:

| Validation check | Result |
|---|---:|
| Records retained | 8,807 of 8,807 |
| Unique `show_id` values | 8,807 |
| Exact duplicate rows | 0 |
| Date conversion failures | 0 |
| Movies missing runtime | 0 |
| TV Shows missing season count | 0 |
| Invalid country mapping references | 0 |
| Invalid genre mapping references | 0 |
| Duplicate title-country associations | 0 |
| Duplicate title-genre associations | 0 |

## Exploratory Data Analysis and Results

The following charts are generated from the project's EDA workflow. They summarize the observed catalog rather than viewer behavior.

### 1. Content composition

![Netflix Movie and TV Show composition](docs/images/01_content_composition.png)

| Content type | Titles | Share |
|---|---:|---:|
| Movie | 6,131 | 69.62% |
| TV Show | 2,676 | 30.38% |

Movies make up approximately 69.62% of the titles in this dataset, while TV Shows account for 30.38%.

### 2. Original release-year distribution

![Netflix titles by original release year](docs/images/02_release_year_distribution.png)

| Release year | Titles |
|---:|---:|
| 2018 | 1,147 |
| 2017 | 1,032 |
| 2019 | 1,030 |
| 2020 | 953 |
| 2016 | 902 |

2018 is the most represented original release year. These values describe when titles were originally released, not when Netflix added them.

### 3. Recorded content addition trends

![Netflix recorded content addition trends](docs/images/03_content_addition_trends.png)

| Content type | Peak recorded addition year | Titles in that year |
|---|---:|---:|
| Movie | 2019 | 1,424 |
| TV Show | 2020 | 595 |

Recorded Movie additions peak in 2019. Recorded TV Show additions peak in 2020. The 2021 data is incomplete and ends on September 25, 2021.

### 4. Genre / category distribution

![Top Netflix categories by content type](docs/images/04_genre_distribution.png)

**Top Movie categories**

| Category | Titles | Share of Movies |
|---|---:|---:|
| International Movies | 2,752 | 44.89% |
| Dramas | 2,427 | 39.59% |
| Comedies | 1,674 | 27.30% |
| Documentaries | 869 | 14.17% |
| Action & Adventure | 859 | 14.01% |

**Top TV Show categories**

| Category | Titles | Share of TV Shows |
|---|---:|---:|
| International TV Shows | 1,351 | 50.49% |
| TV Dramas | 763 | 28.51% |
| TV Comedies | 581 | 21.71% |
| Crime TV Shows | 470 | 17.56% |
| Kids' TV | 451 | 16.85% |

Netflix's `listed_in` labels are used as supplied. A title can appear in multiple categories, so category percentages are not mutually exclusive and do not add up to 100%.

### 5. Country distribution

![Top countries by Netflix content type](docs/images/05_country_distribution.png)

| Country | Movies | TV Shows | Total title-country associations |
|---|---:|---:|---:|
| United States | 2,752 | 938 | 3,690 |
| India | 962 | 84 | 1,046 |
| United Kingdom | 534 | 272 | 806 |
| Canada | 319 | 126 | 445 |
| France | 303 | 90 | 393 |
| Japan | 119 | 199 | 318 |
| Spain | 171 | 61 | 232 |
| South Korea | 61 | 170 | 231 |
| Germany | 182 | 44 | 226 |
| Mexico | 111 | 58 | 169 |

The United States has the highest representation in both Movies and TV Shows. Japan and South Korea have more TV Show than Movie associations among the top 10 countries.

A title associated with multiple countries is counted for each associated country. Therefore, country totals are title-country associations, not mutually exclusive title counts.

### 6. Maturity-rating distribution

![Netflix maturity rating distribution](docs/images/06_maturity_rating_distribution.png)

The most frequently occurring ratings in the catalog include:

| Rating | Titles |
|---|---:|
| TV-MA | 3,207 |
| TV-14 | 2,160 |
| TV-PG | 863 |
| R | 799 |
| PG-13 | 490 |

TV-MA is the most represented maturity rating overall, followed by TV-14. Rating labels are retained in their original form rather than combined into broader groups.

### 7. Movie runtime distribution

![Netflix Movie runtime distribution](docs/images/07_movie_runtime_distribution.png)

| Metric | Runtime |
|---|---:|
| Movies with runtime | 6,131 |
| Average | 99.56 minutes |
| Median | 98 minutes |
| Minimum | 3 minutes |
| Maximum | 312 minutes |
| 25th percentile | 87 minutes |
| 75th percentile | 114 minutes |

The middle 50% of Movie runtimes fall between 87 and 114 minutes. The distribution is right-skewed, with a smaller number of longer titles extending the upper tail.

### 8. TV Show season distribution

![Netflix TV Show season distribution](docs/images/08_tv_show_season_distribution.png)

| Metric | Value |
|---|---:|
| TV Shows with season counts | 2,676 |
| Average seasons | 1.76 |
| Median seasons | 1 |
| Minimum seasons | 1 |
| Maximum seasons | 17 |
| TV Shows with one season | 1,793 (67.00%) |
| TV Shows with three seasons or fewer | 2,417 (90.32%) |

The catalog is strongly concentrated around single-season TV Shows. The mean is higher than the median because a smaller number of shows have many seasons.

## SQL Analysis

PostgreSQL was used to create a relational schema, import the processed datasets, validate data integrity, and answer analytical questions with SQL.

### SQL scripts

| File | Purpose / SQL techniques |
|---|---|
| `01_create_tables.sql` | Creates the title, country mapping, and genre mapping tables; primary keys, foreign keys, and checks |
| `02_data_validation.sql` | Validates missing values, duration consistency, and mapping references |
| `03_content_composition.sql` | `COUNT()`, `GROUP BY`, percentage calculations, scalar subquery |
| `04_addition_trends.sql` | CTEs, `generate_series()`, `CROSS JOIN`, `LEFT JOIN`, `COALESCE()`, `LAG()` and year-over-year calculations |
| `05_genre_analysis.sql` | `INNER JOIN`, `COUNT(DISTINCT)`, CTEs, `ROW_NUMBER()` and percentage share |
| `06_country_analysis.sql` | `INNER JOIN`, conditional aggregation with `FILTER`, `COUNT(DISTINCT)`, ranking |
| `07_duration_analysis.sql` | `AVG()`, `MIN()`, `MAX()`, `PERCENTILE_CONT()`, `GROUP BY` and window aggregation |

### SQL output highlights

**Content composition**

| Content type | Total titles | Percentage share |
|---|---:|---:|
| Movie | 6,131 | 69.62% |
| TV Show | 2,676 | 30.38% |

**Top recorded addition years**

| Content type | Year | Titles |
|---|---:|---:|
| Movie | 2019 | 1,424 |
| Movie | 2020 | 1,284 |
| Movie | 2018 | 1,237 |
| TV Show | 2020 | 595 |
| TV Show | 2019 | 592 |
| TV Show | 2021 | 505 |

**Duration summary**

| Metric | Movies | TV Shows |
|---|---:|---:|
| Count | 6,131 | 2,676 |
| Average | 99.56 minutes | 1.76 seasons |
| Median | 98 minutes | 1 season |
| Minimum | 3 minutes | 1 season |
| Maximum | 312 minutes | 17 seasons |

The SQL outputs were checked against the corresponding Python results where the same metrics were analyzed.

<details>
<summary><strong>View PostgreSQL result screenshots</strong></summary>

**Data validation — missing-value checks**

![PostgreSQL missing-value validation output](docs/images/sql-results/sql_validation_missing_values.webp)

**Data validation — duration consistency**

![PostgreSQL duration validation output](docs/images/sql-results/sql_validation_duration.webp)

**Data validation — mapping references**

![PostgreSQL relationship validation output](docs/images/sql-results/sql_validation_relationships.webp)

**Content composition**

![PostgreSQL content composition output](docs/images/sql-results/sql_content_composition_output.png)

**Genre analysis**

![PostgreSQL genre analysis output](docs/images/sql-results/sql_genre_analysis_output.png)

**Country analysis**

![PostgreSQL country analysis output](docs/images/sql-results/sql_country_analysis_output.png)

**Movie runtime summary**

![PostgreSQL Movie runtime output](docs/images/sql-results/sql_movie_runtime_output.png)

**TV Show season summary**

![PostgreSQL TV Show season summary output](docs/images/sql-results/sql_tv_season_summary_output.png)

</details>

## Database Design

The PostgreSQL database is named `netflix_analysis` and contains three related tables.

```mermaid
erDiagram
    netflix_titles ||--o{ title_countries : has
    netflix_titles ||--o{ title_genres : has

    netflix_titles {
        varchar show_id PK
        varchar content_type
        text title
        text director
        text cast_members
        text country
        date date_added
        smallint release_year
        varchar rating
        varchar duration
        text listed_in
        text description
        integer duration_minutes
        integer number_of_seasons
    }

    title_countries {
        varchar show_id PK, FK
        text country PK
    }

    title_genres {
        varchar show_id PK, FK
        text genre PK
    }
```

- `netflix_titles` stores one record per title, with `show_id` as its primary key.
- `title_countries` stores title-country associations. Its composite primary key is (`show_id`, `country`).
- `title_genres` stores title-category associations. Its composite primary key is (`show_id`, `genre`).
- Both mapping tables reference `netflix_titles.show_id` through foreign keys.

The main table uses `content_type` and `cast_members` as SQL column names for the source fields `type` and `cast`.

## Key Findings

1. Movies account for 69.62% of the 8,807 titles in the dataset; TV Shows account for 30.38%.
2. 2018 is the most represented original release year, with 1,147 titles.
3. The highest recorded Movie addition count is 1,424 in 2019; the highest recorded TV Show addition count is 595 in 2020.
4. International Movies and International TV Shows are the most represented categories within their respective content types.
5. The United States has the highest country representation, with 3,690 title-country associations.
6. TV-MA is the most frequently occurring maturity rating, with 3,207 titles.
7. Movie runtimes average 99.56 minutes, while the median TV Show has one season.
8. Approximately 67% of TV Shows have one season, and 90.32% have three seasons or fewer.

## Limitations and Considerations

- **Historical snapshot:** The dataset's recorded `date_added` values range from January 1, 2008 to September 25, 2021. It does not represent Netflix's current catalog.
- **No Originals/Licensed indicator:** The dataset does not provide a reliable title-level classification for Netflix Originals versus licensed content. The project therefore does not make claims about a shift between those acquisition or distribution categories.
- **No viewing behaviour:** The dataset does not include subscriber views, watch time, completion rates, or audience engagement. Catalog counts cannot be interpreted as viewer demand or popularity.
- **Addition-date interpretation:** Yearly `date_added` counts describe records in this snapshot. They are not a complete history of all titles added and removed by Netflix, and should not be interpreted as net library growth.
- **Incomplete final year:** 2021 ends on September 25, so it is not a full calendar year in the dataset.
- **Missing metadata:** Director, cast, country, date, and rating information is incomplete for some titles. Missing values were retained where the dataset did not support a reliable replacement.
- **Multi-value fields:** A title may have multiple countries or categories. Country and category counts are association counts and are not mutually exclusive.
- **Country attribution:** The `country` field is treated as the country metadata supplied by the dataset, not as proof of exclusive production origin.

## How to Run the Project

### Prerequisites

- Python 3
- Jupyter Notebook or JupyterLab
- PostgreSQL
- pgAdmin or DBeaver
- Git

### 1. Clone the repository

```bash
git clone https://github.com/vanshbatham/netflix-content-library-analysis.git
cd netflix-content-library-analysis
```
### 2. Create and activate a virtual environment (recommended)

```bash
python -m venv .venv
```

Windows PowerShell:

```powershell
.venv\Scripts\Activate.ps1
```

macOS / Linux:

```bash
source .venv/bin/activate
```

### 3. Install Python dependencies

```bash
python -m pip install -r requirements.txt
```

### 4. Place the dataset

Download `netflix_titles.csv` from the [Kaggle dataset page](https://www.kaggle.com/datasets/shivamb/netflix-shows) and place it here:

```text
data/raw/netflix_titles.csv
```

### 5. Run the notebooks in order

Open Jupyter from the project root and execute:

1. `01_dataset_exploration.ipynb`
2. `02_data_cleaning.ipynb`
3. `03_exploratory_data_analysis.ipynb`

The data-cleaning notebook exports the three processed CSV files into `data/processed/`.

### 6. Set up PostgreSQL

Create a PostgreSQL database named `netflix_analysis`.

Execute the SQL scripts in this order:

1. `01_create_tables.sql`
2. Import `netflix_titles_cleaned.csv` into `netflix_titles`.
3. Import `title_countries.csv` into `title_countries`.
4. Import `title_genres.csv` into `title_genres`.
5. Execute `02_data_validation.sql`.
6. Execute `03_content_composition.sql` through `07_duration_analysis.sql`.

Import the main table before the mapping tables because the mapping tables reference `netflix_titles` through foreign keys. When importing the cleaned title CSV, map source columns `type` and `cast` by position to SQL columns `content_type` and `cast_members`, respectively.

## Technical Details

| Area | Tools / Technologies |
|---|---|
| Programming language | Python |
| Data analysis and preprocessing | Pandas, NumPy |
| Database | PostgreSQL |
| SQL analysis tools | PostgreSQL, DBeaver, pgAdmin |
| Data visualization | Matplotlib, Seaborn |
| AI-assisted visualization support | ChatGPT — used for visualization planning, interpretation, and documentation support |
| Notebook environment | Jupyter Notebook |
| Version control | Git, GitHub |

**Visualization note:** The analytical charts included in this repository are produced with Matplotlib and Seaborn. ChatGPT provided assistance during the project; it is not the plotting library used to render the notebook charts.

---

<div align="center">

**Netflix Movies & TV Shows — Content Library Analysis**
*An end-to-end portfolio project demonstrating practical data analytics with Python and SQL.*

</div>
