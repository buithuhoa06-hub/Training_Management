-- 1.	Thiết kế cơ sở dữ liệu có tên Training_Management: 
create database Training_Management;

use Training_Management;

create table course(
	course_id varchar(10) primary key,
    course_name varchar(100),
    category varchar(100),
    start_date date,
    end_date date,
    fee float
);

create table student(
	student_id varchar(10) primary key,
    student_full_name varchar(150) not null,
    student_email varchar(255) unique,
    student_phone varchar(15) unique,
    student_dob date,
    gender enum('Male','Female','Other')
);

create table enrollment(
	enrollment_id int primary key auto_increment,
	student_id varchar(10) not null,
	foreign key (student_id) references student(student_id),
	course_id varchar(100),
	enroll_date date,
	enrollment_status enum('Confirmed', 'Cancelled', 'Pending'),
	slot_count int not null default(1) 
);

create table payment(
	payment_id int primary key auto_increment,
    enrollment_id int,
    foreign key (enrollment_id) references enrollment(enrollment_id),
    payment_method enum('Credit Card', 'Bank Transfer', 'Cash'),
    payment_amount int,
    payment_date date,
    payment_status enum('Success', 'Failed', 'Pending')
);

-- 2.	Thêm dữ liệu cho mỗi bảng, tối thiểu mỗi bảng có 5 dữ liệu 
insert into course 
values
('C001','Java Basic','Programming','2025-01-10','2025-02-10',200),
('C002','SQL Master','Database','2025-03-01','2025-04-01',150),
('C003','Web Frontend','Web','2025-02-15','2025-03-30',300),
('C004','Python Intro','Programming','2025-05-01','2025-06-01',180),
('C005','Data Analysis','Data','2025-04-10','2025-05-25',350);
insert into student 
values
('S001','Nguyen Van A','a@gmail.com','0900000001','1999-04-10','Male'),
('S002','Tran Thi B','b@gmail.com','0900000002','2001-07-22','Female'),
('S003','Le Van C','c@gmail.com','0900000003','1998-12-01','Male'),
('S004','Pham Thi D','d@gmail.com','0900000004','1995-05-14','Female'),
('S005','Hoang Van E','e@gmail.com','0900000005','2002-02-19','Other');
insert into enrollment (student_id,course_id,enroll_date,enrollment_status,slot_count) 
values
('S001','C001','2024-01-05','Confirmed',2),
('S002','C002','2024-03-02','Pending',1),
('S003','C003','2024-02-20','Cancelled',3),
('S004','C001','2024-01-12','Confirmed',1),
('S005','C004','2024-05-02','Pending',2);
insert into payment (enrollment_id,payment_method,payment_amount,payment_date,payment_status) 
values
(1,'Credit Card',200,'2024-01-06','Success'),
(2,'Bank Transfer',50,'2024-03-03','Pending'),
(3,'Cash',0,'2024-02-21','Failed'),
(4,'Credit Card',180,'2024-01-13','Success'),
(5,'Cash',0,'2024-05-03','Pending');

update payment
set payment_status = 'Success' 
where payment_amount > 0 and payment_method = 'Credit Card' and payment_date < CURRENT_DATE;

-- 3.	Viết câu UPDATE cho phép cập nhật trạng thái thanh toán trong bảng Payment: 
update payment
set payment_status = 'Success' 
where payment_amount <100 and payment_method = 'Bank Tranfer' and payment_date < CURRENT_DATE;

-- 4.	Xóa các bản ghi trong bảng Payment nếu trạng thái thanh toán là "Pending" và phương thức thanh toán là "Cash"
delete from payment
where payment_status = 'Pending'
and payment_method = 'Cash';

-- 5. Thực hiện các truy vấn sau: 
select student_id, student_full_name, student_dob, gender
from student
order by student_full_name asc;

select course_id, course_name, category
from course
order by fee desc;

select e.student_id, s.student_full_name, e.course_id, e.enrollment_status
from enrollment e
join student s on e.student_id = s.student_id
where enrollment_status = 'Cancelled';

select c.course_id, e.student_id, e.slot_count, count(e.slot_count) as khoa_da_dat
from course c
join enrollment e on c.course_id=e.course_id
WHERE enrollment_status = 'Confirmed'
GROUP BY c.course_id, e.student_id, e.slot_count
ORDER BY e.slot_count DESC;

select s.student_full_name, e.student_id, e.course_id, e.slot_count
from enrollment e
join student s on s.student_id = e.student_id
where slot_count between 2 and 3
order by s.student_full_name asc;

select s.student_id, s.student_full_name, e.slot_count, p.payment_status
from enrollment e
join payment p on e.enrollment_id = p.enrollment_id
join student s on s.student_id = e.student_id
where e.slot_count >= 2
  and p.payment_status = 'Pending';
  
select s.student_id, s.student_full_name, p.payment_amount
from payment p
join enrollment e ON p.enrollment_id = e.enrollment_id
join student s ON e.student_id = s.student_id
where p.payment_status = 'Success';

select e.student_id, s.student_full_name, e.slot_count, e.enrollment_status
from enrollment e
join student s on s.student_id = e.student_id
where e.slot_count > 1
order by e.slot_count desc
limit 5;

select course_id, COUNT(enrollment_id) as total_enrollment
from enrollment
group by course_id
order by total_enrollment desc
limit 1;

set sql_safe_updates=0;
select distinct s.student_id, s.student_full_name, s.student_dob
from student s
join enrollment e on e.student_id = s.student_id
join payment p on p.enrollment_id = e.enrollment_id
where year(s.student_dob) < 2000
  and p.payment_status = 'Success';




