-- urutan penulisan : select, from, join, where, group by, having, order by, limit
-- join : menggabungkan 2 atau lebih table untuk mendapatkan sebuah informasi
-- inner join : proses menghubungkan tabel dengan irisan sempurna 
-- artinya, item yang termuat di tabel" yang dijoinkan
-- case : tunjukkan data first_name, last_name dan department_name dari semua karyawan
-- step 1 : harus tau dulu tabel apa yang mau dijoinkan (tabel employee dan department)
-- step 2 : cari kolom apa yang ada di kedua tabel (kolom department_id)
select first_name, last_name, department_name
from learningdqlab.live_session.employees as e
inner join learningdqlab.live_session.departments as d on e.department_id = d.department_id
where first_name like 'A%';

-- left join : (bayangin irisan himpunan ci) semua informasi yang termuat di tabel sebelah kiri akan diambil dan digabungkan dengan informasi dari tabel sebelah kanan dimana hanya untuk informasi yang ditemukan pada tabel sebelah kiri. 
-- right join : semua informasi yang termuat di tabel sebelah kanan akan diambil dan digabungkan dengan informasi dari tabel sebelah kiri dimana hanya untuk informasi yang ditemukan pada tabel sebelah kanan. 
-- contoh : tarik data first_name, last_name dari dependent dan dapatkan nama employee yang memiliki dependent tersebut. 
select 
d.first_name as dependent_first_name, 
d.last_name as dependent_last_name, 
e.first_name as employee_first_name, 
e.last_name as employee_last_name
from learningdqlab.live_session.employees as e -- maka tabel employees adalah tabel sebelah kiri
left join learningdqlab.live_session.dependents as d on d.employee_id = e.employee_id; -- tabel utama left join terletak setelah kata 'from'

-- contoh right join: dengan case yang sama tapi posisi tabel employees sebelah kanan
select 
e.first_name as employee_first_name, 
e.last_name as employee_last_name, 
d.first_name as dependent_first_name, 
d.last_name as dependent_last_name
from learningdqlab.live_session.dependents as d -- maka tabel employees adalah tabel sebelah kanan
right join learningdqlab.live_session.employees  as e on e.employee_id = d.employee_id; -- tabel utama right join terletak setelah kata 'join'

-- full outer join : kombinasi dari left dan right join artinya semua item hasil dari gabungan 
create table learningdqlab.live_session.contoh_1 as
select 1 as angka, 'A' as nama union all 
select 2, 'B' union all
select 3, 'C'; 

create table learningdqlab.live_session.contoh_2 as
select 1 as angka, 'Ana' as nama_lengkap union all
select 2, 'Bian' union all
select 4, 'Dewi'; 

select
c1.angka,
nama, 
nama_lengkap
from learningdqlab.live_session.contoh_1 as c1
full outer join learningdqlab.live_session.contoh_2 as c2 on c1.angka = c2.angka;

-- cross join : sama seperti perkalian product pada matematika artinya setiap item pada tabel pertama dikalikan pada setiap item pada tabel kedua
create table learningdqlab.live_session.contoh_3 as
select 1 as angka union all
select 2 union all
select 3;

create table learningdqlab.live_session.contoh_4 as
select 'a' as huruf union all
select 'b' union all
select 'c';

select
angka, 
huruf
from learningdqlab.live_session.contoh_3 as c3
cross join learningdqlab.live_session.contoh_4 as c4;

-- tampilkan department_name, jumlah_employee, rata-rata salary dimasing-masing department
select
department_name, 
count (employee_id) as jumlah_employee, 
avg (salary) as rata_rata_gaji
from learningdqlab.live_session.departments as d
full outer join learningdqlab.live_session.employees as e on e.department_id = d.department_id
group by department_name
order by rata_rata_gaji desc;

-- tampilkan state_province dan jumlah_karyawan setiap state_province 
select
state_province,
count (employee_id) as jumlah_karyawan
from learningdqlab.live_session.locations as l
left join learningdqlab.live_session.departments as d on d.location_id = l.location_id
left join learningdqlab.live_session.employees as e on e.department_id = d.department_id
group by state_province; 

-- tampilkan first_name employee, job_title dan alamatnya untuk employee yang di hire 1990,1991, 2000
select
first_name, 
job_title, 
street_address
from  learningdqlab.live_session.employees as e
left join learningdqlab.live_session.jobs as j on j.job_id = e.job_id
left join learningdqlab.live_session.departments as d on d.department_id = e.department_id
left join learningdqlab.live_session.locations as l on l.location_id = d.location_id
where extract (year from hire_date) in (1990, 1991, 2000);

-- self join : join dengan dirinya sendiri
-- tampilkan nama_employee dan nama_managernya
select
e.first_name as nama_employee,
m.first_name as nama_manager
from learningdqlab.live_session.employees as e
left join learningdqlab.live_session.employees as m on e.employee_id = m.manager_id;

-- Correlated subquery : subquery tidak bisa berjalan tanpa query induk
-- contoh : list karyawan yang gajinya lebih tinggi dari rata-rata gaji karyawan di department mereka
select
employee_id, 
first_name, 
last_name, 
salary, 
department_id
from learningdqlab.live_session.employees as e 
where salary > (
                  select 
                  avg(salary) 
                  from learningdqlab.live_session.employees
                  where department_id = e.department_id
);

-- union all: metode mengabungkan data
create table learningdqlab.live_session.nama_1 as
select 'ubi' as nama union all
select 'wortel' union all
select 'lobak'; 

create table learningdqlab.live_session.nama_2 as
select 'kentang' as nama union all
select 'cabai' union all
select 'kol'; 

select nama
from learningdqlab.live_session.nama_1
union all
select nama
from learningdqlab.live_session.nama_2;

-- operator exist
-- contoh : karyawan mana aja yang tidak mempunyai tanggungan
select * 
from learningdqlab.live_session.employees
where employee_id not in (select employee_id from learningdqlab.live_session.dependents); 
-- jika menggunakan operator exist jadi sama seperti correlated subquery karena tidak bisa jalan tanpa induknya
select *
from learningdqlab.live_session.employees as e
where not exists (select * from learningdqlab.live_session.dependents as d
                  where e.employee_id = d.employee_id); 

-- web erd : https://www.sqltutorial.org/sql-sample-database/ 

