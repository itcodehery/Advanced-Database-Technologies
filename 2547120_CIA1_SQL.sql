CREATE DATABASE Logistics;
USE Logistics;

CREATE TABLE Suppliers (
	s_no VARCHAR(10) PRIMARY KEY NOT NULL,
    s_name VARCHAR(10) NOT NULL,
    stat INT,
    city VARCHAR(10)
    );
    
CREATE TABLE Parts (
	p_no VARCHAR(10) PRIMARY KEY NOT NULL,
    p_name VARCHAR(10) NOT NULL,
	color VARCHAR(10),
    weight decimal,
    city VARCHAR(10),
    CONSTRAINT check_weight CHECK (weight > 10)
    );
    
CREATE TABLE Projects (
	j_no VARCHAR(10) PRIMARY KEY NOT NULL,
    j_name VARCHAR(20) NOT NULL,
    city VARCHAR(10)
);

CREATE TABLE Shipments (
	s_no VARCHAR(10),
    p_no VARCHAR(10),
    j_no VARCHAR(10),
    qty int NOT NULL,
	foreign key (s_no) REFERENCES Suppliers(s_no),
    foreign key (p_no) REFERENCES Parts(p_no),
    foreign key (j_no) REFERENCES Projects(j_no)
);

INSERT INTO Suppliers (s_no,s_name,stat,city) VALUES 
("S1","Smith",20,"London"),
("S2","Jones",10,"Paris"),
("S3","Blake",30,"Paris"),
("S4","Clark",20,"London"),
("S5","Adams",30,"Athens");

INSERT INTO Parts (p_no,p_name,color,weight,city)  VALUES 
("P1","Nut","Red",12.0,"London"),
("P2","Bolt","Green",17.0,"Paris"),
("P3","Screw","Blue",17.0,"Rome"),
("P4","Screw","Red",14.0,"London"),
("P5","Cam","Blue",12.0,"Paris"),
("P6","Cog","Red",19.0,"London");

INSERT INTO Projects (j_no,j_name,city) VALUES 
("J1","Montago","London"),
("J2","Cat","Paris"),
("J3","Box","London"),
("J4","Montago","Rome"),
("J5","Eagles","Athens");

INSERT INTO Shipments (s_no,p_no,j_no,qty) VALUES
("S1","P1","J1",350),
("S1","P3","J3",120),
("S2","P1","J1",620),
("S3","P2","J3",700),
("S2","P2","J4",250),
("S4","P3","J2",125),
("S5","P4","J2",325);

SELECT * FROM Shipments;
-- Q1. 1. Add Shipment Date Field to the Shipment Table and add the details respectively 
ALTER TABLE Shipments add COLUMN shipment_date date;

UPDATE Shipments SET shipment_date = "2025-06-30" WHERE Shipments.s_no = "S1" AND Shipments.p_no = "P1" AND Shipments.j_no = "J1";
UPDATE Shipments SET shipment_date = "2025-07-01" WHERE Shipments.s_no = "S1" AND Shipments.p_no = "P3" AND Shipments.j_no = "J3";
UPDATE Shipments SET shipment_date = "2025-07-02" WHERE Shipments.s_no = "S2" AND Shipments.p_no = "P1" AND Shipments.j_no = "J1";
UPDATE Shipments SET shipment_date = "2025-07-03" WHERE Shipments.s_no = "S3" AND Shipments.p_no = "P2" AND Shipments.j_no = "J3";
UPDATE Shipments SET shipment_date = "2025-07-04" WHERE Shipments.s_no = "S2" AND Shipments.p_no = "P2" AND Shipments.j_no = "J4";
UPDATE Shipments SET shipment_date = "2025-07-05" WHERE Shipments.s_no = "S4" AND Shipments.p_no = "P3" AND Shipments.j_no = "J2";
UPDATE Shipments SET shipment_date = "2025-04-06" WHERE Shipments.s_no = "S5" AND Shipments.p_no = "P4" AND Shipments.j_no = "J2";

SELECT * FROM Shipments;
-- Q1.2. Disable any one constraint described already from any one table.
ALTER TABLE Parts
DROP CONSTRAINT check_weight;

DESC Parts;

-- Q1.3. Full details of all projects in London
SELECT * FROM Projects WHERE city = "London";

-- Q1.4. Get details of suppliers who are supplying quantities greater than 500 to the projects
SELECT * FROM Suppliers WHERE s_no IN (SELECT s_no FROM Shipments WHERE qty > 500);

-- Q1.5. List the products supplied in the month of April
SELECT * FROM Shipments WHERE MONTH(shipment_date) = 4;

-- Q1.6. List the max, min, and average of the products of each color.
SELECT 
    MIN(color_count) as min_count,
    MAX(color_count) as max_count,
    AVG(color_count) as avg_count
FROM (
    SELECT COUNT(*) as color_count
    FROM Parts 
    GROUP BY color
) as color_counts;

-- Q1.7. Sort and list the details of the Parts based on their weight
SELECT * FROM Parts order by weight;

-- Q1.8. List the total number of quantities of the parts supplied to each project
SELECT p_no, SUM(qty) FROM Shipments GROUP BY p_no;
