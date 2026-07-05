CREATE DATABASE Medical_Data_Hub;
USE Medical_Data_Hub;

CREATE TABLE patients (
    patient_id INT PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    gender CHAR(1),
    birth_date DATE,
    city VARCHAR(50),
    province_id VARCHAR(10),
    allergies VARCHAR(100),
    height DECIMAL(5,2),
    weight DECIMAL(5,2)
);

select * from patients;

CREATE TABLE doctors (
    doctor_id INT PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    specialty VARCHAR(100)
);

CREATE TABLE province_names (
    province_id VARCHAR(10),
    province_name VARCHAR(100)
);


CREATE TABLE admissions (
    admission_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT,
    doctor_id INT,
    admission_date DATE,
    discharge_date DATE,
    diagnosis VARCHAR(255)
);

alter table admissions
rename column doctor_id to attending_doctor_id;

select * from doctors;
select * from patients;
select * from admissions;
select * from province_names;

# 1.	Show first name, last name, and gender of patients whose gender is 'M' .?

select first_name, last_name , gender from patients
where gender = 'M';

# 2.	Show first name and last name of patients who do not have allergies.?
select first_name, last_name from patients
where allergies is Null;

# 3.	Show first name of patients that start with the letter 'C'?
select first_name from patients
where first_name like 'C%' ;

# 4.	Show first name and last name of patients that weight within the range of 100 to 120 (inclusive).?
select first_name, last_name from patients
where weight between 100 and 120;

# 5.	Update the patients table for the allergies column. If the patient's allergies is null then replace it with 'NKA'.?
update patients
set allergies = 'NKA' where allergies is NULL;
 
set sql_safe_updates = 0;

# 6.	Show first name and last name concatenated into one column to show their full name.?
select concat(first_name,' ',last_name) as full_name from patients;

-- 7.	Show first name, last name, and the full province name of each patient. 
select first_name, last_name ,province_name as full_province_name from patients p 
join province_names pn 
on pn.province_id = p.province_id ;


-- 8.	Show how many patients have a birth_date with 2010 as the birth year.
select count(patient_id) as patient_count from patients
where year(birth_date) = 2010;

-- 9.	Show the first_name, last_name, and height of the patient with the greatest height.
select first_name, last_name , height from patients
order by height desc
limit 1 ;

-- 10.	Show all columns for patients who have one of the following patient_ids:
-- 1,45,534,879,1000
select * from patients where patient_id in (1,45,534,879,1000);

-- 11.	Show the total number of admissions
select count(*) as total_admissions 
from admissions;

-- 12.	Show all the columns from admissions where the patient was admitted and discharged on the same day.
select * from admissions
where admission_date = discharge_date;

-- 13.	Show the total number of admissions for patient_id 579.
select count(admission_id) as total_admiisions from admissions
where patient_id = 579;

-- 14.	Based on the cities that our patients live in, show unique cities that are in province_id 'NS'?
select distinct city from patients
where province_id = 'NS';

-- 15.	Write a query to find the first_name, last name and birth date of patients who have height more than 160 and weight more than 70
select first_name, last_name, birth_date from patients
where height >160 and weight > 70 ;

-- 16.	Show unique birth years from patients and order them by ascending.
select distinct year(birth_date) as unique_birth_year 
from patients
order by unique_birth_year asc;

-- 17.	Show unique first names from the patients table which only occurs once in the list.
-- ▪	For example, if two or more people are named 'John' in the first_name column then don't include their name in the output list.
--    If only 1 person is named 'Leo' then include them in the output. Tip: HAVING clause was added to SQL because the WHERE keyword cannot be used with aggregate functions.
select first_name from patients
group bY first_name
having count(first_name)= 1;


-- 18.	Write a query to find patients who have been admitted more than once. Show:
select patient_id, count(*) as total_admissions from admissions
group by patient_id
having total_admissions > 1;

-- 19.	Find the most frequent diagnosis in the admissions table and how many times it appears.
select diagnosis, count(*) as No_of_diagnosis from admissions
group by diagnosis
order by count(*) desc
limit 1 ;

-- 20.	List all doctors who have never attended any patient.
select  doctor_id, first_name, last_name  from doctors 
where doctor_id not in (select attending_doctor_id from admissions
where attending_doctor_id is not null);

-- 21.	Calculate the average hospital stay (in days) for all admissions.
select avg(datediff(discharge_date, admission_date)) as avg_stay from admissions;

-- 22.	Show the number of patients in each province.
select province_id,count(*) as total_patients
from province_names 
group by province_id;

-- 23.	Find the top 3 doctors who handled the most admissions. Show:
-- 	•  doctor full name 
-- 	•  number of admission
select concat(first_name,' ',last_name) as full_name ,count(admission_id) as total_admissions from doctors d
join admissions a on a.attending_doctor_id = d.doctor_id
group by full_name
order by total_admissions desc
limit 3;

-- List all patients who have never been admitted.
select patient_id from admissions
where admission_id is null;

-- 24.	Find the admission record with the longest stay. Show:
-- 	•  patient_id 
-- 	•  admission & discharge dates 
-- 	•  total stay duration
select patient_id,admission_date,discharge_date,
datediff(discharge_date,admission_date) as longest_stay
from admissions
order by longest_stay desc
limit 1;

-- 25.	Count how many doctors belong to each specialty.
select specialty,count(*) as doc_count from doctors
group by specialty
order by doc_count desc;

-- 26.	Show how many admissions occurred each year.
select year(admission_date) as admission_year,count(*) as total_admissions
from admissions 
group by admission_year;

-- 27.	List patients whose height is above the average height of all patients.
select * from patients
where height > (select avg(height) from patients)
order by height; 

-- 28.	Find patients who were admitted again within 30 days of a previous discharge.
select patient_id from 
(select patient_id,admission_date,lag(discharge_date) over(partition by patient_id order by admission_date) as prev_discharge
from admissions) as sub_query
where datediff(admission_date,prev_discharge) <= 30 ;

USE Medical_Data_Hub;

-- 1. Show patient_id and first_name from patients where their first_name starts and ends with 's' and is at least 6 characters long.
select patient_id,first_name from patients 
where (first_name like 's%' and first_name like '%s') and
char_length(first_name) >= 6;

-- 2. Show patient_id, first_name, last_name from patients whose diagnosis is 'Dementia'. Primary diagnosis is stored in the admissions table.
select p.patient_id,first_name,last_name from patients p
join admissions a on a.patient_id=p.patient_id
where diagnosis='Dementia';

-- 3. Display every patient's first_name. Order the list by the length of each name and then by alphabetically.
select first_name from patients
order by char_length(first_name), first_name;

-- 4. Show the total number of male patients and the total number of female patients in the patients table. Display the two results in the same row.
select 
sum(case when gender='M' then 1 else 0 end )as Male_patients,
sum( case when gender='F' then 1 else 0 end) as Female_patients
from patients;

-- 6. Show patient_id, diagnosis from admissions. Find patients admitted multiple times for the same diagnosis.
select patient_id,diagnosis,count(*) as total_admissions from admissions 
group by patient_id,diagnosis
having total_admissions > 1;

-- 7. Show the city and the total number of patients in the city. Order from most to least patients and then by city name ascending.
select city,count(*) as total_patients from patients
group by city
order by total_patients desc , city ;

-- 8. Show first name, last name and role of every person that is either patient or doctor. The roles are either 'Patient' or'Doctor';
select first_name,last_name,'patient' as role from patients 
union
select first_name,last_name,'Doctor' as role from doctors; 

-- 9. Show all allergies ordered by popularity. Remove NULL values from the query.
select allergies,count(*) as popularity from patients
where allergies is not null
group by allergies
order by popularity desc;

-- 10. Show all patient's first_name, last_name, and birth_date who were born in the 1970s decade. Sort the list starting from the earliest birth_date.
select first_name,last_name,birth_date from patients
where birth_date between '1970-01-01' and '1979-12-31'
order by birth_date ;

-- 11. We want to display each patient's full name in a single column.
-- Their last_name in all upper letters must appear first, then first_name in all lower case letters.
-- Separate the last_name and first_name with a comma.
-- Order the list by the first_name in descending order EX: SMITH,jane
select concat(upper(last_name),',',lower(first_name)) as full_name 
from patients
order by first_name desc;

-- 12. Show the province_id(s), sum of height; where the total sum of its patient's height is greater than or equal to 7,000.
select province_id,sum(height) total_sum from patients
group by province_id
having sum(height) >= 7000;

-- 13. Show the difference between the largest weight and smallest weight for patients with the last name 'Maroni'
select max(weight) - min(weight) as weight_difference
from patients
where last_name = 'Maroni';

-- 14. Show all of the days of the month (1-31) and how many admission_dates occurred on that day. 
-- Sort by the day with most admissions to least admissions.
select day(admission_date) as day_of_the_month,count(*) as total_admissions
from admissions
group by day_of_the_month
order by total_admissions desc;


-- 15. Show all of the patients grouped into weight groups. Show the total number of patients in each weight group. Order the list by the weightgroup descending.
 -- e.g. if they weigh 100 to 109 they are placed in the 100 weight group, 110-119 = 110 weight group, etc.
select floor(weight/10)*10 as weight_group,weight, count(*) as total_patients
 from patients
group by floor(weight/10)*10,weight
order by weight_group desc;

-- 16. Show patient_id, weight, height, isObese from the patients table. Display isObese as a boolean 0 or 1. 
-- Obese is defined as weight(kg)/(height(m).Weight is in units kg. Height is in units cm.
select patient_id,weight,height,
case
    when weight/power((height/100),2) > 30 then 1 else 0
    end as isObese
    from patients;

-- 17. Show patient_id, first_name, last_name, and attending doctor's specialty.
-- Show only the patients who has a diagnosis as 'Epilepsy' and the doctor's
-- first name is 'Lisa'. Check patients, admissions, and doctors tables for required information.
select p.patient_id,p.first_name,p.last_name,specialty 
from patients p
join admissions a on p.patient_id=a.patient_id
join doctors d on d.doctor_id=a.attending_doctor_id
where diagnosis='Epilepsy'and d.first_name='Lisa';

-- 18. All patients who have gone through admissions, can see their medical documents on our site. Those patients are given a temporary passwordnafter their first admission. 
-- Show the patient_id and temp_password.The password must be the following, in order:
-- - patient_id
-- - the numerical length of patient's last_name
-- - year of patient's birth_date
select patient_id,concat(patient_id,length(last_name),year(birth_date))
as temp_password from patients;








