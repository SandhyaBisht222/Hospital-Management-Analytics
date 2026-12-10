-- HOSPITAL MANAGEMENT ANALYTICS
-- Staging table, data loading, and data-quality validation

USE Hospital_Management_Analytics;

CREATE TABLE hospital_raw (
    Appointment_ID VARCHAR(10),
    Patient_ID VARCHAR(10),
    Patient_Name VARCHAR(100),
    Age INT,
    Gender VARCHAR(20),
    City VARCHAR(50),
    Doctor_ID VARCHAR(10),
    Doctor_Name VARCHAR(100),
    Department VARCHAR(100),
    Doctor_Experience_Years INT,
    Appointment_Date DATE,
    Appointment_Status VARCHAR(30),
    Treatment_Cost DECIMAL(12,2),
    Medicine_Cost DECIMAL(12,2),
    Room_Charges DECIMAL(12,2),
    Total_Bill DECIMAL(12,2),
    Payment_Status VARCHAR(30)
);

SELECT COUNT(*) AS Total_Records
FROM hospital_raw;

SELECT *
FROM hospital_raw
LIMIT 5;

SELECT DISTINCT
    Patient_ID,
    Patient_Name,
    Age,
    Gender,
    City
FROM hospital_raw;

INSERT INTO Patients (
    Patient_ID,
    Patient_Name,
    Age,
    Gender,
    City
)
SELECT DISTINCT
    Patient_ID,
    Patient_Name,
    Age,
    Gender,
    City
FROM hospital_raw;

SELECT COUNT(*) AS Total_Patients
FROM Patients;

SELECT *
FROM Patients;

SELECT DISTINCT Department
FROM hospital_raw;
INSERT INTO Departments (Department_Name)
SELECT DISTINCT Department
FROM hospital_raw;

SELECT *
FROM Departments;
SELECT DISTINCT
    r.Doctor_ID,
    r.Doctor_Name,
    d.Department_ID,
    r.Doctor_Experience_Years
FROM hospital_raw r
JOIN Departments d
    ON r.Department = d.Department_Name;
INSERT INTO Doctors (
    Doctor_ID,
    Doctor_Name,
    Department_ID,
    Doctor_Experience_Years
)
SELECT DISTINCT
    r.Doctor_ID,
    r.Doctor_Name,
    d.Department_ID,
    r.Doctor_Experience_Years
FROM hospital_raw r
JOIN Departments d
    ON r.Department = d.Department_Name;
SELECT
    doc.Doctor_ID,
    doc.Doctor_Name,
    dep.Department_Name,
    doc.Doctor_Experience_Years
FROM Doctors doc
JOIN Departments dep
    ON doc.Department_ID = dep.Department_ID;
SELECT DISTINCT
    Appointment_ID,
    Patient_ID,
    Doctor_ID,
    Appointment_Date,
    Appointment_Status
FROM hospital_raw;
INSERT INTO Appointments (
    Appointment_ID,
    Patient_ID,
    Doctor_ID,
    Appointment_Date,
    Appointment_Status
)
SELECT DISTINCT
    Appointment_ID,
    Patient_ID,
    Doctor_ID,
    Appointment_Date,
    Appointment_Status
FROM hospital_raw;
SELECT
    a.Appointment_ID,
    p.Patient_Name,
    d.Doctor_Name,
    a.Appointment_Date,
    a.Appointment_Status
FROM Appointments a
JOIN Patients p
    ON a.Patient_ID = p.Patient_ID
JOIN Doctors d
    ON a.Doctor_ID = d.Doctor_ID;
SELECT
    Appointment_ID,
    Treatment_Cost,
    Medicine_Cost,
    Room_Charges,
    Total_Bill,
    Payment_Status
FROM hospital_raw;
INSERT INTO Billing (
    Appointment_ID,
    Treatment_Cost,
    Medicine_Cost,
    Room_Charges,
    Total_Bill,
    Payment_Status
)
SELECT
    Appointment_ID,
    Treatment_Cost,
    Medicine_Cost,
    Room_Charges,
    Total_Bill,
    Payment_Status
FROM hospital_raw;
SELECT COUNT(*) AS Total_Billing_Records
FROM Billing;

SELECT *
FROM Billing
LIMIT 10;
SELECT 'Patients' AS Table_Name, COUNT(*) AS Total_Records FROM Patients
UNION ALL
SELECT 'Departments', COUNT(*) FROM Departments
UNION ALL
SELECT 'Doctors', COUNT(*) FROM Doctors
UNION ALL
SELECT 'Appointments', COUNT(*) FROM Appointments
UNION ALL
SELECT 'Billing', COUNT(*) FROM Billing;
SELECT * FROM Billing;
