USE HR_Analytics;

-- 1. Explore raw data
SELECT TOP 10 *
FROM Employee_Raw;

SELECT COUNT(*) AS total_rows
FROM Employee_Raw;

SELECT
    ORDINAL_POSITION AS pos,
    COLUMN_NAME      AS column_name,
    DATA_TYPE        AS data_type,
    CHARACTER_MAXIMUM_LENGTH AS max_len
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dbo'
  AND TABLE_NAME   = 'Employee_Raw'
ORDER BY ORDINAL_POSITION;

-- 2. Check duplicates
SELECT COUNT(*)                    AS total_rows,
       COUNT(DISTINCT Employee_ID) AS unique_ids
FROM dbo.Employee_Raw;

SELECT Employee_ID, COUNT(*) AS cnt
FROM dbo.Employee_Raw
GROUP BY Employee_ID
HAVING COUNT(*) > 1;

SELECT COUNT(*) AS distinct_rows
FROM (SELECT DISTINCT * FROM dbo.Employee_Raw) AS t;

SELECT Employee_ID, FirstName,
       ROW_NUMBER() OVER (PARTITION BY Employee_ID ORDER BY (SELECT NULL)) AS rn
FROM dbo.Employee_Raw
WHERE Employee_ID = 3427;

WITH numbered AS (
    SELECT ROW_NUMBER() OVER (PARTITION BY Employee_ID ORDER BY (SELECT NULL)) AS rn
    FROM dbo.Employee_Raw
)
SELECT COUNT(*) AS rows_to_delete
FROM numbered
WHERE rn > 1;

-- 3. Create clean table and remove duplicates
SELECT *
INTO dbo.Employee_Clean
FROM dbo.Employee_Raw;

WITH numbered AS (
    SELECT ROW_NUMBER() OVER (PARTITION BY Employee_ID ORDER BY (SELECT NULL)) AS rn
    FROM dbo.Employee_Clean
)
DELETE FROM numbered
WHERE rn > 1;

SELECT COUNT(*) AS total_rows, COUNT(DISTINCT Employee_ID) AS unique_ids
FROM dbo.Employee_Clean;

-- 4. Cleaning NULL / Unk
SELECT COUNT(*) AS total_rows,
       COUNT(*) - COUNT(ExitDate) AS null_exit,
       COUNT(*) - COUNT(TerminationDescription) AS null_desc
FROM dbo.Employee_Clean;

SELECT TerminationType, COUNT(*) AS cnt
FROM dbo.Employee_Clean
GROUP BY TerminationType;

UPDATE dbo.Employee_Clean
SET TerminationType = NULL
WHERE TerminationType = 'Unk';

SELECT TerminationType, COUNT(*) AS cnt
FROM dbo.Employee_Clean
GROUP BY TerminationType;

-- 5. Standardize text
SELECT DISTINCT DepartmentType, DATALENGTH(DepartmentType) AS size
FROM dbo.Employee_Clean;

UPDATE dbo.Employee_Clean
SET DepartmentType = TRIM(DepartmentType),
    Title          = TRIM(Title);

SELECT DISTINCT JobFunctionDescription
FROM dbo.Employee_Clean
ORDER BY JobFunctionDescription;

UPDATE dbo.Employee_Clean
SET JobFunctionDescription = UPPER(JobFunctionDescription)
WHERE JobFunctionDescription IN ('Ceo','Cio','Cfo','Vp','Evp','Svp','Cpo');

UPDATE dbo.Employee_Clean
SET Division = UPPER(Division)
WHERE Division IN ('Catv','Isp');

SELECT DISTINCT JobFunctionDescription
FROM dbo.Employee_Clean
ORDER BY JobFunctionDescription;

-- 6. Status conflict: flag, then clean
SELECT COUNT(*) AS active_with_exit
FROM dbo.Employee_Clean
WHERE EmployeeStatus = 'Active' AND ExitDate IS NOT NULL;

ALTER TABLE dbo.Employee_Clean ADD StatusConflict BIT;

UPDATE dbo.Employee_Clean
SET StatusConflict = CASE
        WHEN EmployeeStatus = 'Active' AND ExitDate IS NOT NULL THEN 1
        ELSE 0
    END;

SELECT StatusConflict, COUNT(*) AS cnt
FROM dbo.Employee_Clean
GROUP BY StatusConflict;

UPDATE dbo.Employee_Clean
SET ExitDate = NULL,
    TerminationType = NULL,
    TerminationDescription = NULL
WHERE EmployeeStatus NOT IN ('Voluntarily Terminated', 'Terminated for Cause');

SELECT COUNT(ExitDate) AS exit_dates FROM dbo.Employee_Clean;

SELECT COUNT(*) AS still_conflict
FROM dbo.Employee_Clean
WHERE EmployeeStatus = 'Active' AND ExitDate IS NOT NULL;

-- Re-check the flag after cleaning
UPDATE dbo.Employee_Clean
SET StatusConflict = CASE
        WHEN EmployeeStatus = 'Active' AND ExitDate IS NOT NULL THEN 1
        ELSE 0
    END;

-- 7. Fix data type
ALTER TABLE dbo.Employee_Clean
ALTER COLUMN Training_Cost DECIMAL(10,2);

SELECT TOP 5 Training_Cost FROM dbo.Employee_Clean;

SELECT * FROM dbo.Employee_Clean;
