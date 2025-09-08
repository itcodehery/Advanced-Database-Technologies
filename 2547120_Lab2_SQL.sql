-- =====================================================
-- Content Streaming and Recommendation Platform Database
-- =====================================================

-- Create Database
CREATE DATABASE IF NOT EXISTS streaming_platform;
USE streaming_platform;

-- 1. CREATE TABLES WITH CONSTRAINTS

-- USERS Table
CREATE TABLE USERS (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT chk_email_format CHECK (email REGEXP '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'),
    CONSTRAINT chk_username_length CHECK (LENGTH(username) >= 3)
);

-- GENRES Table
CREATE TABLE GENRES (
    genre_id INT AUTO_INCREMENT PRIMARY KEY,
    genre_name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT,
    CONSTRAINT chk_genre_name_not_empty CHECK (LENGTH(TRIM(genre_name)) > 0)
);

-- CONTENT Table
CREATE TABLE CONTENT (
    content_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    content_type ENUM('Movie', 'TV Show', 'Documentary', 'Animation') NOT NULL,
    description TEXT,
    poster_url VARCHAR(500),
    video_url VARCHAR(500),
    content_year YEAR,
    rating DECIMAL(3,1) DEFAULT 0.0,
    duration_minutes INT,
    director VARCHAR(100),
    cast_members TEXT,
    CONSTRAINT chk_rating_range CHECK (rating >= 0.0 AND rating <= 10.0),
    CONSTRAINT chk_duration_positive CHECK (duration_minutes > 0),
    CONSTRAINT chk_content_year CHECK (content_year >= 1900),
    CONSTRAINT chk_title_not_empty CHECK (LENGTH(TRIM(title)) > 0)
);

-- EPISODES Table (for TV Shows)
CREATE TABLE EPISODES (
    episode_id INT AUTO_INCREMENT PRIMARY KEY,
    content_id INT NOT NULL,
    season_number INT NOT NULL,
    episode_number INT NOT NULL,
    episode_title VARCHAR(200),
    episode_description TEXT,
    duration_minutes INT,
    air_date DATE,
    video_url VARCHAR(500),
    FOREIGN KEY (content_id) REFERENCES CONTENT(content_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT chk_season_positive CHECK (season_number > 0),
    CONSTRAINT chk_episode_positive CHECK (episode_number > 0),
    CONSTRAINT chk_episode_duration_positive CHECK (duration_minutes > 0),
    UNIQUE KEY unique_episode (content_id, season_number, episode_number)
);

-- CONTENT_GENRES Table (Many-to-Many relationship)
CREATE TABLE CONTENT_GENRES (
    content_id INT NOT NULL,
    genre_id INT NOT NULL,
    PRIMARY KEY (content_id, genre_id),
    FOREIGN KEY (content_id) REFERENCES CONTENT(content_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (genre_id) REFERENCES GENRES(genre_id) ON DELETE CASCADE ON UPDATE CASCADE
);

-- USER_PREFERENCES Table
CREATE TABLE USER_PREFERENCES (
    preference_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    genre_id INT NOT NULL,
    preference_score DECIMAL(3,2) DEFAULT 1.00,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES USERS(user_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (genre_id) REFERENCES GENRES(genre_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT chk_preference_score CHECK (preference_score >= 0.00 AND preference_score <= 5.00),
    UNIQUE KEY unique_user_genre (user_id, genre_id)
);

-- RATINGS Table
CREATE TABLE RATINGS (
    rating_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    content_id INT NOT NULL,
    rating DECIMAL(3,1) NOT NULL,
    review TEXT,
    rated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES USERS(user_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (content_id) REFERENCES CONTENT(content_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT chk_user_rating_range CHECK (rating >= 1.0 AND rating <= 10.0),
    UNIQUE KEY unique_user_content_rating (user_id, content_id)
);

-- WATCH_HISTORY Table
CREATE TABLE WATCH_HISTORY (
    watch_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    content_id INT NOT NULL,
    episode_id INT NULL,
    watch_start_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    watch_duration_seconds INT DEFAULT 0,
    progress_percentage DECIMAL(5,2) DEFAULT 0.00,
    completed BOOLEAN DEFAULT FALSE,
    device_type VARCHAR(50) DEFAULT 'Unknown',
    FOREIGN KEY (user_id) REFERENCES USERS(user_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (content_id) REFERENCES CONTENT(content_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (episode_id) REFERENCES EPISODES(episode_id) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT chk_watch_duration_positive CHECK (watch_duration_seconds >= 0),
    CONSTRAINT chk_progress_range CHECK (progress_percentage >= 0.00 AND progress_percentage <= 100.00)
);

-- =====================================================
-- 2. DEMONSTRATE CONSTRAINT ENFORCEMENT WITH INPUTS
-- =====================================================

-- Insert sample data to demonstrate constraints
INSERT INTO USERS (username, email, password_hash, first_name, last_name) VALUES
('john_doe', 'john@example.com', 'hashed_password_123', 'John', 'Doe'),
('jane_smith', 'jane@example.com', 'hashed_password_456', 'Jane', 'Smith'),
('mike_wilson', 'mike@example.com', 'hashed_password_789', 'Mike', 'Wilson');

INSERT INTO GENRES (genre_name, description) VALUES
('Action', 'High-energy content with thrilling sequences'),
('Drama', 'Character-driven stories with emotional depth'),
('Comedy', 'Light-hearted content designed to entertain'),
('Sci-Fi', 'Science fiction with futuristic themes'),
('Horror', 'Scary content designed to frighten');

INSERT INTO CONTENT (title, content_type, description, content_year, rating, duration_minutes, director) VALUES
('The Matrix', 'Movie', 'A computer hacker learns about the true nature of reality', 1999, 8.7, 136, 'The Wachowskis'),
('Breaking Bad', 'TV Show', 'A high school chemistry teacher turned methamphetamine manufacturer', 2008, 9.5, 47, 'Vince Gilligan'),
('Inception', 'Movie', 'A thief who steals corporate secrets through dream-sharing technology', 2010, 8.8, 148, 'Christopher Nolan');

-- Demonstrate constraint violations (these will fail)
-- Uncomment to see constraint enforcement:

-- Invalid email format
-- INSERT INTO USERS (username, email, password_hash, first_name, last_name) 
-- VALUES ('test_user', 'invalid-email', 'password', 'Test', 'User');

-- Username too short
-- INSERT INTO USERS (username, email, password_hash, first_name, last_name) 
-- VALUES ('ab', 'test@example.com', 'password', 'Test', 'User');

-- Rating out of range
-- INSERT INTO CONTENT (title, content_type, rating) 
-- VALUES ('Test Movie', 'Movie', 15.0);

-- Negative duration
-- INSERT INTO CONTENT (title, content_type, duration_minutes) 
-- VALUES ('Test Movie', 'Movie', -120);

-- =====================================================
-- 3. DEMONSTRATE ALTER TABLE CONSTRAINT ENFORCEMENT
-- =====================================================

-- Add new constraint using ALTER TABLE
ALTER TABLE CONTENT 
ADD CONSTRAINT chk_poster_url_format 
CHECK (poster_url IS NULL OR poster_url REGEXP '^https?://');

-- Add new column with constraint
ALTER TABLE USERS 
ADD COLUMN age INT,
ADD CONSTRAINT chk_user_age CHECK (age >= 13 AND age <= 120);

-- Modify existing constraint (drop and recreate)
ALTER TABLE CONTENT 
DROP CONSTRAINT chk_rating_range;

ALTER TABLE CONTENT 
ADD CONSTRAINT chk_rating_range_new 
CHECK (rating >= 0.0 AND rating <= 5.0);

-- Add foreign key constraint to existing table
ALTER TABLE CONTENT 
ADD COLUMN created_by_user_id INT,
ADD CONSTRAINT fk_content_creator 
FOREIGN KEY (created_by_user_id) REFERENCES USERS(user_id) ON DELETE SET NULL;

-- =====================================================
-- 4. LIST ALL CONSTRAINTS FOR EACH TABLE
-- =====================================================

-- Query to show all constraints
SELECT 
    tc.TABLE_NAME,
    tc.CONSTRAINT_NAME,
    tc.CONSTRAINT_TYPE,
    kcu.COLUMN_NAME,
    kcu.REFERENCED_TABLE_NAME,
    kcu.REFERENCED_COLUMN_NAME
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS tc
LEFT JOIN INFORMATION_SCHEMA.KEY_COLUMN_USAGE kcu 
    ON tc.CONSTRAINT_NAME = kcu.CONSTRAINT_NAME 
    AND tc.TABLE_SCHEMA = kcu.TABLE_SCHEMA
WHERE tc.TABLE_SCHEMA = 'streaming_platform'
ORDER BY tc.TABLE_NAME, tc.CONSTRAINT_TYPE, tc.CONSTRAINT_NAME;

-- =====================================================
-- 5. DEMONSTRATE DROPPING A CONSTRAINT
-- =====================================================

-- Drop a check constraint
ALTER TABLE CONTENT DROP CONSTRAINT chk_poster_url_format;

-- Drop a foreign key constraint
ALTER TABLE CONTENT DROP CONSTRAINT fk_content_creator;

-- Drop the added column
ALTER TABLE CONTENT DROP COLUMN created_by_user_id;

-- Verify constraint is dropped
SELECT CONSTRAINT_NAME, TABLE_NAME 
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS 
WHERE TABLE_SCHEMA = 'streaming_platform' 
AND CONSTRAINT_NAME = 'chk_poster_url_format';

-- =====================================================
-- 6. DEMONSTRATE DATA INTEGRITY WITH CASCADING
-- =====================================================

-- Insert related data to demonstrate cascading
INSERT INTO CONTENT_GENRES (content_id, genre_id) VALUES
(1, 1), (1, 4), -- The Matrix: Action, Sci-Fi
(2, 2), (2, 3), -- Breaking Bad: Drama, Comedy
(3, 1), (3, 4); -- Inception: Action, Sci-Fi

INSERT INTO EPISODES (content_id, season_number, episode_number, episode_title, duration_minutes) VALUES
(2, 1, 1, 'Pilot', 58),
(2, 1, 2, 'Cat\'s in the Bag...', 48),
(2, 1, 3, '...And the Bag\'s in the River', 48);

INSERT INTO RATINGS (user_id, content_id, rating, review) VALUES
(1, 1, 9.0, 'Amazing movie with groundbreaking effects'),
(2, 1, 8.5, 'Great storyline and action sequences'),
(1, 2, 9.8, 'Best TV series ever made');

INSERT INTO WATCH_HISTORY (user_id, content_id, episode_id, watch_duration_seconds, progress_percentage, completed) VALUES
(1, 2, 1, 3480, 100.0, TRUE),
(1, 2, 2, 1800, 62.5, FALSE),
(2, 1, NULL, 8160, 100.0, TRUE);

-- Demonstrate CASCADE DELETE
-- When we delete a content, all related records should be deleted
SELECT 'Before deletion:' as Status;
SELECT COUNT(*) as content_genres_count FROM CONTENT_GENRES WHERE content_id = 1;
SELECT COUNT(*) as ratings_count FROM RATINGS WHERE content_id = 1;
SELECT COUNT(*) as watch_history_count FROM WATCH_HISTORY WHERE content_id = 1;

-- Delete content (this will cascade to related tables)
DELETE FROM CONTENT WHERE content_id = 1;

SELECT 'After deletion:' as Status;
SELECT COUNT(*) as content_genres_count FROM CONTENT_GENRES WHERE content_id = 1;
SELECT COUNT(*) as ratings_count FROM RATINGS WHERE content_id = 1;
SELECT COUNT(*) as watch_history_count FROM WATCH_HISTORY WHERE content_id = 1;

-- Demonstrate CASCADE UPDATE
-- Update a user_id and see the cascade effect
UPDATE USERS SET user_id = 100 WHERE user_id = 1;

-- Check if related records were updated
SELECT user_id FROM RATINGS WHERE user_id = 100;
SELECT user_id FROM WATCH_HISTORY WHERE user_id = 100;

-- =====================================================
-- 7. DEMONSTRATE DROP AND TRUNCATE COMMANDS
-- =====================================================

-- Create a temporary table for demonstration
CREATE TABLE TEMP_LOGS (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    action VARCHAR(100),
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES USERS(user_id)
);

-- Insert some data
INSERT INTO TEMP_LOGS (user_id, action) VALUES
(2, 'Login'),
(3, 'View Content'),
(2, 'Rate Content');

-- Show records before operations
SELECT 'TEMP_LOGS before TRUNCATE:' as Status;
SELECT * FROM TEMP_LOGS;

-- TRUNCATE - removes all data but keeps structure
TRUNCATE TABLE TEMP_LOGS;

-- Show records after TRUNCATE
SELECT 'TEMP_LOGS after TRUNCATE:' as Status;
SELECT * FROM TEMP_LOGS;

-- Show table still exists
SHOW TABLES LIKE 'TEMP_LOGS';

-- DROP - removes entire table structure
DROP TABLE TEMP_LOGS;

-- Try to show table after DROP (will return empty)
SELECT 'Tables after DROP:' as Status;
SHOW TABLES LIKE 'TEMP_LOGS';

-- Demonstrate DROP vs TRUNCATE difference
CREATE TABLE TEST_TABLE (
    id INT PRIMARY KEY,
    name VARCHAR(50)
);

INSERT INTO TEST_TABLE VALUES (1, 'Test1'), (2, 'Test2');

-- TRUNCATE preserves auto_increment reset
CREATE TABLE AUTO_TEST (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50)
);

INSERT INTO AUTO_TEST (name) VALUES ('First'), ('Second'), ('Third');
SELECT 'Before TRUNCATE:' as Status;
SELECT * FROM AUTO_TEST;

TRUNCATE TABLE AUTO_TEST;
INSERT INTO AUTO_TEST (name) VALUES ('After Truncate');
SELECT 'After TRUNCATE (Auto-increment reset):' as Status;
SELECT * FROM AUTO_TEST;

-- DELETE preserves auto_increment sequence
DELETE FROM AUTO_TEST;
INSERT INTO AUTO_TEST (name) VALUES ('After DELETE');
SELECT 'After DELETE (Auto-increment continues):' as Status;
SELECT * FROM AUTO_TEST;

-- Final cleanup
DROP TABLE AUTO_TEST;
DROP TABLE TEST_TABLE;

-- =====================================================
-- FINAL DATA VERIFICATION
-- =====================================================

-- Show final state of all tables
SELECT 'FINAL DATABASE STATE:' as Status;

SELECT 'USERS table:' as Table_Name;
SELECT * FROM USERS;

SELECT 'GENRES table:' as Table_Name;
SELECT * FROM GENRES;

SELECT 'CONTENT table:' as Table_Name;
SELECT * FROM CONTENT;

SELECT 'EPISODES table:' as Table_Name;
SELECT * FROM EPISODES;

SELECT 'CONTENT_GENRES table:' as Table_Name;
SELECT * FROM CONTENT_GENRES;

SELECT 'RATINGS table:' as Table_Name;
SELECT * FROM RATINGS;

SELECT 'WATCH_HISTORY table:' as Table_Name;
SELECT * FROM WATCH_HISTORY;

-- Show all tables in database
SHOW TABLES;