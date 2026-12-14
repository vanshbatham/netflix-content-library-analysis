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

/*
KEY FINDINGS:

1. The United States ranks first with 3,690 title-country
   associations, including 2,752 Movies and 938 TV Shows.

2. India ranks second with 1,046 associations, predominantly
   Movies (962).

3. The United Kingdom ranks third with 806 associations.

4. Japan has a higher TV Show representation (199) than
   Movie representation (119).

5. South Korea also has a higher TV Show representation (170)
   than Movie representation (61).

6. The United States has the highest representation in both
   Movies and TV Shows.

CONCLUSION:

The Netflix catalog is heavily represented by content
associated with the United States, followed by India
and the United Kingdom.

Most countries in the top 10 have more Movie associations
than TV Show associations, while Japan and South Korea
show stronger TV Show representation.

NOTE:
A title can be associated with multiple countries.
Therefore, country-wise counts are not mutually exclusive.
*/
