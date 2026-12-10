-- HOSPITAL MANAGEMENT ANALYTICS
-- BUSINESS ANALYSIS QUERIES
-- Each analysis query is preceded by a comment explaining its business purpose.
-- Run after creating and populating the database.

-- Business purpose: Count appointments handled by each doctor to understand workload distribution.
SELECT
    Doctor_ID,
    COUNT(Appointment_ID) AS Total_Appointments
FROM Appointments
GROUP BY Doctor_ID;

-- Data-quality check: Identify duplicate appointment IDs in the Appointments table.
SELECT
    Appointment_ID,
    COUNT(*) AS Record_Count
FROM Appointments
GROUP BY Appointment_ID
HAVING COUNT(*) > 1;

-- Data-quality check: Find billing records where Total_Bill differs from the sum of treatment, medicine, and room charges.
Select * from Billing
where Total_Bill<>(Treatment_Cost+Medicine_Cost+Room_Charges);
-- Data-quality check: Count appointments that do not have a matching billing record.
SELECT
    COUNT(*) AS Appointments_Without_Billing
FROM Appointments a
LEFT JOIN Billing b
    ON a.Appointment_ID = b.Appointment_ID
WHERE b.Appointment_ID IS NULL;

-- Appointment KPI: Summarise scheduled, cancelled, and completed appointments and calculate the completion ratio.
 Select count(case when Appointment_status='Scheduled' then 1 end) as 'Awaiting Appointments',
 count(case when Appointment_status='Cancelled' then 1 end) as 'Cancelled Appointments',
 count(case when Appointment_status='Completed' then 1 end) as 'Successful Appointments',
 round(100*count(case when Appointment_status='Completed' then 1 end)/nullif(count(Appointment_id),0),2) as Completed_Appointment_Ratio
 from Appointments;
 
-- Department workload: Compare appointment volume across departments, including departments with no appointments.
 select D.Department_id, Department_Name, count(A.appointment_id) as Total_appointments
 from departments D
 left Join Doctors Dr on Dr.department_id=D.Department_id
 left Join Appointments A on A.Doctor_ID=Dr.Doctor_id
  group by D.Department_id, Department_Name;
  
  Select * from Departments;
-- Doctor workload ranking: Rank doctors by total appointments handled, with department context.
 With AppCount as (Select Dr.Doctor_ID, Doctor_Name,Department_Name ,count(A.Appointment_id) as TotalAppointments 
 from Appointments A
 Join Doctors Dr on A.Doctor_id=Dr.Doctor_id
 Join Departments D on D.Department_id=Dr.Department_id
 Group BY Dr.Doctor_ID, Doctor_Name,D.Department_Name)
 
 select *, dense_rank() over (order by TotalAppointments desc) as Ranks
 from AppCount;
 
 Select * from departments;
-- Revenue and collections KPI: Calculate total billed, paid, and pending amounts, transaction counts, and collection percentage.
 select sum(Total_Bill) as Total_Billed_Amount,
 sum(case when Payment_status='Paid' then Total_Bill else 0 end) as Total_Paid_Amount,
 sum(case when Payment_status='Pending' then Total_Bill else 0 end) as Total_Pending_Amount,
 count(case when Payment_status='Paid' then 1 end) as Num_Paid_Appointment,
 count(case when Payment_status='Pending' then 1 end) as Num_Pending_Appointment,
 round(100*
 sum(case when Payment_status='Paid' then Total_Bill else 0 end)/nullif(sum(Total_Bill),0)
 ,2) as Payment_Collection_Percentage
 From billing;
 
 select * from Appointments;
-- Department financial performance: Compare billed, paid, and pending revenue and collection percentage by department.
 select Department_name, sum(Total_Bill) as Total_Billed_Revenue,
 sum(case when Payment_status='Paid' then Total_Bill else 0 end) as Paid_Revenue,
 sum(case when Payment_status='Pending' then Total_Bill else 0 end) as Pending_Revenue
 ,round(100*
 sum(case when Payment_status='Paid' then Total_Bill else 0 end)/nullif(sum(total_bill),0)
 ,2) as Collection_Percentage
 From Billing B
 Join Appointments A on A.Appointment_id= B.Appointment_id
 Join Doctors Dr on Dr.Doctor_id=A.Doctor_id
 Join Departments D on Dr.Department_id=D.Department_id
 Group by department_name;
 
 select * from appointments;
-- Monthly appointment trend: Track appointment volume and status mix by month and calculate monthly completion percentage.
 select date_format(Appointment_date,'%M-%Y') as Month,
 count(Appointment_id) as Total_Appointment,
 count(case when Appointment_Status='Scheduled' then 1 end) As 'Scheduled Appointment',
count(case when Appointment_Status='Completed' then 1 end) As 'Completed Appointment',
count(case when Appointment_Status='Cancelled' then 1 end) As 'Cancelled Appointment',
round(100*
 count(case when Appointment_Status='Completed' then 1 end)/nullif(count(Appointment_id),0)
,2) as Completion_Percentage
From Appointments
group by date_format(Appointment_date,'%M-%Y') ;


select * from billing;
-- Monthly revenue trend: Compare billed, paid, and pending revenue and collection percentage month by month.
select date_format(Appointment_date,'%M-%Y') as Month, 
sum(Total_Bill) as Total_Billed_Revenue, 
sum(case when payment_status='Paid' then Total_Bill else 0 end) as 'Paid_Revenue',
sum(case when payment_status='Pending' then Total_Bill else 0 end) as 'Pending_Revenue',
round(100*
sum(case when payment_status='Paid' then Total_Bill end)/nullif(sum(Total_Bill),0) 
,2) as Collection_Percentage
from Appointments A
Join Billing B on A.Appointment_ID=B.Appointment_ID
group by date_format(Appointment_date,'%M-%Y');

-- Doctor performance: Compare each doctor's appointment volume, billed revenue, paid revenue, pending revenue, and collection percentage.
select Dr.Doctor_id, Dr.Doctor_name, sum(Total_Bill) as Total_Billed_revenue, count(A.Appointment_id) as Total_Appointments,
sum(case when payment_status='Pending' then Total_Bill else 0 end) as Pending_Revenue,
Sum(case when payment_status='Paid' then Total_Bill else 0 end) as Paid_Revenue,
Round(100*
     sum(case when payment_status='Paid' then Total_Bill else 0 end)/nullif(sum(Total_Bill),0) 
,2) as Collection_Percetage
From Doctors Dr 
Join Appointments A on A.Doctor_id=Dr.Doctor_id
Join Billing B on B.Appointment_id=A.Appointment_id
Group by Dr.Doctor_id, Dr.Doctor_name;

-- Patient visit history: Summarise completed visits and each patient's first and most recent completed visit.
select P.Patient_id,P.Patient_name, City,
count(case when Appointment_Status='Completed' then A.Appointment_id end) as Total_Visits,
min(case when Appointment_status ='Completed' then Appointment_date end) as First_Visit_Date, 
max(case when Appointment_status ='Completed' then Appointment_date end) as Last_visit_Date
From Patients P
Left Join Appointments A on A.Patient_Id=P.Patient_id
group by P.Patient_id,P.Patient_name, City
order by Total_Visits desc;
-- Patient segmentation: Group patients by age band and gender and count patients and completed visits in each segment.
SELECT
    CASE
        WHEN P.Age < 18 THEN 'Children'
        WHEN P.Age BETWEEN 18 AND 35 THEN 'Young Adults'
        WHEN P.Age BETWEEN 36 AND 50 THEN 'Middle-aged Adults'
        ELSE 'Senior Adults'
    END AS Age_Group,

    P.Gender,

    COUNT(DISTINCT P.Patient_ID) AS Total_Patients,

    COUNT(CASE
        WHEN A.Appointment_Status = 'Completed'
        THEN A.Appointment_ID
    END) AS Total_Completed_Visits

FROM Patients P
LEFT JOIN Appointments A
    ON A.Patient_ID = P.Patient_ID

GROUP BY Age_Group, P.Gender;

-- Department cancellation analysis: Compare cancelled appointments and cancellation percentage across departments.
select D.Department_name, count(case when appointment_status='Cancelled' then 1 end) as 'Total_Cancelled_Appointent',
count(A.Appointment_id) as Total_Appointment,
round(100*
count(case when appointment_status='Cancelled' then 1 end)/nullif(count(A.Appointment_id),0),2
 ) as Cancellation_Percentage
From Appointments A
Join Doctors DR on Dr.doctor_id=A.doctor_id
join Departments D on D.department_id=Dr.department_id
Group By D.Department_name ORDER BY Cancellation_Percentage DESC;

-- Department operational and financial overview: Combine appointment cancellations with billed, paid, and pending revenue.
Select Department_Name, 
count(case when appointment_status ='Cancelled' then 1 end) as 'Cancelled Appointments',
count(A.Appointment_id) as Total_Appointments,
round(100*
count(case when appointment_status ='Cancelled' then 1 end)/count(A.Appointment_id)
,2) as 'Cancellation_Percentage', sum(Total_Bill) as 'Total_Billed_Revenue',
sum(case when payment_status='Pending' then ToTal_Bill else 0 end) as 'Pending_Revenue',
sum(case when payment_status='Paid' then Total_Bill else 0 end) as 'Paid_Revenue'
from Appointments A
Join Doctors Dr on A.Doctor_id=Dr.Doctor_id
Join Departments D on D.Department_id=Dr.Department_id
Join Billing B on B.appointment_id=A.appointment_id
Group by Department_Name 
ORDER BY Cancellation_Percentage DESC;

-- Department scorecard: Compare appointment outcomes, cancellation rate, billed revenue, collection rate, and average bill value.
select Department_Name, count(A.Appointment_id) as 'Total_Appointment',
count(case when appointment_status='Cancelled' then 1 end) as 'Cancelled Appointments',
count(case when appointment_status='Completed' then 1 end) as 'Completed Appointments',
round(100*
count(case when appointment_status='Cancelled' then 1 end)/nullif(count(A.Appointment_id),0)
,2)as 'Cancellation_Percentage', sum(Total_Bill) as 'Total_Billed_Revenue',
Round(100*
sum(case when payment_status='Paid' then Total_Bill else 0 end)/nullif(sum(Total_Bill),0)
,2) as 'Collection_Percentage', Round(avg(Total_Bill),2) as 'Average_Bill_Value'
from Appointments A
Join Doctors Dr on A.Doctor_id=Dr.Doctor_id
Join Departments D on D.Department_id=Dr.Department_id
Join Billing B on B.appointment_id=A.appointment_id
group by Department_name
Order By Collection_Percentage desc;

-- Department exception flag: Classify departments as 'Needs Attention' when cancellation exceeds 35% and collection is below 50%.
With DeptAnalysis as(select Department_Name,
round(100*
count(case when appointment_status='Cancelled' then 1 end)/nullif(count(A.Appointment_id),0)
,2)as 'Cancellation_Percentage', 
Round(100*
sum(case when payment_status='Paid' then Total_Bill else 0 end)/nullif(sum(Total_Bill),0)
,2) as 'Collection_Percentage'
from Appointments A
Join Doctors Dr on A.Doctor_id=Dr.Doctor_id
Join Departments D on D.Department_id=Dr.Department_id
Join Billing B on B.appointment_id=A.appointment_id
group by Department_name)

select *, 
case 
   when Cancellation_Percentage > 35 and Collection_Percentage<50 then 'Needs Attention'
   else 'Normal' end as Department_Performance_Status
from DeptAnalysis DA
Order By Collection_Percentage desc;

-- Doctor ranking: Rank doctors separately by completed appointment count and total billed revenue.
With DoctorAnalysis as(Select Doctor_name, Department_name, 
count(case when appointment_status='Completed' then 1 end) as 'Completed_Appointments',
sum(Total_Bill) as Total_Billed_Revenue
from Appointments A
Join Doctors Dr on A.Doctor_id=Dr.Doctor_id
Join Departments D on D.Department_id=Dr.Department_id
Join Billing B on B.appointment_id=A.appointment_id
group by Doctor_name, Department_name)

select * , dense_rank() over (order by Completed_Appointments desc) as Doctor_Rank,
dense_rank() over (order by Total_Billed_Revenue desc) as Revenue_Rank
from DoctorAnalysis
order by Doctor_Rank desc;

-- High-value patient analysis: Rank patients by billed revenue from completed appointments and calculate average bill value.
with PatientAnalysis as(select Patient_name, City, 
count(A.Appointment_id) as 'Total_Completed_Vsits',
sum(Total_Bill) as 'Total_Billed_Revenue', 
round(avg(Total_Bill),2) as 'Average_Bill_Value'
from Appointments A
Join Patients P on P.Patient_id=A.Patient_id
Join Billing B on B.Appointment_id=A.appointment_id
where Appointment_status='Completed'
Group by Patient_name, City)

select *, dense_rank() over (order by Total_Billed_Revenue desc) as PatientRank
from PatientAnalysis
Order By PatientRank;

-- Executive department summary: Consolidate doctor count, appointment outcomes, revenue, and collection percentage by department.
Select Department_name, count(distinct Dr.Doctor_id) as 'Total_Doctors',
count(distinct A.Appointment_id) as 'Total_Appointments',
count(distinct case when appointment_status='Completed' then A.Appointment_Id end) as 'Completed_Appointments',
count(distinct case when appointment_status='Cancelled' then A.Appointment_Id end) as 'Cancelled_Appointments',
coalesce(sum(Total_Bill),0) as 'Total_Billed_Revenue', 
sum(case when payment_status='Paid' then Total_Bill else 0 end) as 'Paid_Revenue',
sum(case when payment_status='Pending' then Total_Bill else 0 end) as 'Pending_Revenue',
round(100*
sum(case when payment_status='Paid' then Total_Bill else 0 end)/nullif(sum(Total_Bill),0)
,2) as 'Collection_Percentage'
from  Departments D 
Left Join Doctors Dr on D.Department_id=Dr.Department_id
Left Join Appointments A on Dr.Doctor_id=A.Doctor_id
Left Join Billing B on B.appointment_id=A.appointment_id
group by Department_name
order by Total_Billed_Revenue desc;

-- Top department analysis: Identify the two highest-ranked departments by completed appointment volume.
with AppointmentStats as(select D.department_name, 
count(case when appointment_status='Completed' then 1 end) as Completed_Appoinment
from Appointments A
Join Doctors Dr on Dr.Doctor_id=A.Doctor_id
Join Departments D on D.department_id=Dr.department_id
group by department_name),

Ranks as(select S.department_name, dense_rank() over (order by Completed_Appoinment desc) as Dept_Rnk
from AppointmentStats S)

select *
from AppointmentStats A1
Join Ranks R on R.department_name=A1.department_name
where Dept_Rnk<=2
order by A1.department_name;

-- Second-highest department revenue: Return the department ranked second by total billed revenue using DENSE_RANK.
with CTE as(select Department_name, sum(Total_Bill) as Total_revenue
from Billing B
Join Appointments A on A.Appointment_id=B.Appointment_id
Join Doctors Dr on Dr.Doctor_id=A.Doctor_id
Join Departments D on D.department_id=Dr.department_id
group by department_name),

RNK as(select Department_name, dense_rank() over (order by Total_revenue desc) as DeptRank 
from CTE)
select * 
from CTE C
Join RNK R on R.Department_name=C.Department_name
where DeptRank=2;


-- Second-highest department revenue: Find the department with the second-highest distinct revenue using nested aggregate subqueries.
select Department_name, sum(Total_Bill) as Total_revenue
from Billing B
Join Appointments A on A.Appointment_id=B.Appointment_id
Join Doctors Dr on Dr.Doctor_id=A.Doctor_id
Join Departments D on D.department_id=Dr.department_id
group by department_name
Having Total_revenue = (select max(Total_Revenue)
						from (select Department_name, sum(Total_Bill) as Total_Revenue
                        from Billing B1
Join Appointments A1 on A1.Appointment_id=B1.Appointment_id
Join Doctors Dr1 on Dr1.Doctor_id=A1.Doctor_id
Join Departments D1 on D1.department_id=Dr1.department_id
group by department_name)BD2
where BD2.Total_revenue< (Select max(BD.Total_Revenue)
                          from(select Department_name, sum(Total_Bill) as Total_Revenue
                          from Billing B2
Join Appointments A2 on A2.Appointment_id=B2.Appointment_id
Join Doctors Dr2 on Dr2.Doctor_id=A2.Doctor_id
Join Departments D2 on D2.department_id=Dr2.department_id
group by D2.department_name) BD where BD.department_name=BD2.department_name));

-- Average bill comparison: Identify departments whose average bill value for completed appointments is below the highest department average.
select department_name, avg(Total_Bill) as Average_Bill_Value
from Billing B
Join Appointments A on A.Appointment_id=B.Appointment_id
Join Doctors Dr on Dr.Doctor_id=A.Doctor_id
Join Departments D on D.department_id=Dr.department_id
WHERE A.Appointment_Status = 'Completed'
Group by Department_name
having avg(Total_Bill) < (Select max(H1.average_bill_value) from
             (
                select department_name, avg(Total_Bill) as average_bill_value
                from Billing B1
Join Appointments A1 on A1.Appointment_id=B1.Appointment_id
Join Doctors Dr1 on Dr1.Doctor_id=A1.Doctor_id
Join Departments D1 on D1.department_id=Dr1.department_id
WHERE A1.Appointment_Status = 'Completed'
group by D1.department_name)  H1
);


-- Above-average patient revenue: Find patients whose completed-appointment revenue exceeds the average patient revenue.
select P.Patient_id,P.Patient_name, sum(Total_Bill) as Total_Revenue
from Patients P
Join Appointments A on A.Patient_id=P.Patient_id
Join Billing B on B.Appointment_id=A.Appointment_id
where A.Appointment_status='Completed'
Group by P.Patient_id,P.Patient_name
Having Total_Revenue > (select avg(PA.Revenue) From
        ( select P1.Patient_id,P1.Patient_name, sum(Total_Bill) as Revenue
          from Patients P1
Join Appointments A1 on A1.Patient_id=P1.Patient_id
Join Billing B1 on B1.Appointment_id=A1.Appointment_id
where Appointment_status='Completed'
Group by P1.Patient_id,P1.Patient_name)PA
);

-- Patient follow-up view: Find patients with both a completed appointment and a scheduled appointment, showing latest completed and earliest scheduled dates.
Select P.Patient_id, P.Patient_name, 
max(case when appointment_status= 'Completed' then Appointment_date end) as Last_Completed_Appointment,
min(case when appointment_status= 'Scheduled' then Appointment_date end) as Next_Schedule_Appointment
from Patients P
Join Appointments A on A.patient_id=P.patient_id
Group by P.Patient_id,P.Patient_name
HAVING
    MAX(CASE WHEN A.Appointment_Status = 'Completed'
             THEN A.Appointment_Date END) IS NOT NULL
AND MIN(CASE WHEN A.Appointment_Status = 'Scheduled'
             THEN A.Appointment_Date END) IS NOT NULL;
             
-- March 2026 patient activity: Retrieve patients with a completed appointment in March 2026.
select P.Patient_id,P.Patient_name ,
Case when appointment_status='Completed' then Appointment_date end as Completed_Day              
from Patients P
Join Appointments A on A.patient_id=P.patient_id
Group by P.Patient_id,P.Patient_name, Completed_Day     
HAVING DATE_FORMAT(
    MAX(CASE
        WHEN A.Appointment_Status = 'Completed'
        THEN A.Appointment_Date
    END),
    '%Y-%m'
) = '2026-03';      


select * from departments;
