-- db
CREATE DATABASE mgmt;
USE mgmt;



-- employee
create table employee( 
emp_id int primary key auto_increment, 
e_name varchar(100),
department varchar(100), 
base_salary decimal(10,2), 
e_status enum('active','inactive') default 'active', 
join_date date, 
resign_date date );



-- attendance
create table attendance( 
id int primary key auto_increment, 
emp_id int, 
a_date Date, 
a_status enum('present','absent') not null, 
sign_in timestamp, 
sign_out timestamp, 
hours_worked decimal(5,2), 
foreign key (emp_id) references employee(emp_id) 
);


-- payroll
create table payroll( 
id int primary key auto_increment, 
emp_id int, 
pay_month varchar(10), 
base_pay decimal(10,2), 
overtime_pay decimal(10,2), 
net_pay decimal(10,2), 
foreign key (emp_id) references employee(emp_id) 
);

-- resign 
create table resignation ( 
id int primary key auto_increment, 
emp_id int, 
resign_date date, 
remarks varchar(500), 
foreign key (emp_id) references employee(emp_id) 
);




-- resign trigger 

delimiter $$ 
create trigger resign_trigger 
after insert on resignation 
for each row 
begin 
update employee set e_status='inactive',resign_date=new.resign_date 
where emp_id=new.emp_id; 
end$$ 
delimiter ;



DELIMITER $$

CREATE PROCEDURE monthly_payroll(IN p_month VARCHAR(7))
BEGIN
    INSERT INTO payroll(emp_id, pay_month, base_pay, overtime_pay, net_pay)
    SELECT 
        e.emp_id,
        p_month,
        e.base_salary,
        SUM(GREATEST(a.hours_worked - 8, 0)) * 100 AS overtime_pay,
        e.base_salary + SUM(GREATEST(a.hours_worked - 8, 0)) * 100 AS net_pay
    FROM employee e
    JOIN attendance a ON e.emp_id = a.emp_id
    WHERE DATE_FORMAT(a.a_date, '%Y-%m') = p_month
      AND e.e_status = 'active'
    GROUP BY e.emp_id;
END$$

DELIMITER ;







-- testing 

INSERT INTO employee(e_name, department, base_salary, join_date)
VALUES
("Aarav", "IT", 30000, "2024-01-01"),
("Riya", "HR", 25000, "2024-02-01");


INSERT INTO attendance(emp_id, a_date, a_status, sign_in, sign_out, hours_worked)
VALUES
(1, "2025-01-01", "present", NOW(), NOW(), 9),
(1, "2025-01-02", "present", NOW(), NOW(), 7),
(2, "2025-01-01", "present", NOW(), NOW(), 10);




