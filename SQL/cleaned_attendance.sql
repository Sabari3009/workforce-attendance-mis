CREATE DATABASE workforce_mis_db;
USE workforce_mis_db;

SELECT COUNT(*) AS total_rows FROM cleaned_attendance;
SELECT * FROM cleaned_attendance LIMIT 5;

ALTER TABLE cleaned_attendance
CHANGE COLUMN `ï»¿Emp_ID` `Emp_ID` VARCHAR(20);

DESCRIBE cleaned_attendance;

CREATE TABLE cleaned_attendance_backup AS
SELECT * FROM cleaned_attendance;

SELECT COUNT(*) AS backup_rows FROM cleaned_attendance_backup;


SELECT
    Emp_ID,
    Emp_Name,
    Department,
    Attendance_Date,
    Status,
    Working_Hours,
    Overtime_Hours,
    Late_Login_Status,
    Resigned_Flag
FROM cleaned_attendance;



SELECT 
    Status,
    COUNT(*) AS total_records,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM cleaned_attendance), 1) AS percentage
FROM cleaned_attendance
GROUP BY Status
ORDER BY total_records DESC;

SELECT 
    Department,
    COUNT(*) AS total_shifts,
    ROUND(AVG(Working_Hours), 2) AS avg_working_hrs,
    ROUND(SUM(Overtime_Hours), 2) AS total_overtime_hrs
FROM cleaned_attendance
WHERE Status = 'Present'
GROUP BY Department
ORDER BY total_overtime_hrs DESC;

SELECT 
    Shift,
    COUNT(*) AS present_count,
    SUM(CASE WHEN Late_Login_Status = 'Late' THEN 1 ELSE 0 END) AS late_count,
    ROUND(SUM(CASE WHEN Late_Login_Status = 'Late' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS late_percentage
FROM cleaned_attendance
WHERE Status = 'Present'
GROUP BY Shift
ORDER BY late_percentage DESC;

SELECT 
    Resigned_Flag,
    COUNT(DISTINCT Emp_ID) AS unique_employees,
    ROUND(AVG(Working_Hours), 2) AS avg_working_hrs,
    ROUND(SUM(Overtime_Hours), 2) AS total_overtime_hrs,
    SUM(CASE WHEN Late_Login_Status = 'Late' THEN 1 ELSE 0 END) AS late_instances
FROM cleaned_attendance
WHERE Status = 'Present'
GROUP BY Resigned_Flag;

SELECT 
    Emp_ID,
    Emp_Name,
    Department,
    Location,
    Shift,
    Resigned_Flag,
    COUNT(*) AS days_logged,
    ROUND(SUM(Working_Hours), 2) AS total_working_hrs,
    ROUND(SUM(Overtime_Hours), 2) AS total_overtime_hrs,
    SUM(CASE WHEN Late_Login_Status = 'Late' THEN 1 ELSE 0 END) AS total_late_days
FROM cleaned_attendance
GROUP BY Emp_ID, Emp_Name, Department, Location, Shift, Resigned_Flag
ORDER BY total_overtime_hrs DESC, total_late_days DESC;

CREATE OR REPLACE VIEW vw_department_mis_summary AS
SELECT 
    Department,
    Location,
    COUNT(*) AS total_records,
    SUM(CASE WHEN Status = 'Present' THEN 1 ELSE 0 END) AS present_days,
    SUM(CASE WHEN Status IN ('Absent', 'Leave') THEN 1 ELSE 0 END) AS absence_days,
    ROUND(SUM(Working_Hours), 2) AS total_working_hrs,
    ROUND(SUM(Overtime_Hours), 2) AS total_overtime_hrs,
    SUM(CASE WHEN Late_Login_Status = 'Late' THEN 1 ELSE 0 END) AS late_logins,
    COUNT(DISTINCT CASE WHEN Resigned_Flag = 'Yes' THEN Emp_ID END) AS resigned_employees
FROM cleaned_attendance
GROUP BY Department, Location;

SELECT * FROM vw_department_mis_summary;




