-- missing values validation

SELECT
    COUNT(*) FILTER (WHERE director IS NULL) AS missing_directors,
    COUNT(*) FILTER (WHERE cast_members IS NULL) AS missing_cast,
    COUNT(*) FILTER (WHERE country IS NULL) AS missing_countries,
    COUNT(*) FILTER (WHERE date_added IS NULL) AS missing_dates,
    COUNT(*) FILTER (WHERE rating IS NULL) AS missing_ratings
FROM netflix_titles;

-- validating duration consistency

SELECT
    COUNT(*) FILTER (
        WHERE content_type = 'Movie' AND duration_minutes IS NULL
    ) AS missing_movie_runtime,
    COUNT(*) FILTER(
        WHERE content_type = 'TV Show' AND number_of_seasons IS NULL
    ) AS show_missing_seasons,
    COUNT(*) FILTER (
        WHERE content_type = 'Movie'
        AND number_of_seasons IS NOT NULL
    ) AS movies_with_season_count,
    COUNT(*) FILTER (
        WHERE content_type = 'TV Show'
        AND duration_minutes IS NOT NULL
    ) AS shows_with_movie_runtime
FROM
    netflix_titles;

-- validating country and genre references

SELECT
    'title_countries' AS table_name,
    COUNT(*) AS invalid_references
FROM title_countries tc
LEFT JOIN netflix_titles nt
    ON tc.show_id = nt.show_id
WHERE nt.show_id IS NULL

UNION ALL

SELECT
    'title_genres',
    COUNT(*)
FROM title_genres tg
LEFT JOIN netflix_titles nt
    ON tg.show_id = nt.show_id
WHERE nt.show_id IS NULL;


