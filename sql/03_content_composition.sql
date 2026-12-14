-- ============================================
-- Netflix Content Library Analysis
-- Analysis: Content Composition
-- Objective: Analyze Movies vs TV Shows
-- ============================================

    -- content distribution by type
SELECT
    content_type,
    COUNT(*) AS total_titles,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM netflix_titles), 2) AS percentage_share
FROM
    netflix_titles
GROUP BY
    content_type
ORDER BY total_titles DESC

