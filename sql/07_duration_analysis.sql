-- ============================================
-- Netflix Content Library Analysis
-- Analysis: Content Duration
-- Objective: Movie runtime and TV Show seasons
-- ============================================


-- ============================================
-- 1. Movie Runtime Summary
-- ============================================
SELECT
    COUNT(duration_minutes) AS total_movies,
    ROUND(AVG(duration_minutes)::NUMERIC, 2) AS average_runtime,
    ROUND((PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY duration_minutes))::NUMERIC, 2) AS median_runtime,
    MIN(duration_minutes) AS minimum_runtime,
    MAX(duration_minutes) AS maximum_runtime,
    PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY duration_minutes) AS percentile_25,
    PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY duration_minutes) AS percentile_75
FROM
    netflix_titles
WHERE content_type = 'Movie'
  AND duration_minutes IS NOT NULL;

-- ============================================
-- 2. TV Show Season Summary
-- ============================================
SELECT
    COUNT(number_of_seasons) AS total_tv_shows,
    ROUND(AVG(number_of_seasons)::NUMERIC, 2) AS average_seasons,
    PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY number_of_seasons) AS median_seasons,
    MIN(number_of_seasons) AS minimum_seasons,
    MAX(number_of_seasons) AS maximum_seasons
FROM
    netflix_titles
WHERE content_type = 'TV Show'
  AND number_of_seasons IS NOT NULL;

-- ============================================
-- 3. TV Show Distribution by Season Count
-- ============================================
WITH season_counts AS (
    SELECT
        number_of_seasons,
        COUNT(*) AS tv_show_count
    FROM
        netflix_titles
    WHERE content_type = 'TV Show'
      AND number_of_seasons IS NOT NULL
    GROUP BY number_of_seasons
)

SELECT
    number_of_seasons,
    tv_show_count,
    ROUND(tv_show_count * 100.0 / SUM(tv_show_count) OVER (), 2) AS percentage_share
FROM
    season_counts
ORDER BY number_of_seasons;

/*
KEY FINDINGS:

MOVIE RUNTIME:
1. The dataset contains 6,131 Movies.
2. Average runtime is 99.56 minutes.
3. Median runtime is 98 minutes.
4. The shortest Movie is 3 minutes, while the longest
   is 312 minutes.
5. The middle 50% of Movies have runtimes between
   87 and 114 minutes.
6. The runtime distribution is right-skewed due to
   some longer Movies.

TV SHOW SEASONS:
1. The dataset contains 2,676 TV Shows.
2. Average season count is 1.76.
3. Median season count is 1.
4. Approximately 67% of TV Shows have only one season.
5. Approximately 90.32% have three seasons or fewer.
6. The maximum recorded season count is 17.

CONCLUSION:

Netflix Movies in this dataset generally have runtimes
around 90-110 minutes.

The TV Show catalog is heavily dominated by single-season
titles, with relatively few shows extending beyond
three seasons.
*/
