-- ============================================
-- Netflix Content Library Analysis
-- Database: netflix_analysis
-- Script: 01_create_tables.sql
-- ============================================

-- 1. main Netflix content table
CREATE TABLE IF NOT EXISTS netflix_titles (
    show_id VARCHAR(10) PRIMARY KEY,
    content_type VARCHAR(10) NOT NULL CHECK (content_type IN ('Movie', 'TV Show')),
    title TEXT NOT NULL,
    director TEXT,
    cast_members TEXT,
    country TEXT,
    date_added DATE,
    release_year SMALLINT,
    rating VARCHAR(20),
    duration VARCHAR(30),
    listed_in TEXT NOT NULL,
    description TEXT NOT NULL,
    duration_minutes INTEGER,
    number_of_seasons INTEGER,
    CONSTRAINT chk_positive_durations CHECK (
        (duration_minutes IS NULL OR duration_minutes > 0)
        AND
        (number_of_seasons IS NULL OR number_of_seasons > 0)
    ),
    CONSTRAINT chk_content_duration_type CHECK (
        (content_type = 'Movie' AND number_of_seasons IS NULL)
        OR
        (content_type = 'TV Show' AND duration_minutes IS NULL)
    )
);

-- 2. country mapping table
CREATE TABLE IF NOT EXISTS title_countries (
    show_id VARCHAR(10) NOT NULL,
    country TEXT NOT NULL,
    PRIMARY KEY (show_id, country),
    FOREIGN KEY (show_id) REFERENCES netflix_titles(show_id) ON DELETE CASCADE
);

-- 3. genre mapping table
CREATE TABLE IF NOT EXISTS title_genres (
    show_id VARCHAR(10) NOT NULL,
    genre TEXT NOT NULL,
    PRIMARY KEY (show_id, genre),
    FOREIGN KEY (show_id) REFERENCES netflix_titles(show_id) ON DELETE CASCADE
);
