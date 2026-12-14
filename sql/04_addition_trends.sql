-- ============================================
-- Netflix Content Library Analysis
-- Analysis: Yearly Content Addition Trends
-- ============================================

WITH yearly_additions AS (
    -- yearly additions by content type
    SELECT
        EXTRACT(YEAR FROM date_added)::INT AS added_year,
        content_type,
        COUNT(*) AS title_count
    FROM netflix_titles
    WHERE date_added IS NOT NULL
    GROUP BY
        EXTRACT(YEAR FROM date_added),
        content_type
),
year_bounds AS (
    -- first and last recorded addition years
    SELECT
        MIN(added_year) AS first_year,
        MAX(added_year) AS last_year
    FROM yearly_additions
),
years AS (
    -- generate every year in the recorded date range
    SELECT generate_series(first_year, last_year) AS added_year
    FROM year_bounds
),
content_types AS (
    -- retrieve available content types
    SELECT DISTINCT content_type
    FROM netflix_titles
),
complete_additions AS (
    -- include every year and content type combination
    SELECT
        y.added_year,
        ct.content_type,
        COALESCE(ya.title_count, 0) AS title_count
    FROM years y
    CROSS JOIN content_types ct
    LEFT JOIN yearly_additions ya
        ON y.added_year = ya.added_year
        AND ct.content_type = ya.content_type
),
addition_comparison AS (
    -- previous year's addition count
    SELECT
        added_year,
        content_type,
        title_count,
        LAG(title_count) OVER (PARTITION BY content_type ORDER BY added_year) AS previous_year_count
    FROM complete_additions
)
-- calculate year-over-year changes
SELECT
    added_year,
    content_type,
    title_count,
    previous_year_count,
    title_count - previous_year_count AS yoy_change,
    ROUND((title_count - previous_year_count) * 100.0 / NULLIF(previous_year_count, 0), 2) AS yoy_change_percentage
FROM addition_comparison
ORDER BY added_year, content_type;


/*
KEY FINDINGS:

1. Movie additions peaked in 2019 with 1,424 titles.
2. TV Show additions peaked in 2020 with 595 titles.
3. Both content types experienced substantial growth
   in recorded additions from 2016 onwards.
4. Movie additions declined in both 2020 and 2021.
5. TV Show additions remained relatively stable in 2020
   before declining in 2021.
6. Year-over-year percentage changes are NULL when
   the previous year's count is zero.

note: 2021 is an incomplete year, with the dataset ending
on September 25, 2021.

These results represent recorded content additions
in the historical dataset, not complete Netflix
library growth.
*/
