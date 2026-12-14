-- ============================================
-- Netflix Content Library Analysis
-- Analysis: Genre Distribution
-- Objective: Top 10 genres by content type
-- ============================================

-- Top 10 genres by content type
WITH genre_counts AS (
    SELECT
        nt.content_type,
        tg.genre,
        COUNT(DISTINCT nt.show_id) AS title_count
    FROM netflix_titles nt
    INNER JOIN title_genres tg ON nt.show_id = tg.show_id
    GROUP BY
        nt.content_type,
        tg.genre
),
content_totals AS (
    SELECT
        content_type,
        COUNT(*) AS total_titles
    FROM netflix_titles
    GROUP BY content_type
),
ranked_genres AS (
    SELECT
        gc.content_type,
        gc.genre,
        gc.title_count,
        ROUND(gc.title_count * 100.0 / NULLIF(ct.total_titles, 0), 2) AS percentage_share,
        ROW_NUMBER() OVER (PARTITION BY gc.content_type ORDER BY gc.title_count DESC, gc.genre) AS genre_rank
    FROM
        genre_counts gc
    INNER JOIN content_totals ct ON gc.content_type = ct.content_type
)
SELECT
    content_type,
    genre,
    title_count,
    percentage_share,
    genre_rank
FROM
    ranked_genres
WHERE genre_rank <= 10
ORDER BY content_type, genre_rank;

/*
KEY FINDINGS:

MOVIES:
1. International Movies ranks first with 2,752 titles (44.89%).
2. Dramas ranks second with 2,427 titles (39.59%).
3. Comedies ranks third with 1,674 titles (27.30%).
4. Documentaries and Action & Adventure also have
   significant representation.

TV SHOWS:
1. International TV Shows ranks first with 1,351 titles (50.49%).
2. TV Dramas ranks second with 763 titles (28.51%).
3. TV Comedies ranks third with 581 titles (21.71%).
4. Crime TV Shows and Kids' TV are also prominent categories.

CONCLUSION:
International content categories have the highest
representation in both Movies and TV Shows.

Dramas and Comedies are prominent across both content
types, with different category distributions.

NOTE:
A title can belong to multiple genres. Therefore,
genre percentages are not mutually exclusive and
should not be expected to total 100%.
*/
