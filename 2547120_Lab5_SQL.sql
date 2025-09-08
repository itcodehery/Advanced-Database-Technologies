-- Exercise: Demonstrate the four ACID properties—Atomicity, Consistency, Isolation, and
-- Durability—by implementing a multi-user transaction scenario (respective business
-- domain) using SQL
-- 1. Create the Required Tables: Design at least three relevant tables.
-- 2. Implement Transaction Logic
-- • START TRANSACTION – to begin the transaction
-- • SQL operations (like UPDATE, INSERT, etc.)
-- • COMMIT – to make all changes permanent
-- • ROLLBACK – to undo all changes if any part fails
-- 3. Simulate Multi-User Concurrency
-- 4. A brief explanation of how each ACID property is demonstrated.

-- DROP TABLE data_items; 

CREATE DATABASE SampleContentSystem;
USE SampleContentSystem;

-- The tables created
CREATE TABLE users (
    user_id INT PRIMARY KEY,
    username VARCHAR(50),
    total_interactions INT DEFAULT 0
);

CREATE TABLE content (
    content_id INT PRIMARY KEY,
    title VARCHAR(100),
    view_count INT DEFAULT 0,
    rating_sum INT DEFAULT 0,
    rating_count INT DEFAULT 0
);

CREATE TABLE user_interactions (
    interaction_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    content_id INT,
    interaction_type VARCHAR(20),
    rating INT,
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (content_id) REFERENCES content(content_id)
);

-- Sample data
INSERT INTO users VALUES (1, 'Arden', 5), (2, 'Kartik', 3);
INSERT INTO content VALUES (101, 'Tech Tutorial', 150, 40, 10), (102, 'Movie Review', 75, 35, 8);

-- View data
SELECT * FROM users;

-- atomicity: User rates content - all operations succeed or all fail
START TRANSACTION;
INSERT INTO user_interactions (user_id, content_id, interaction_type, rating) VALUES (1, 101, 'rating', 5);
UPDATE users SET total_interactions = total_interactions + 1 WHERE user_id = 1;
UPDATE content SET rating_sum = rating_sum + 5, rating_count = rating_count + 1 WHERE content_id = 101;
COMMIT;

SELECT * FROM user_interactions;

-- consistency: Enforcing rating constraints (1-5 scale)
START TRANSACTION;
INSERT INTO user_interactions (user_id, content_id, interaction_type, rating) VALUES (2, 101, 'rating', 8);
-- This is bad business logic, so we rollback
ROLLBACK;

-- isolation: multiple users viewing same content
-- session 1: User views content and updates view count
START TRANSACTION;
SELECT view_count FROM content WHERE content_id = 102;
UPDATE content SET view_count = view_count + 1 WHERE content_id = 102;
-- Other sessions won't see this change until commit
COMMIT;

-- session 2: Another user views same content simultaneously
START TRANSACTION;
SELECT view_count FROM content WHERE content_id = 102;
UPDATE content SET view_count = view_count + 1 WHERE content_id = 102;
COMMIT;

-- durability: Changes persist after system restart
START TRANSACTION;
INSERT INTO user_interactions (user_id, content_id, interaction_type, rating) VALUES (2, 102, 'view', NULL);
UPDATE users SET total_interactions = total_interactions + 1 WHERE user_id = 2;
UPDATE content SET view_count = view_count + 1 WHERE content_id = 102;
COMMIT;

-- Verify final state
SELECT * FROM users;
SELECT * FROM content;
SELECT * FROM user_interactions;