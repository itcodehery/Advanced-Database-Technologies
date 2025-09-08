CREATE DATABASE Company;

USE Company; 

CREATE TABLE department (
	dept_id INT auto_increment PRIMARY KEY NOT NULL,
    dept_name VARCHAR(100) NOT NULL
 );
 
 CREATE TABLE projects (
		p_id INT auto_increment PRIMARY KEY NOT NULL,
        proj_name VARCHAR(100) NOT NULL
    );

CREATE TABLE Employee (
 id INT auto_increment PRIMARY KEY NOT NULL,
 emp_name VARCHAR(100) NOT NULL,
 dept_id INT NOT NULL,
 proj_id INT NOT NULL,
 credit_score INT NOT NULL,
 foreign key (dept_id) REFERENCES department(dept_id),
 foreign key (proj_id) REFERENCES projects(p_id),
CONSTRAINT check_credit_score CHECK (credit_score >= 500 AND credit_score < 1100)
 );
    
INSERT INTO department (dept_name) VALUES ("IT");
INSERT INTO department (dept_name) VALUES ("Finance");
INSERT INTO department (dept_name) VALUES ("HR");
SELECT * FROM department;
INSERT INTO projects (proj_name) VALUES ("Webapp for Business");
INSERT INTO projects (proj_name) VALUES ("Scaling Backend");
INSERT INTO projects (proj_name) VALUES ("Reducing Expense");
INSERT INTO projects (proj_name) VALUES ("Recruiting more Apprentices");

SELECT * FROM projects;
 
INSERT INTO Employee (emp_name, dept_id,proj_id, credit_score) VALUES ("Arden",1,1,750);
INSERT INTO Employee (emp_name, dept_id,proj_id,credit_score) VALUES ("Kartik",1,2,674);
INSERT INTO Employee (emp_name, dept_id,proj_id,credit_score) VALUES ("Jacob",2,3,692);
INSERT INTO Employee (emp_name, dept_id, proj_id,credit_score) VALUES ("Arnav",3,4,709);

SELECT * FROM Employee;

-- ATOMICITY
START TRANSACTION;
UPDATE Employee SET proj_id = 2 WHERE id = 1;
UPDATE Employee SET proj_id = 1 WHERE id = 2;
COMMIT;

START TRANSACTION;
UPDATE Employee SET proj_id = 3 WHERE id = 1;
UPDATE Employee SET credit_score = 400 WHERE id = 2; -- This will fail
ROLLBACK;

-- CONSISTENCY
START TRANSACTION;
-- This will fail due to the check_credit_score constraint
INSERT INTO Employee (emp_name, dept_id, proj_id, credit_score) VALUES ('Invalid User', 1, 1, 300);
COMMIT;

-- ISOLATION
START TRANSACTION;
UPDATE Employee SET emp_name = 'Arden (Updated)' WHERE id = 1;
-- In a separate transaction, we can still see the old name until this one is committed.
SELECT * FROM Employee;
COMMIT;
UPDATE Employee SET emp_name = 'Arden' WHERE id = 1;
COMMIT;
SELECT * FROM Employee;

-- DURABILITY
START TRANSACTION;
UPDATE projects SET proj_name = 'New Super Secret Project' WHERE p_id = 1;
COMMIT; -- This change is now permanent.

UPDATE projects SET proj_name = 'Webapp for Business' WHERE p_id = 1;
COMMIT;
