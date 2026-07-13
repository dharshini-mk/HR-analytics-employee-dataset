SELECT * FROM EMPLOYEED;

CREATE TABLE DimEmployee(
EmployeeID VARCHAR2(10),
EmployeeName VARCHAR2(100),
Age NUMBER,
Gender VARCHAR2(20)
);

CREATE TABLE DimDepartment(no it
DepartmentID NUMBER PRIMARY KEY,
DepartmentName VARCHAR2(100)
);

CREATE TABLE DimJobRole(
JobRoleID NUMBER PRIMARY KEY,
JobRoleName VARCHAR2(100)
);

CREATE TABLE DimDate(
DateID NUMBER PRIMARY KEY,
JoiningDate DATE,
Year NUMBER,
Month NUMBER
);

SELECT COUNT(*) AS TOTAL_EMPLOYEES
FROM EMPLOYEED;

SELECT DEPARTMENT,
       COUNT(*) AS EMPLOYEE_COUNT
FROM EMPLOYEED
GROUP BY DEPARTMENT
ORDER BY EMPLOYEE_COUNT DESC;

SELECT COUNT(*) AS ATTRITION_COUNT
FROM EMPLOYEED
WHERE UPPER(ATTRITION)='YES';

SELECT ROUND(
(COUNT(CASE WHEN UPPER(ATTRITION)='YES' THEN 1 END)
/COUNT(*))*100,2) AS ATTRITION_RATE
FROM EMPLOYEED;

SELECT ROUND(AVG(YEARSATCOMPANY),2) AS AVG_TENURE
FROM EMPLOYEED;

SELECT DEPARTMENT,
       ROUND(AVG(MONTHLYSALARY),2) AS AVG_SALARY
FROM EMPLOYEED
GROUP BY DEPARTMENT
ORDER BY AVG_SALARY DESC;

SELECT EMPLOYEEID,
       EMPLOYEENAME,
       DEPARTMENT,
       MONTHLYSALARY
FROM EMPLOYEED
ORDER BY MONTHLYSALARY DESC
FETCH FIRST 10 ROWS ONLY;

SELECT
CASE
WHEN AGE<25 THEN '18-24'
WHEN AGE<35 THEN '25-34'
WHEN AGE<45 THEN '35-44'
ELSE '45+'
END AS AGE_GROUP,
COUNT(*) AS ATTRITION_COUNT
FROM EMPLOYEED
WHERE UPPER(ATTRITION)='YES'
GROUP BY
CASE
WHEN AGE<25 THEN '18-24'
WHEN AGE<35 THEN '25-34'
WHEN AGE<45 THEN '35-44'
ELSE '45+'
END
ORDER BY AGE_GROUP;

SELECT JOBROLE,
       COUNT(*) AS ATTRITION_COUNT
FROM EMPLOYEED
WHERE UPPER(ATTRITION)='YES'
GROUP BY JOBROLE
ORDER BY ATTRITION_COUNT DESC;

SELECT
DEPARTMENT,
COUNT(*) AS EMPLOYEE_COUNT,
RANK() OVER(ORDER BY COUNT(*) DESC) AS DEPT_RANK
FROM EMPLOYEED
GROUP BY DEPARTMENT;

INSERT INTO DimEmployee (EmployeeID, EmployeeName, Age, Gender)
SELECT EmployeeID,
       EmployeeName,
       Age,
       Gender
FROM EmployeeD;

INSERT INTO DimDepartment (DepartmentID, DepartmentName)
SELECT ROWNUM,
       Department
FROM (
    SELECT DISTINCT Department
    FROM EmployeeD
    ORDER BY Department
);

INSERT INTO DimJobRole (JobRoleID, JobRoleName)
SELECT ROWNUM,
       JobRole
FROM (
    SELECT DISTINCT JobRole
    FROM EmployeeD
    ORDER BY JobRole
);
SELECT * FROM DimJobRole;

INSERT INTO DimDate (DateID, JoiningDate, Year, Month)
SELECT ROWNUM,
       JoiningDate,
       EXTRACT(YEAR FROM JoiningDate),
       EXTRACT(MONTH FROM JoiningDate)
FROM EmployeeD;
SELECT * FROM DimDate;

CREATE TABLE EmployeeFact (
    EmployeeID VARCHAR2(10),
    DepartmentID NUMBER,
    JobRoleID NUMBER,
    DateID NUMBER,
    MonthlySalary NUMBER,
    YearsAtCompany NUMBER,
    JobSatisfaction NUMBER,
    PerformanceRating NUMBER,
    Attrition VARCHAR2(10)
);
INSERT INTO EmployeeFact (
    EmployeeID,
    DepartmentID,
    JobRoleID,
    DateID,
    MonthlySalary,
    YearsAtCompany,
    JobSatisfaction,
    PerformanceRating,
    Attrition
)
SELECT
    e.EmployeeID,
    d.DepartmentID,
    j.JobRoleID,
    dt.DateID,
    e.MonthlySalary,
    e.YearsAtCompany,
    e.JobSatisfaction,
    e.PerformanceRating,
    e.Attrition
FROM EmployeeD e
JOIN DimDepartment d
    ON e.Department = d.DepartmentName
JOIN DimJobRole j
    ON e.JobRole = j.JobRoleName
JOIN DimDate dt
    ON e.JoiningDate = dt.JoiningDate;
    
SELECT COUNT(*) FROM EmployeeFact;
TRUNCATE TABLE DimDate;
TRUNCATE TABLE EmployeeFact;

INSERT INTO DimDate (DateID, JoiningDate, Year, Month)
SELECT ROWNUM,
       JoiningDate,
       EXTRACT(YEAR FROM JoiningDate),
       EXTRACT(MONTH FROM JoiningDate)
FROM (
    SELECT DISTINCT JoiningDate
    FROM EmployeeD
    ORDER BY JoiningDate
);

INSERT INTO EmployeeFact (
    EmployeeID,
    DepartmentID,
    JobRoleID,
    DateID,
    MonthlySalary,
    YearsAtCompany,
    JobSatisfaction,
    PerformanceRating,
    Attrition
)
SELECT
    e.EmployeeID,
    d.DepartmentID,
    j.JobRoleID,
    dt.DateID,
    e.MonthlySalary,
    e.YearsAtCompany,
    e.JobSatisfaction,
    e.PerformanceRating,
    e.Attrition
FROM EmployeeD e
JOIN DimDepartment d
    ON e.Department = d.DepartmentName
JOIN DimJobRole j
    ON e.JobRole = j.JobRoleName
JOIN DimDate dt
    ON e.JoiningDate = dt.JoiningDate;
    
SELECT COUNT(*) FROM EmployeeFact;

SELECT COUNT(*) AS Total_Employees
FROM EmployeeFact;

SELECT d.DepartmentName,
       COUNT(*) AS Employee_Count
FROM EmployeeFact f
JOIN DimDepartment d
ON f.DepartmentID = d.DepartmentID
GROUP BY d.DepartmentName
ORDER BY Employee_Count DESC;

SELECT COUNT(*) AS Attrition_Count
FROM EmployeeFact
WHERE Attrition='Yes';

SELECT ROUND(
COUNT(CASE WHEN Attrition='Yes' THEN 1 END)
*100/COUNT(*),2) AS Attrition_Rate
FROM EmployeeFact;

SELECT ROUND(AVG(YearsAtCompany),2) AS Avg_Tenure
FROM EmployeeFact;

SELECT d.DepartmentName,
       ROUND(AVG(f.MonthlySalary),2) AS Avg_Salary
FROM EmployeeFact f
JOIN DimDepartment d
ON f.DepartmentID=d.DepartmentID
GROUP BY d.DepartmentName
ORDER BY Avg_Salary DESC;

SELECT e.EmployeeName,
       f.MonthlySalary
FROM EmployeeFact f
JOIN DimEmployee e
ON f.EmployeeID=e.EmployeeID
ORDER BY f.MonthlySalary DESC
FETCH FIRST 10 ROWS ONLY;

SELECT
CASE
WHEN e.Age<25 THEN '18-24'
WHEN e.Age<35 THEN '25-34'
WHEN e.Age<45 THEN '35-44'
ELSE '45+'
END Age_Group,
COUNT(*) Attrition_Count
FROM EmployeeFact f
JOIN DimEmployee e
ON f.EmployeeID=e.EmployeeID
WHERE f.Attrition='Yes'
GROUP BY
CASE
WHEN e.Age<25 THEN '18-24'
WHEN e.Age<35 THEN '25-34'
WHEN e.Age<45 THEN '35-44'
ELSE '45+'
END;

SELECT j.JobRoleName,
       COUNT(*) Attrition_Count
FROM EmployeeFact f
JOIN DimJobRole j
ON f.JobRoleID=j.JobRoleID
WHERE f.Attrition='Yes'
GROUP BY j.JobRoleName;

SELECT d.DepartmentName,
       COUNT(*) Employee_Count,
       RANK() OVER(ORDER BY COUNT(*) DESC) Department_Rank
FROM EmployeeFact f
JOIN DimDepartment d
ON f.DepartmentID=d.DepartmentID
GROUP BY d.DepartmentName;



