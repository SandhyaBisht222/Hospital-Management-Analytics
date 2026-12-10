# Hospital Management Analytics

An end-to-end analytics portfolio project using **MySQL** and **Power BI** to explore hospital appointments, doctor and department performance, and billing and revenue.

> **Project data:** This project uses a small, synthetic/sample dataset for demonstration and portfolio purposes. It is not production hospital data and should not be used to make clinical or operational decisions.

## Project objectives

- Structure raw hospital appointment data into a relational MySQL database.
- Validate data quality and key relationships across patients, doctors, departments, appointments, and billing.
- Answer operational and financial business questions using SQL.
- Present key performance indicators and trends in an interactive Power BI dashboard.

## Tools

- MySQL
- Power BI
- SQL (joins, aggregations, conditional aggregation, subqueries, CTEs, window functions)
- Power Query / data modelling

## Repository structure

```text
Hospital-Management-Analytics/
├── SQL/
│   ├── 01_Database_Setup.sql
│   ├── 02_Data_Loading_and_Validation.sql
│   └── 03_Business_Analysis.sql
├── PowerBI/
│   └── Hospital_Analytical_Dashboard.pbix
├── Screenshots/
│   ├── 01_Executive_Overview.png
│   ├── 02_Appointment_Analysis.png
│   ├── 03_Doctor_Department_Performance.png
│   └── 04_Revenue_Billing_Analysis.png
├── Dataset/
└── README.md
```

## Database design

The reporting database contains five normalized tables:

| Table | Purpose |
|---|---|
| `Patients` | Patient demographic and location details |
| `Departments` | Hospital department reference data |
| `Doctors` | Doctor details and department assignment |
| `Appointments` | Appointment dates, patient/doctor links, and status |
| `Billing` | Treatment, medicine, room charges, total bill, and payment status |

The `hospital_raw` table is used as a staging table for importing and transforming the source dataset.

### Relationships

- `Patients` 1-to-many `Appointments`
- `Doctors` 1-to-many `Appointments`
- `Departments` 1-to-many `Doctors` conceptually; the sample dataset currently has one doctor per department
- `Appointments` 1-to-1 `Billing` in this dataset

## SQL analysis

The SQL scripts answer operational and financial business questions. Each query in `03_Business_Analysis.sql` is preceded by a comment explaining its business purpose:

- Database and table creation with primary and foreign keys
- Staging and loading distinct patient, department, doctor, appointment, and billing records
- Data validation, including duplicate appointment checks, billing arithmetic checks, and appointments without billing
- Appointment status and completion analysis
- Appointment volume by department, doctor, and month
- Revenue, paid revenue, pending revenue, and collection percentage
- Department and doctor performance comparisons
- Patient visit patterns and patient revenue analysis
- Cancellation analysis and department performance classification
- Ranking and comparative analysis using CTEs, subqueries, and window functions

## Power BI dashboard

The Power BI report contains four pages:

### 1. Executive Overview

Provides a high-level view of patient volume, completed appointments, billed revenue, pending revenue, appointment trends, status distribution, and department performance.

![Executive Overview](Screenshots/01_Executive_Overview.png)

### 2. Appointment Analysis

Explores appointment volume by month, appointment status, department, and doctor. Slicers support filtering by date, doctor, department, and appointment status.

![Appointment Analysis](Screenshots/02_Appointment_Analysis.png)

### 3. Doctor & Department Performance

Compares doctor workload, department revenue, doctor appointment status, and department collection performance.

![Doctor and Department Performance](Screenshots/03_Doctor_Department_Performance.png)

### 4. Revenue & Billing Analysis

Tracks billed, paid, and pending revenue, collection rate, average bill value, monthly revenue, department-level payment status, and the top five patients by revenue.

![Revenue and Billing Analysis](Screenshots/04_Revenue_Billing_Analysis.png)

## Selected dashboard metrics

The report currently displays the following sample-data metrics:

| KPI | Displayed value |
|---|---:|
| Total patients | 8 |
| Total appointments | 200 |
| Completed appointments | 67 |
| Total billed revenue | ₹4.36M |
| Paid revenue | ₹2.08M |
| Pending revenue | ₹2.28M |
| Collection rate | 47.78% |
| Average bill value | ₹21.80K |
| Doctors | 4 |
| Average doctor experience | 10.75 years |

These values describe the included sample dataset and the current report view. They are not industry benchmarks.

## Business questions explored

1. How are appointments distributed across scheduled, completed, and cancelled statuses?
2. Which departments and doctors handle the highest appointment volumes?
3. How do appointment volumes and billed revenue change month over month?
4. What proportion of billed revenue has been collected?
5. Which departments have comparatively higher cancellation rates or lower collection performance?
6. Which patients contribute the highest billed revenue in the sample?

## Key observations

- The dataset contains 200 appointments across four departments and four doctors.
- There are 67 completed appointments, 74 cancelled appointments, and 59 scheduled appointments.
- Billed revenue is approximately ₹4.36M, of which approximately ₹2.08M is paid and ₹2.28M is pending.
- The displayed collection rate is 47.78%.
- April 2026 contains only three appointment records in the sample, so its apparent monthly decline should not be interpreted as a reliable trend.

## Recommendations illustrated by the analysis

- Review cancellation patterns by department to identify where appointment reminders, rescheduling workflows, or capacity planning may need attention.
- Monitor pending revenue and collection rate regularly, and investigate departments with comparatively lower collection performance.
- Use doctor workload and department appointment volume to support capacity planning.
- Validate monthly trends against a longer and more representative reporting period before making operational decisions.

## How to use

1. Run `SQL/01_Database_Setup.sql` in MySQL to create the database and normalized tables.
2. Run `SQL/02_Data_Loading_and_Validation.sql` after placing/importing the source data into the staging table. The source dataset itself is not included in this repository at present.
3. Run the relevant queries in `SQL/03_Business_Analysis.sql`.
4. Open the `.pbix` file in Power BI Desktop. The report was developed against the local MySQL database; update the data-source connection if your MySQL server or database location differs.

## Notes and limitations

- The source data is a small sample dataset with only eight patients, four doctors, four departments, and 200 appointments.
- April 2026 is only partially represented in the dataset.
- Department-to-doctor cardinality appears one-to-one in this sample because each department has one doctor; a real hospital may have multiple doctors per department.
- The SQL loading script expects the `hospital_raw` staging table to be populated with the source rows before the insert steps are run.
- The PBIX file may require its MySQL connection to be configured on another machine.

## Skills demonstrated

SQL data modelling · Data cleaning and validation · Relational joins · KPI development · Business analysis · Revenue analysis · Operational reporting · Power BI dashboards · Data storytelling
