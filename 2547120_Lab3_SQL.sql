-- Content Streaming and Recommendation System
CREATE DATABASE ContentSystem;
USE ContentSystem;

-- Create Tables
CREATE TABLE User (
    User_ID INT PRIMARY KEY,
    Username VARCHAR(50) UNIQUE,
    Email VARCHAR(100),
    First_Name VARCHAR(50),
    Last_Name VARCHAR(50),
    Subscription_ID INT,
    Country VARCHAR(50),
    Account_Status VARCHAR(20)
);

CREATE TABLE Subscription (
    Subscription_ID INT PRIMARY KEY,
    Plan_Name VARCHAR(50),
    Price DECIMAL(10,2),
    Max_Devices INT,
    Ad_Free BOOLEAN,
    Subscription_Status VARCHAR(20)
);

CREATE TABLE Content (
    Content_ID INT PRIMARY KEY,
    Title VARCHAR(200),
    Content_Type VARCHAR(50),
    Duration INT,
    Creator_ID INT,
    Genre_ID INT,
    Average_Rating DECIMAL(3,2),
    View_Count INT,
    Content_Status VARCHAR(20)
);

CREATE TABLE Content_Creator (
    Creator_ID INT PRIMARY KEY,
    Creator_Name VARCHAR(100),
    Creator_Type VARCHAR(50),
    Country VARCHAR(50),
    Verified BOOLEAN
);

CREATE TABLE Viewing_Session (
    Session_ID INT PRIMARY KEY,
    User_ID INT,
    Content_ID INT,
    Duration_Watched INT,
    Progress_Percentage DECIMAL(5,2),
    Completion_Status VARCHAR(20)
);

CREATE TABLE Rating (
    Rating_ID INT PRIMARY KEY,
    User_ID INT,
    Content_ID INT,
    Rating_Value INT,
    Review_Text TEXT,
    Rating_Date DATETIME
);

-- Insert Sample Data
INSERT INTO Subscription VALUES 
(1, 'Basic', 9.99, 1, FALSE, 'active'),
(2, 'Premium', 15.99, 4, TRUE, 'active'),
(3, 'Family', 19.99, 6, TRUE, 'active');

INSERT INTO User VALUES 
(1, 'john_doe', 'john@email.com', 'John', 'Doe', 1, 'USA', 'active'),
(2, 'jane_smith', 'jane@email.com', 'Jane', 'Smith', 2, 'Canada', 'active'),
(3, 'bob_wilson', 'bob@email.com', 'Bob', 'Wilson', NULL, 'UK', 'suspended'),
(4, 'alice_brown', 'alice@email.com', 'Alice', 'Brown', 3, 'Australia', 'active');

INSERT INTO Content_Creator VALUES 
(1, 'Netflix Studios', 'studio', 'USA', TRUE),
(2, 'BBC Productions', 'studio', 'UK', TRUE),
(3, 'Independent Films Inc', 'production company', 'Canada', FALSE);

INSERT INTO Content VALUES 
(1, 'Stranger Things', 'TV Series', 480, 1, 1, 4.5, 1000000, 'active'),
(2, 'The Crown', 'TV Series', 600, 2, 2, 4.2, 800000, 'active'),
(3, 'Indie Documentary', 'Documentary', 90, 3, 3, 3.8, 50000, 'active'),
(4, 'Upcoming Movie', 'Movie', 120, 1, 1, NULL, 0, 'coming soon');

INSERT INTO Viewing_Session VALUES 
(1, 1, 1, 45, 75.0, 'paused'),
(2, 2, 1, 60, 100.0, 'completed'),
(3, 1, 2, 30, 50.0, 'abandoned'),
(4, 4, 3, 90, 100.0, 'completed');

INSERT INTO Rating VALUES 
(1, 1, 1, 5, 'Amazing series!', '2024-01-15 10:30:00'),
(2, 2, 1, 4, 'Really good', '2024-01-16 14:20:00'),
(3, 4, 3, 4, 'Informative documentary', '2024-01-17 16:45:00');


-- 1. NATURAL JOIN
-- Natural join automatically joins tables on columns with same names
-- Here, User and Subscription both have Subscription_ID column

SELECT u.Username, u.First_Name, u.Last_Name, s.Plan_Name, s.Price
FROM User u
NATURAL JOIN Subscription s;

-- 2. INNER JOIN
-- Get users with their subscription details (only users who have subscriptions)
-- This excludes users without active subscriptions (like suspended accounts)

SELECT u.User_ID, u.Username, u.First_Name, u.Last_Name, 
       s.Plan_Name, s.Price, s.Max_Devices
FROM User u
INNER JOIN Subscription s ON u.Subscription_ID = s.Subscription_ID;

-- 3. LEFT JOIN (LEFT OUTER JOIN)
-- Get all users regardless of whether they have subscriptions
-- This includes users who might not have active subscriptions

SELECT u.User_ID, u.Username, u.Account_Status, 
       s.Plan_Name, s.Price
FROM User u
LEFT JOIN Subscription s ON u.Subscription_ID = s.Subscription_ID;

-- 4. RIGHT JOIN (RIGHT OUTER JOIN)
-- Get all subscriptions and show which users have them
-- This shows all subscription plans, even if no user is currently subscribed

SELECT s.Subscription_ID, s.Plan_Name, s.Price,
       u.Username, u.First_Name, u.Last_Name
FROM User u
RIGHT JOIN Subscription s ON u.Subscription_ID = s.Subscription_ID;

-- 5. FULL OUTER JOIN
-- MySQL doesn't support FULL OUTER JOIN directly, so we use UNION of LEFT and RIGHT JOINs
-- Get complete picture of users and subscriptions relationship

SELECT u.User_ID, u.Username, s.Subscription_ID, s.Plan_Name, s.Price
FROM User u
LEFT JOIN Subscription s ON u.Subscription_ID = s.Subscription_ID
UNION
SELECT u.User_ID, u.Username, s.Subscription_ID, s.Plan_Name, s.Price
FROM User u
RIGHT JOIN Subscription s ON u.Subscription_ID = s.Subscription_ID;

-- 1. UNION Operation
-- Get all users who are either Premium subscribers 
-- OR have watched content for more than 60 minutes in a single session

SELECT DISTINCT u.User_ID, u.Username, u.Email, 'Premium Subscriber' as User_Type
FROM User u
JOIN Subscription s ON u.Subscription_ID = s.Subscription_ID
WHERE s.Plan_Name = 'Premium'

UNION

SELECT DISTINCT u.User_ID, u.Username, u.Email, 'Heavy Watcher' as User_Type
FROM User u
JOIN Viewing_Session vs ON u.User_ID = vs.User_ID
WHERE vs.Duration_Watched > 60
ORDER BY Username;

-- 2. UNION ALL Operation
-- Get complete list of all user activities including 
-- duplicate entries for users who fit multiple criteria

SELECT u.User_ID, u.Username, 'Active Subscription' as Activity_Type, s.Plan_Name as Details
FROM User u
JOIN Subscription s ON u.Subscription_ID = s.Subscription_ID
WHERE u.Account_Status = 'active'

UNION ALL

SELECT u.User_ID, u.Username, 'Content Watcher' as Activity_Type, c.Title as Details
FROM User u
JOIN Viewing_Session vs ON u.User_ID = vs.User_ID
JOIN Content c ON vs.Content_ID = c.Content_ID
WHERE vs.Duration_Watched > 30

UNION ALL

SELECT u.User_ID, u.Username, 'Content Reviewer' as Activity_Type, CONCAT('Rated: ', r.Rating_Value, ' stars') as Details
FROM User u
JOIN Rating r ON u.User_ID = r.User_ID
ORDER BY User_ID, Activity_Type;

-- 3. INTERSECT Operation 

-- Find users who BOTH have Premium subscriptions 
-- AND have completed at least one viewing session

SELECT DISTINCT u.User_ID, u.Username, u.Email
FROM User u
JOIN Subscription s ON u.Subscription_ID = s.Subscription_ID
WHERE s.Plan_Name = 'Premium'
  AND EXISTS (
    SELECT 1 FROM Viewing_Session vs 
    WHERE vs.User_ID = u.User_ID 
    AND vs.Completion_Status = 'completed'
  )
ORDER BY u.Username;

-- 4. MINUS/Difference Operation
-- Find users who have active subscriptions 
-- BUT have never watched any content

SELECT u.User_ID, u.Username, u.Email, s.Plan_Name
FROM User u
JOIN Subscription s ON u.Subscription_ID = s.Subscription_ID
WHERE u.Account_Status = 'active'
  AND NOT EXISTS (
    SELECT 1 FROM Viewing_Session vs 
    WHERE vs.User_ID = u.User_ID
  )
ORDER BY s.Plan_Name, u.Username;

-- Top 2 Most Watched Items
SELECT Title, View_Count
FROM Content
WHERE View_Count >= (
    SELECT MIN(View_Count) FROM (
        SELECT View_Count
        FROM Content
        ORDER BY View_Count DESC
        LIMIT 2
    ) AS TopContent
)
ORDER BY View_Count DESC;

-- Users Who Watched Content by 'Netflix Studios'
SELECT DISTINCT u.User_ID, u.Username
FROM User u
WHERE EXISTS (
    SELECT 1
    FROM Viewing_Session vs
    JOIN Content c ON vs.Content_ID = c.Content_ID
    JOIN Content_Creator cc ON c.Creator_ID = cc.Creator_ID
    WHERE vs.User_ID = u.User_ID
      AND cc.Creator_Name = 'Netflix Studios'
);

-- Genres With More Than 1 Active Content
SELECT c.Genre_ID, COUNT(*) AS Total_Active_Content
FROM Content c
WHERE c.Content_Status = 'active'
GROUP BY c.Genre_ID
HAVING COUNT(*) > 1;

-- Highest-Rated Content Per Creator
SELECT c.Title, c.Average_Rating, cc.Creator_Name
FROM Content c
JOIN Content_Creator cc ON c.Creator_ID = cc.Creator_ID
WHERE c.Average_Rating = (
    SELECT MAX(c2.Average_Rating)
    FROM Content c2
    WHERE c2.Creator_ID = c.Creator_ID
);

-- Devices of Premium Users (using Subquery)
SELECT u.User_ID, u.Username, s.Plan_Name, s.Price
FROM User u
JOIN Subscription s ON u.Subscription_ID = s.Subscription_ID
WHERE s.Price = (
    SELECT MAX(Price)
    FROM Subscription
);
