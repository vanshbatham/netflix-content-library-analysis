-- ============================================
-- Netflix Content Library Analysis
-- Analysis: Country Distribution
-- Objective: Top 10 countries by content type
-- ============================================

-- Top 10 countries by content distribution
WITH country_counts AS (
    SELECT
        tc.country,
        COUNT(DISTINCT nt.show_id) FILTER (WHERE nt.content_type = 'Movie') AS movie_titles,
        COUNT(DISTINCT nt.show_id) FILTER (WHERE nt.content_type = 'TV Show') AS tv_show_titles,
        COUNT(DISTINCT nt.show_id) AS total_titles
    FROM
        title_countries tc
    INNER JOIN netflix_titles nt ON tc.show_id = nt.show_id
    GROUP BY tc.country
),
ranked_countries AS (
    SELECT
        country,
        movie_titles,
        tv_show_titles,
        total_titles,
        ROW_NUMBER() OVER (ORDER BY total_titles DESC, country) AS country_rank
    FROM
        country_counts
)
SELECT
    country,
    movie_titles,
    tv_show_titles,
    total_titles,
    country_rank
FROM
    ranked_countries
WHERE country_rank <= 10
ORDER BY country_rank;
