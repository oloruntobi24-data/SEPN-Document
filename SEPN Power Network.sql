-- ===========STEP 1 CREATE & SELECT DATBASE==============
CREATE DATABASE IF NOT EXISTS SEPN_Charges_db;
USE SEPN_Charges_db;

-- ========Table for 2022/23
CREATE TABLE IF NOT EXISTS Sepn_Charges_2022_2023_tb(
 Name						VARCHAR(100),		
Import_Super_Red_charge		DECIMAL(10,4),
Import_fixed_charge			DECIMAL(12,4),
Export_Super_Red_charge		DECIMAL(10,4),
Export_fixed_charge			DECIMAL(12,4)

);

-- ==========Table for 2023/24 (includes residual charging band)
CREATE TABLE IF NOT EXISTS	Sepn_Charges_2023_2024_tb(
Name						VARCHAR(100),
Residual_Charging_Band		INT,
Import_Super_Red_charge		DECIMAL(10,4),
Import_fixed_charge			DECIMAL(12,4),
Export_Super_Red_charge		DECIMAL(10,4),
Export_fixed_charge			DECIMAL(12,4)

);


-- ==========Table for 2024/25 (includes residual charging band)
CREATE TABLE IF NOT EXISTS	Sepn_Charges_2024_2025_tb(
Name						VARCHAR(100),
Residual_Charging_Band		INT,
Import_Super_Red_charge		DECIMAL(10,4),
Import_fixed_charge			DECIMAL(12,4),
Export_Super_Red_charge		DECIMAL(10,4),
Export_fixed_charge			DECIMAL(12,4)

);


-- ==== LOAD CSV DATA INTO TABLES =========

SET GLOBAL local_infile = 'ON';
SHOW GLOBAL VARIABLES LIKE 'local_infile';
SHOW VARIABLES LIKE 'secure_file_priv';


LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/input_files/sepn_charges_2022_23.csv'
INTO TABLE Sepn_Charges_2022_2023_tb
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(Name,Import_Super_Red_charge, Import_fixed_charge,
 Export_Super_Red_charge, Export_fixed_charge);
 
 
 
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/input_files/sepn_charges_2023_24.csv'
INTO TABLE Sepn_Charges_2023_2024_tb
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(Name,Residual_Charging_Band, Import_Super_Red_charge, Import_fixed_charge,
 Export_Super_Red_charge, Export_fixed_charge);
 
 
 LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/input_files/sepn_charges_2024_25.csv'
INTO TABLE Sepn_Charges_2024_2025_tb
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(Name,Residual_Charging_Band, Import_Super_Red_charge, Import_fixed_charge,
 Export_Super_Red_charge, Export_fixed_charge);
 
-- ========TASK 1: CHECK TABLE STRUCTURES=====
-- ====== DESCRIBE shows column names, data types, nullability, keys======

DESCRIBE Sepn_Charges_2022_2023_tb;
DESCRIBE Sepn_Charges_2023_2024_tb;
DESCRIBE Sepn_Charges_2024_2025_tb;

-- ======= TASK2: NUMBER OF RECORDS IN EACH TABLE
-- ======= =========================
SELECT 'sepn_charges_2022_23' as Year_Period,
		COUNT(*) as Total_Records
from Sepn_Charges_2022_2023_tb

UNION ALL

SELECT 'sepn_charges_2023_24' as Year_Period,
		COUNT(*) as Total_Records
from Sepn_Charges_2023_2024_tb

UNION ALL

SELECT 'sepn_charges_2024_25' as Year_Period,
		COUNT(*) as Total_Records
from Sepn_Charges_2024_2025_tb;


-- ==============================================
 -- TASK 3: NON-FINAL DEMAND CUSTOMERS
--  Definition: Residual_Charging_Band = 0
--  Applicable to 2023/24 and 2024/25 only
--  (2022/23 has no Residual Band column)
 -- ===============================================


SELECT 'sepn_charges_2023_24' AS Year_Period,
		COUNT(*) AS Non_Final_Demand_Customers
FROM  Sepn_Charges_2023_2024_tb
WHERE Residual_Charging_Band = 0

UNION ALL

SELECT 'sepn_charges_2024_25' AS Year_Period,
		COUNT(*) AS Non_Final_Demand_Customers
FROM  Sepn_Charges_2024_2025_tb
WHERE Residual_Charging_Band = 0;


-- =====ASK 4: FINAL DEMAND CUSTOMERS============
--  Definition: Residual_Charging_Band BETWEEN 1 AND 4
--  Applicable to 2023/24 and 2024/25 only
-- =======================================

SELECT 'sepn_charges_2023_24' AS Year_Period,
	COUNT(*) AS Final_Demand_Customers
FROM Sepn_Charges_2023_2024_tb
WHERE Residual_Charging_Band BETWEEN 1 AND 4

UNION ALL 
SELECT 'sepn_charges_2024_25' AS Year_Period,
	COUNT(*) AS Final_Demand_Customers
FROM Sepn_Charges_2024_2025_tb
WHERE Residual_Charging_Band BETWEEN 1 AND 4; 

-- ============================================================
--  TASK 5: ANNUAL IMPORT FIXED CHARGES PER CUSTOMER
--  Formula: Import_fixed_charge (daily) x 365 days
--  Note: we use 365 days as the standard annual multiplier.
--        Adjust to 366 for leap years if required.
-- ============================================================

-- ===2022/23
SELECT Name,
       Import_fixed_charge AS Daily_Import_Fixed_Charge,
       ROUND(Import_fixed_charge * 365, 2) AS Annual_Import_Fixed_Charge
FROM Sepn_Charges_2022_2023_tb
ORDER BY Name;

-- ====2023/2024
SELECT Name,
       Import_fixed_charge AS Daily_Import_Fixed_Charge,
       ROUND(Import_fixed_charge * 365, 2) AS Annual_Import_Fixed_Charge
FROM Sepn_Charges_2023_2024_tb
ORDER BY Name;


-- ====2024/2025
SELECT Name,
       Import_fixed_charge AS Daily_Import_Fixed_Charge,
       ROUND(Import_fixed_charge * 365, 2) AS Annual_Import_Fixed_Charge
FROM Sepn_Charges_2024_2025_tb
ORDER BY Name;


-- ============================================================
--  TASK 6: CROSS-YEAR COMPARISON QUERY
--  Extracts: 2023/24 customer name, 2023/24 residual band,
--            daily & annual import fixed charges for all 3 years.
--
--  Conditions:
--    a) 2023/24 Residual Band = 2024/25 Residual Band
--    b) 2023/24 Name = 2024/25 Name = 2022/23 Name
-- ============================================================


SELECT 
    t23.Name AS Customer_Name,
    t23.Residual_Charging_Band AS Residual_Charging_Band_23_24,

    -- Daily Import Fixed Charges
    t22.Import_fixed_charge AS Daily_Import_Fixed_Charge_22_23,
    t23.Import_fixed_charge AS Daily_Import_Fixed_Charge_23_24,
    t24.Import_fixed_charge AS Daily_Import_Fixed_Charge_24_25,

    -- Annual Import Fixed Charges
    ROUND(t22.Import_fixed_charge * 365, 2) AS Annual_Import_Fixed_Charge_2022_23,
    ROUND(t23.Import_fixed_charge * 365, 2) AS Annual_Import_Fixed_Charge_2023_24,
    ROUND(t24.Import_fixed_charge * 365, 2) AS Annual_Import_Fixed_Charge_2024_25

FROM Sepn_Charges_2023_2024_tb t23

JOIN Sepn_Charges_2024_2025_tb t24
    ON t23.Name = t24.Name
    AND t23.Residual_Charging_Band = t24.Residual_Charging_Band

JOIN Sepn_Charges_2022_2023_tb t22
    ON t23.Name = t22.Name

ORDER BY t23.Name;

 -- ============================================================
--  TASK 7: CREATE A VIEW (VIRTUAL/TEMPORARY TABLE)
-- ========================================================

CREATE VIEW sepn_view  AS
SELECT
    t23.Name                                   AS Customer_Name,
    t23.Residual_Charging_Band                 AS Residual_Band_23_24,

    t22.Import_fixed_charge                    AS Daily_Import_Fixed_2022_23,
    t23.Import_fixed_charge                    AS Daily_Import_Fixed_2023_24,
    t24.Import_fixed_charge                    AS Daily_Import_Fixed_2024_25,

    ROUND(t22.Import_fixed_charge * 365, 2)    AS Annual_Import_Fixed_2022_23,
    ROUND(t23.Import_fixed_charge * 365, 2)    AS Annual_Import_Fixed_2023_24,
    ROUND(t24.Import_fixed_charge * 365, 2)    AS Annual_Import_Fixed_2024_25

FROM Sepn_Charges_2023_2024_tb t23

JOIN Sepn_Charges_2024_2025_tb t24
    ON  t23.Name = t24.Name
    AND t23.Residual_Charging_Band = t24.Residual_Charging_Band

JOIN Sepn_Charges_2022_2023_tb t22
    ON  t23.Name = t22.Name;
    
   SHOW FULL TABLES WHERE Table_type = 'VIEW'; 
   
   -- ============================================================
--  TASK 8: AGGREGATE ANNUAL FIXED CHARGES BY RESIDUAL BAND
--  Queries from the view created in Task 7
--  Sums annual import fixed charges per band, per year
--  Ordered by Residual Band (ascending)
-- ============================================================
   
   SELECT
    Residual_Band_23_24      AS Residual_Band,

    -- Count of customers per band
    COUNT(Customer_Name)      AS Customer_Count,

    -- Aggregated annual import fixed charges per year
    ROUND(SUM(Annual_Import_Fixed_2022_23), 2)      AS Total_Annual_Fixed_2022_23,
    ROUND(SUM(Annual_Import_Fixed_2023_24), 2)      AS Total_Annual_Fixed_2023_24,
    ROUND(SUM(Annual_Import_Fixed_2024_25), 2)       AS Total_Annual_Fixed_2024_25,

    -- Average per band per year (useful for comparison)
    ROUND(AVG(Annual_Import_Fixed_2022_23), 2)             AS Avg_Annual_Fixed_2022_23,
    ROUND(AVG(Annual_Import_Fixed_2023_24), 2)             AS Avg_Annual_Fixed_2023_24,
    ROUND(AVG(Annual_Import_Fixed_2024_25), 2)             AS Avg_Annual_Fixed_2024_25

FROM vw_sepn_cross_year_comparison

GROUP BY Residual_Band_23_24
ORDER BY Residual_Band_23_24 ASC;


-- ============================================================
--  END OF SCRIPT
-- ============================================================
    
