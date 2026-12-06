show databases;
create database hr_analytics;
use hr_analytics;

SELECT COUNT(*) AS total_records
FROM hr_employees;

SELECT COUNT(DISTINCT Employee_ID) AS unique_employees
FROM hr_employees;

SELECT COUNT(*) AS missing_exit_dates
FROM hr_employees
WHERE Exit_Date IS NULL;

USE hr_analytics;

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT Employee_ID) AS unique_employees,
    COUNT(Exit_Date) AS non_null_exit_dates,
    SUM(Exit_Date IS NULL) AS null_exit_dates,
    SUM(Exit_Date = '0000-00-00') AS zero_dates
FROM hr_employees;

SELECT
    COUNT(*) AS blank_exit_dates
FROM hr_employees
WHERE TRIM(Exit_Date) = '';

SHOW COLUMNS FROM hr_employees
LIKE 'Exit_Date';

SELECT
    COLUMN_NAME,
    DATA_TYPE,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'hr_analytics'
  AND TABLE_NAME = 'hr_employees'
  AND COLUMN_NAME = 'Exit_Date';
  
SHOW INDEX FROM hr_employees;

ALTER TABLE hr_employees
ADD PRIMARY KEY (Employee_ID);

UPDATE hr_employees
SET Exit_Date = NULL
WHERE Employee_ID BETWEEN 10001 AND 20000
AND TRIM(Exit_Date) = '';

SELECT
    COUNT(*) AS total_records,
    SUM(Exit_Date IS NULL) AS null_exit_dates,
    COUNT(Exit_Date) AS valid_exit_dates
FROM hr_employees;

SELECT
    Department,
    COUNT(Employee_ID) AS total_employees,
    ROUND(AVG(Monthly_Salary_INR), 2) AS avg_salary,
    ROUND(AVG(Attrition_Flag) * 100, 2) AS attrition_rate,
    ROUND(AVG(Satisfaction_Score), 2) AS avg_satisfaction

FROM hr_employees

GROUP BY Department

ORDER BY attrition_rate DESC;

SELECT
    Department,
    COUNT(Employee_ID) AS total_employees,
    ROUND(SUM(Monthly_Salary_INR), 2) AS total_monthly_salary,
    ROUND(AVG(Monthly_Salary_INR), 2) AS average_salary

FROM hr_employees

GROUP BY Department

ORDER BY total_monthly_salary DESC;

SELECT
    Job_Level,
    COUNT(Employee_ID) AS total_employees,
    ROUND(AVG(Monthly_Salary_INR), 2) AS average_salary,
    ROUND(AVG(Performance_Rating), 2) AS average_performance,
    ROUND(AVG(Experience_Years), 2) AS average_experience

FROM hr_employees

GROUP BY Job_Level

ORDER BY average_salary DESC;

WITH salary_ranking AS (
    SELECT
        Employee_ID,
        Department,
        Job_Level,
        Monthly_Salary_INR,

        RANK() OVER (
            PARTITION BY Department
            ORDER BY Monthly_Salary_INR DESC
        ) AS salary_rank

    FROM hr_employees
)

SELECT *
FROM salary_ranking
WHERE salary_rank <= 3
ORDER BY Department, salary_rank;
 
USE hr_analytics;

WITH company_avg AS (
    SELECT
        AVG(Monthly_Salary_INR) AS company_avg_salary
    FROM hr_employees
),

department_summary AS (
    SELECT
        Department,
        COUNT(Employee_ID) AS total_employees,
        MIN(Monthly_Salary_INR) AS minimum_salary,
        MAX(Monthly_Salary_INR) AS maximum_salary,
        AVG(Monthly_Salary_INR) AS average_salary
    FROM hr_employees
    GROUP BY Department
)

SELECT
    ds.Department,
    ds.total_employees,
    ROUND(ds.minimum_salary, 2) AS minimum_salary,
    ROUND(ds.maximum_salary, 2) AS maximum_salary,
    ROUND(ds.average_salary, 2) AS department_avg_salary,
    ROUND(ca.company_avg_salary, 2) AS company_avg_salary,

    ROUND(
        ds.average_salary - ca.company_avg_salary,
        2
    ) AS salary_difference,

    CASE
        WHEN ds.average_salary > ca.company_avg_salary
            THEN 'Above Company Average'
        WHEN ds.average_salary < ca.company_avg_salary
            THEN 'Below Company Average'
        ELSE 'Equal to Company Average'
    END AS salary_comparison

FROM department_summary ds
CROSS JOIN company_avg ca
ORDER BY ds.average_salary DESC;

SELECT
    Attrition_Flag,
    COUNT(*) AS employee_count
FROM hr_employees
GROUP BY Attrition_Flag; 

SELECT
    Department,
    Job_Level,

    COUNT(Employee_ID) AS total_employees,

    SUM(
        CASE
            WHEN Attrition_Flag = 1 THEN 1
            ELSE 0
        END
    ) AS employees_left,

    ROUND(
        SUM(CASE WHEN Attrition_Flag = 1 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(Employee_ID),
        2
    ) AS attrition_percentage,

    ROUND(AVG(Satisfaction_Score), 2)
        AS average_satisfaction

FROM hr_employees

GROUP BY
    Department,
    Job_Level

ORDER BY
    attrition_percentage DESC;

SELECT
    Employee_ID,
    Department,
    Job_Level,
    Satisfaction_Score,
    Attendance_Rate_Pct,
    Overtime_Hours_Month,

    CASE
        WHEN Satisfaction_Score <= 2
             AND Attendance_Rate_Pct < 85
             AND Overtime_Hours_Month > 20
        THEN 'High Risk'

        WHEN Satisfaction_Score <= 2
             OR Attendance_Rate_Pct < 85
             OR Overtime_Hours_Month > 20
        THEN 'Medium Risk'

        ELSE 'Low Risk'
    END AS attrition_risk_category

FROM hr_employees
ORDER BY Employee_ID
LIMIT 50;

SELECT
    CASE
        WHEN Attendance_Rate_Pct < 75 THEN 'Below 75%'
        WHEN Attendance_Rate_Pct < 85 THEN '75% - 84%'
        WHEN Attendance_Rate_Pct < 95 THEN '85% - 94%'
        ELSE '95% - 100%'
    END AS attendance_group,

    COUNT(*) AS total_employees,

    SUM(Attrition_Flag = 1) AS employees_left,

    ROUND(
        SUM(Attrition_Flag = 1) * 100.0 / COUNT(*),
        2
    ) AS attrition_rate

FROM hr_employees

WHERE Attendance_Rate_Pct IS NOT NULL

GROUP BY attendance_group

ORDER BY attrition_rate DESC;

SELECT
    CASE
        WHEN Overtime_Hours_Month <= 5 THEN '0-5 Hours'
        WHEN Overtime_Hours_Month <= 10 THEN '6-10 Hours'
        WHEN Overtime_Hours_Month <= 20 THEN '11-20 Hours'
        ELSE 'Above 20 Hours'
    END AS overtime_group,

    COUNT(*) AS total_employees,

    SUM(Attrition_Flag = 1) AS employees_left,

    ROUND(
        AVG(Attrition_Flag) * 100,
        2
    ) AS attrition_rate

FROM hr_employees

GROUP BY overtime_group

ORDER BY attrition_rate DESC;

SELECT
    COUNT(*) AS total_employees,

    SUM(Attrition_Flag = 1) AS employees_left,

    SUM(Attrition_Flag = 0) AS active_employees,

    ROUND(AVG(Attrition_Flag) * 100, 2)
        AS overall_attrition_rate,

    ROUND(AVG(Monthly_Salary_INR), 2)
        AS company_average_salary,

    ROUND(AVG(Performance_Rating), 2)
        AS average_performance,

    ROUND(AVG(Attendance_Rate_Pct), 2)
        AS average_attendance,

    ROUND(AVG(Satisfaction_Score), 2)
        AS average_satisfaction,

    ROUND(AVG(Overtime_Hours_Month), 2)
        AS average_overtime

FROM hr_employees;

SELECT
    Department,

    CASE
        WHEN Satisfaction_Score <= 2
         AND Attendance_Rate_Pct < 85
         AND Overtime_Hours_Month > 20
        THEN 'High Risk'

        WHEN Satisfaction_Score <= 2
          OR Attendance_Rate_Pct < 85
          OR Overtime_Hours_Month > 20
        THEN 'Medium Risk'

        ELSE 'Low Risk'
    END AS risk_category,

    COUNT(*) AS total_employees

FROM hr_employees

GROUP BY
    Department,
    risk_category

ORDER BY
    Department,
    risk_category;
    
SELECT
    COUNT(*) AS total_employees,

    COUNT(DISTINCT Employee_ID) AS unique_employees,

    COUNT(DISTINCT Department) AS total_departments,

    SUM(
        CASE WHEN Attrition_Flag = 1
        THEN 1 ELSE 0 END
    ) AS employees_left,

    SUM(
        CASE WHEN Attrition_Flag = 0
        THEN 1 ELSE 0 END
    ) AS employees_stayed

FROM hr_employees;