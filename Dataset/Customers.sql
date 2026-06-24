--Create Table Customers
CREATE TABLE Customers
(
    CustomerID INT PRIMARY KEY,
    Gender VARCHAR(20),
    Age INT,
    Region VARCHAR(50),
    TenureMonths INT,
    ContractType VARCHAR(50),
    MonthlyCharges DECIMAL(10,2),
    TotalCharges DECIMAL(10,2),
    Churn VARCHAR(10)
);


--Inserting Automated values from 1 to 3000 into Customers
SET NOCOUNT ON;

DECLARE @i INT = 1;
DECLARE @Gender VARCHAR(20);
DECLARE @Age INT;
DECLARE @Region VARCHAR(50);
DECLARE @TenureMonths INT;
DECLARE @ContractType VARCHAR(50);
DECLARE @MonthlyCharges DECIMAL(10,2);
DECLARE @TotalCharges DECIMAL(10,2);
DECLARE @Churn VARCHAR(10);

WHILE @i <= 3000
BEGIN
    -- 1. Randomize Gender (Roughly 50/50 split)
    SET @Gender = CASE WHEN ABS(CHECKSUM(NEWID())) % 2 = 0 THEN 'Male' ELSE 'Female' END;
    
    -- 2. Randomize Age between 18 and 80
    SET @Age = (ABS(CHECKSUM(NEWID())) % 63) + 18;
    
    -- 3. Randomize Region
    SET @Region = CASE (ABS(CHECKSUM(NEWID())) % 4)
                    WHEN 0 THEN 'North'
                    WHEN 1 THEN 'South'
                    WHEN 2 THEN 'East'
                    ELSE 'West' END;
                    
    -- 4. Randomize Contract Type
    SET @ContractType = CASE (ABS(CHECKSUM(NEWID())) % 3)
                            WHEN 0 THEN 'Monthly'
                            WHEN 1 THEN 'Annual'
                            ELSE 'Two-Year' END;

    -- 5. Randomize Tenure based on Contract Type (Monthly = shorter, Two-Year = longer)
    SET @TenureMonths = CASE @ContractType
                            WHEN 'Monthly' THEN (ABS(CHECKSUM(NEWID())) % 12) + 1
                            WHEN 'Annual' THEN (ABS(CHECKSUM(NEWID())) % 12) + 12
                            ELSE (ABS(CHECKSUM(NEWID())) % 36) + 24 END;

    -- 6. Randomize Monthly Charges between $20.00 and $120.00
    SET @MonthlyCharges = CAST(((ABS(CHECKSUM(NEWID())) % 10000) / 100.0) + 20.00 AS DECIMAL(10,2));
    
    -- 7. Calculate Total Charges logically
    SET @TotalCharges = @TenureMonths * @MonthlyCharges;
    
    -- 8. Predict Churn logically (Higher churn risk for short-tenure, monthly contract customers)
    SET @Churn = CASE 
                    WHEN @ContractType = 'Monthly' AND @TenureMonths < 6 AND (ABS(CHECKSUM(NEWID())) % 10) < 6 THEN 'Yes' -- 60% churn risk
                    WHEN (ABS(CHECKSUM(NEWID())) % 10) < 1 THEN 'Yes' -- 10% baseline risk for others
                    ELSE 'No' END;

    -- Insert into table
    INSERT INTO Customers (CustomerID, Gender, Age, Region, TenureMonths, ContractType, MonthlyCharges, TotalCharges, Churn)
    VALUES (@i, @Gender, @Age, @Region, @TenureMonths, @ContractType, @MonthlyCharges, @TotalCharges, @Churn);

    SET @i = @i + 1;
END;

SET NOCOUNT OFF;
