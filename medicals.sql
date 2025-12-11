select * from patients
select * from medicals.patients;
#Healthcare SQL Mini Project Questions
#1. List all patients who live in Seattle.

select patient_id, concat(first_name, ' ',last_name) as full_name,
city from patients where city = 'Seattle';

#2. Find all medications where the dosage is greater than 50mg.
select * from medications where dosage > 50;
#3. Get all completed appointments in February 2025.

select * from appointments where status = 'Completed' and 
appointment_date between '2025-02-01' and '2025-02-29';

#4. Show each doctor and how many appointments they completed.

select d.doctor_name,  count(a.appointment_id) as completed_appointments
from doctors d join appointments a on d.doctor_id = a.doctor_id
where a.status = 'Completed' 
group by d.doctor_name
order by completed_appointments desc;

#5. Find the most common diagnosis in the database.

select  diagnosis_code,count(*) as diagnosis_count from diagnoses 
group by diagnosis_code
order by diagnosis_count desc
limit 1;

#6. List the total billing amount per patient.

select p.patient_id,sum(b.amount) as total_billing_amount
from patients p join appointments a 
on p.patient_id = a.patient_id
join billing b
on b.appointment_id = a.appointment_id
group by p.patient_id
order by total_billing_amount desc 

#7. Which clinic location has the highest number of appointments?

select d.clinic_location,count(a.appointment_id) as high_appointments
from doctors d join 
appointments a on
d.doctor_id = a .doctor_id
group by d.clinic_location
order by high_appointments desc
limit 1;

#8. Identify patients who have more than one diagnosis in 2025.
select p.patient_id, count(d.diagnosis_code) as diagnosis_count
 from patients p
join appointments a  on p.patient_id = a.patient_id
join diagnoses d on 
d.appointment_id = a.appointment_id
where year(appointment_date) = 2024
group by patient_id
having diagnosis_count > 1;


#9. Rank doctors by total revenue generated.
select d.doctor_id , sum(b.amount) as total_revenue,
rank() over (order by sum(b.amount) desc ) as revenue_rank
from doctors d 
join appointments a
on d.doctor_id = a.doctor_id
join billing b
on b.appointment_id = a.appointment_id
group by d.doctor_id;


#10. For each patient, show their most recent appointment.
select p.patient_id, max(a.appointment_date) as recent_appointment
from patients p join appointments a on
p.patient_id = a.patient_id
group by p.patient_id;


#11. Identify patients whose insurance covered less than 70% of their bill.
select p.patient_id,b.amount as insurance_less  from patients p join
appointments a on p.patient_id = a .patient_id
join billing b on b.appointment_id = a.appointment_id
where insurance_covered < 0.7 * amount;
 
#12. Identify all diabetic patients and list their last medication renewal date.
select p.patient_id, max(m.end_date) as last_renewal_date 
from patients p  join
medications m
on p.patient_id = m.patient_id
join appointments a on
p.patient_id = a.patient_id
join diagnoses d on
d.appointment_id = a.appointment_id
where d.diagnosis_code in ('E08','E09','E10','E11','E12','E13')
group by p.patient_id


# 13. Which doctor has the lowest no‐show rate?
select doctor_id,
       COUNT(CASE WHEN status = 'No-show' THEN 1 END) * 1.0
         / COUNT(*) AS no_show_rate
FROM appointments
GROUP BY doctor_id
ORDER BY no_show_rate ASC
LIMIT 1;

#14. Which age group has the highest incidence of hypertension (I10)?
SELECT CASE
        WHEN TIMESTAMPDIFF(YEAR, p.date_of_birth, CURDATE()) < 30 THEN 'Under 30'
        WHEN TIMESTAMPDIFF(YEAR, p.date_of_birth, CURDATE()) BETWEEN 30 AND 50 THEN '30-50'
        WHEN TIMESTAMPDIFF(YEAR, p.date_of_birth, CURDATE()) BETWEEN 51 AND 70 THEN '51-70'
        ELSE '70+'
    END AS age_group,
    COUNT(*) AS hypertension_cases
FROM patients p
JOIN appointments a ON p.patient_id = a.patient_id
join diagnoses d on d.appointment_id = a.appointment_id
WHERE d.diagnosis_code = 'I10'
GROUP BY age_group
ORDER BY hypertension_cases DESC
LIMIT 1;


#15. Which insurance provider covers the highest average amount?
SELECT p.insurance_provider,
      round( AVG(b.insurance_covered),2) AS avg_coverage
FROM Patients p
JOIN Appointments a ON p.patient_id = a.patient_id
join billing b on b.appointment_id = a.appointment_id
GROUP BY p.insurance_provider
ORDER BY avg_coverage DESC
LIMIT 1;


#16. Determine peak days of the week for appointments.
SELECT DAYNAME(appointment_date) AS day_of_week,
       COUNT(*) AS appointment_count
FROM appointments
GROUP BY DAYNAME(appointment_date)
ORDER BY appointment_count DESC;

# 17. From this data set, write out 3 other queries based
# on what was taught in class but the
# queries should not be part of what has been asked already.

# a. Medication duration per patient (in days)
SELECT 
    patient_id,
    medication_name,
    TIMESTAMPDIFF(DAY, start_date, end_date) AS medication_duration_days
FROM medications
ORDER BY medication_duration_days DESC;

#  b. Count of repeat patients per clinic
SELECT 
    d.clinic_location,
    COUNT(DISTINCT a.patient_id) AS repeat_patients
FROM doctors d join appointments a
on d.doctor_id = a.doctor_id
GROUP BY d.clinic_location
HAVING COUNT(a.patient_id) > 1;

# c. calculate monthly revenue trend
SELECT 
    DATE_FORMAT(a.appointment_date, '%Y-%m') AS month,
    SUM(b.amount) AS monthly_revenue
FROM appointments a join billing b
on a.appointment_id = b.appointment_id
GROUP BY month
ORDER BY month;