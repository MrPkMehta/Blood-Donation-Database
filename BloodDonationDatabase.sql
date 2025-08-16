-- Blood Donation Database Full Setup Script

-- 1. Create Database
CREATE DATABASE IF NOT EXISTS blood_donation_db;
USE blood_donation_db;

-- 2. Create Tables

CREATE TABLE Donors (
    donor_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    age INT,
    gender VARCHAR(10),
    blood_group VARCHAR(5),
    address VARCHAR(255),
    phone VARCHAR(15),
    last_donated DATE
);

CREATE TABLE Blood_Inventory (
    inventory_id INT AUTO_INCREMENT PRIMARY KEY,
    blood_group VARCHAR(5) NOT NULL UNIQUE,
    units INT NOT NULL DEFAULT 0,
    added_date DATE
);

CREATE TABLE Donations (
    donation_id INT AUTO_INCREMENT PRIMARY KEY,
    donor_id INT NOT NULL,
    units INT NOT NULL,
    blood_group VARCHAR(5),
    donation_date DATE,
    FOREIGN KEY (donor_id) REFERENCES Donors(donor_id)
);

CREATE TABLE Recipients (
    recipient_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    required_blood VARCHAR(5),
    quantity INT NOT NULL,
    contact VARCHAR(15),
    hospital VARCHAR(100),
    request_date DATE
);

-- 3. Insert Sample Data

INSERT INTO Donors (name, age, gender, blood_group, address, phone, last_donated) VALUES
('Rahul Sharma', 28, 'Male', 'O+', 'Delhi', '9999999991', '2025-07-01'),
('Priya Mehta', 26, 'Female', 'A+', 'Mumbai', '8888888882', '2025-07-10'),
('Suresh Kumar', 35, 'Male', 'B+', 'Chennai', '7777777773', '2025-06-15');

INSERT INTO Blood_Inventory (blood_group, units, added_date) VALUES
('O+', 5, '2025-07-01'),
('A+', 3, '2025-07-10'),
('B+', 4, '2025-06-15');

INSERT INTO Donations (donor_id, units, blood_group, donation_date) VALUES
(1, 2, 'O+', '2025-07-01'),
(2, 3, 'A+', '2025-07-10'),
(3, 4, 'B+', '2025-06-15');

INSERT INTO Recipients (name, required_blood, quantity, contact, hospital, request_date) VALUES
('Amit Joshi', 'O+', 2, '7363567890', 'Apollo Hospital', '2025-08-10'),
('Sunita Gupta', 'A+', 1, '8374837843', 'Max Hospital', '2025-08-12');

-- 4. Functional Queries

-- 4.1 Check blood availability for a blood group
SELECT blood_group, units 
FROM Blood_Inventory 
WHERE blood_group = 'A+' AND units > 0;

-- 4.2 Add a new donor and donation (example with check for inventory)

-- Add new donor
INSERT INTO Donors (name, age, gender, blood_group, address, phone, last_donated) VALUES 
('Deepak Singh', 30, 'Male', 'AB+', 'Jaipur', '6622773344', '2025-08-01');

-- Add donation
INSERT INTO Donations (donor_id, units, blood_group, donation_date) VALUES 
(LAST_INSERT_ID(), 2, 'AB+', '2025-08-15');

-- Update donor last donated date
UPDATE Donors SET last_donated = '2025-08-15' WHERE donor_id = LAST_INSERT_ID();

-- Insert into inventory if not exists
INSERT INTO Blood_Inventory (blood_group, units, added_date)
SELECT 'AB+', 2, '2025-08-15' 
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM Blood_Inventory WHERE blood_group = 'AB+');

-- Update inventory (use inventory_id which is primary key) 
UPDATE Blood_Inventory
SET units = units + 2, added_date = '2025-08-15'
WHERE blood_group = 'AB+';

-- 4.3 Register blood request and fulfill it
INSERT INTO Recipients (name, required_blood, quantity, contact, hospital, request_date) VALUES 
('Neha Singh', 'B+', 1, '9988776655', 'City Hospital', '2025-08-16');

-- Reduce inventory units safely (disable safe update mode or use primary key)
SET SQL_SAFE_UPDATES = 0;

UPDATE Blood_Inventory 
SET units = units - 1 
WHERE blood_group = 'B+' AND units >= 1;

SET SQL_SAFE_UPDATES = 1;

-- 4.4 Display donors for a blood group
SELECT name, phone, address, last_donated 
FROM Donors 
WHERE blood_group = 'O+' 
ORDER BY last_donated DESC;

-- 4.5 Show all current blood inventory
SELECT blood_group, units 
FROM Blood_Inventory 
WHERE units > 0;

-- 4.6 Show recent donations
SELECT d.name, dn.units, dn.blood_group, dn.donation_date
FROM Donations dn
JOIN Donors d ON dn.donor_id = d.donor_id
ORDER BY dn.donation_date DESC
LIMIT 5;

-- 4.7 List all active blood requests by recipients
SELECT name, required_blood, quantity, hospital, request_date 
FROM Recipients 
ORDER BY request_date DESC;

-- 5. (Optional) Stored Procedure to register new donation and update inventory atomically
DELIMITER //
CREATE PROCEDURE RegisterDonation(
    IN p_name VARCHAR(100),
    IN p_age INT,
    IN p_gender VARCHAR(10),
    IN p_blood_group VARCHAR(5),
    IN p_address VARCHAR(255),
    IN p_phone VARCHAR(15),
    IN p_units INT,
    IN p_donation_date DATE
)
BEGIN
    DECLARE donorID INT;

    INSERT INTO Donors (name, age, gender, blood_group, address, phone, last_donated)
    VALUES (p_name, p_age, p_gender, p_blood_group, p_address, p_phone, p_donation_date);
    SET donorID = LAST_INSERT_ID();

    INSERT INTO Donations (donor_id, units, blood_group, donation_date)
    VALUES (donorID, p_units, p_blood_group, p_donation_date);

    INSERT INTO Blood_Inventory (blood_group, units, added_date)
    SELECT p_blood_group, p_units, p_donation_date FROM DUAL
    WHERE NOT EXISTS (SELECT 1 FROM Blood_Inventory WHERE blood_group = p_blood_group);

    UPDATE Blood_Inventory
    SET units = units + p_units, added_date = p_donation_date
    WHERE blood_group = p_blood_group;
END 
