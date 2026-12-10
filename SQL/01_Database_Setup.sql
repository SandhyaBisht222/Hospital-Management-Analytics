-- HOSPITAL MANAGEMENT ANALYTICS
-- Database and normalized table structure

CREATE DATABASE Hospital_Management_Analytics;
USE Hospital_Management_Analytics;
USE Hospital_Management_Analytics;

CREATE TABLE Patients (
    Patient_ID VARCHAR(10) PRIMARY KEY,
    Patient_Name VARCHAR(100),
    Age INT,
    Gender VARCHAR(20),
    City VARCHAR(50)
);

CREATE TABLE Departments (
    Department_ID INT AUTO_INCREMENT PRIMARY KEY,
    Department_Name VARCHAR(100) UNIQUE
);

CREATE TABLE Doctors (
    Doctor_ID VARCHAR(10) PRIMARY KEY,
    Doctor_Name VARCHAR(100),
    Department_ID INT,
    Doctor_Experience_Years INT,
    FOREIGN KEY (Department_ID)
        REFERENCES Departments(Department_ID)
);

CREATE TABLE Appointments (
    Appointment_ID VARCHAR(10) PRIMARY KEY,
    Patient_ID VARCHAR(10),
    Doctor_ID VARCHAR(10),
    Appointment_Date DATE,
    Appointment_Status VARCHAR(30),
    FOREIGN KEY (Patient_ID)
        REFERENCES Patients(Patient_ID),
    FOREIGN KEY (Doctor_ID)
        REFERENCES Doctors(Doctor_ID)
);

CREATE TABLE Billing (
    Appointment_ID VARCHAR(10) PRIMARY KEY,
    Treatment_Cost DECIMAL(12,2),
    Medicine_Cost DECIMAL(12,2),
    Room_Charges DECIMAL(12,2),
    Total_Bill DECIMAL(12,2),
    Payment_Status VARCHAR(30),
    FOREIGN KEY (Appointment_ID)
        REFERENCES Appointments(Appointment_ID)
);
