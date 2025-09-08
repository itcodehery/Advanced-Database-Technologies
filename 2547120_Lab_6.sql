CREATE DATABASE streaming_platform;
USE streaming_platform;

CREATE TABLE data_items (
    item_id INT PRIMARY KEY,
    content_id INT,
    view_count INT,
    rating_sum DECIMAL(10,2),
    rating_count INT,
    read_timestamp INT DEFAULT 0,
    write_timestamp INT DEFAULT 0
);

CREATE TABLE transactions (
    transaction_id INT PRIMARY KEY,
    timestamp INT,
    status ENUM('ACTIVE', 'COMMITTED', 'ABORTED') DEFAULT 'ACTIVE'
);

CREATE TABLE transaction_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    transaction_id INT,
    operation ENUM('READ', 'WRITE'),
    item_id INT,
    old_view_count INT,
    new_view_count INT,
    old_rating_sum DECIMAL(10,2),
    new_rating_sum DECIMAL(10,2),
    timestamp INT,
    result ENUM('SUCCESS', 'ABORT') DEFAULT 'SUCCESS'
);

INSERT INTO data_items (item_id, content_id, view_count, rating_sum, rating_count, read_timestamp, write_timestamp) 
VALUES (1, 101, 5000, 850.5, 200, 0, 0);

INSERT INTO transactions (transaction_id, timestamp, status) 
VALUES (1, 10, 'ACTIVE'), (2, 15, 'ACTIVE');

DELIMITER //

CREATE PROCEDURE read_operation(IN t_id INT, IN item INT)
BEGIN
    DECLARE t_timestamp INT;
    DECLARE item_write_ts INT;
    DECLARE item_read_ts INT;
    DECLARE views INT;
    DECLARE rating_s DECIMAL(10,2);
    
    SELECT timestamp INTO t_timestamp FROM transactions WHERE transaction_id = t_id;
    SELECT write_timestamp, read_timestamp, view_count, rating_sum 
    INTO item_write_ts, item_read_ts, views, rating_s 
    FROM data_items WHERE item_id = item;
    
    IF t_timestamp < item_write_ts THEN
        UPDATE transactions SET status = 'ABORTED' WHERE transaction_id = t_id;
        INSERT INTO transaction_log (transaction_id, operation, item_id, timestamp, result) 
        VALUES (t_id, 'READ', item, t_timestamp, 'ABORT');
    ELSE
        IF t_timestamp > item_read_ts THEN
            UPDATE data_items SET read_timestamp = t_timestamp WHERE item_id = item;
        END IF;
        INSERT INTO transaction_log (transaction_id, operation, item_id, old_view_count, old_rating_sum, timestamp, result) 
        VALUES (t_id, 'READ', item, views, rating_s, t_timestamp, 'SUCCESS');
    END IF;
END //

CREATE PROCEDURE write_operation(IN t_id INT, IN item INT, IN new_views INT, IN new_rating DECIMAL(10,2))
BEGIN
    DECLARE t_timestamp INT;
    DECLARE item_write_ts INT;
    DECLARE item_read_ts INT;
    DECLARE old_views INT;
    DECLARE old_rating DECIMAL(10,2);
    
    SELECT timestamp INTO t_timestamp FROM transactions WHERE transaction_id = t_id;
    SELECT write_timestamp, read_timestamp, view_count, rating_sum 
    INTO item_write_ts, item_read_ts, old_views, old_rating 
    FROM data_items WHERE item_id = item;
    
    IF t_timestamp < item_read_ts OR t_timestamp < item_write_ts THEN
        UPDATE transactions SET status = 'ABORTED' WHERE transaction_id = t_id;
        INSERT INTO transaction_log (transaction_id, operation, item_id, old_view_count, new_view_count, old_rating_sum, new_rating_sum, timestamp, result) 
        VALUES (t_id, 'WRITE', item, old_views, new_views, old_rating, new_rating, t_timestamp, 'ABORT');
    ELSE
        UPDATE data_items SET view_count = new_views, rating_sum = new_rating, write_timestamp = t_timestamp WHERE item_id = item;
        INSERT INTO transaction_log (transaction_id, operation, item_id, old_view_count, new_view_count, old_rating_sum, new_rating_sum, timestamp, result) 
        VALUES (t_id, 'WRITE', item, old_views, new_views, old_rating, new_rating, t_timestamp, 'SUCCESS');
    END IF;
END //

DELIMITER ;

CALL read_operation(1, 1);
CALL write_operation(2, 1, 5001, 855.0);
CALL read_operation(2, 1);
CALL write_operation(1, 1, 5002, 860.0);
-- truncate transaction_log;
SELECT * FROM data_items;
SELECT * FROM transactions;
SELECT * FROM transaction_log;