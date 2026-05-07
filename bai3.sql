create database RikkeiClinicDB;

use RikkeiClinicDB;

create table Patients (
    patient_id int primary key,
    full_name varchar(100) not null,
    phone varchar(15) unique not null,
    date_of_birth date
);

create table Employees (
    employee_id int primary key,
    full_name varchar(100) not null,
    position varchar(50) not null,
    salary decimal(18,2) not null
);

create table Departments (
    dept_id int primary key,
    dept_name varchar(100) not null
);

create table Beds (
    bed_id int primary key,
    dept_id int not null,
    patient_id int default null,
    foreign key (dept_id) references Departments(dept_id),
    foreign key (patient_id) references Patients(patient_id)
);

create table Appointments (
    appointment_id int primary key,
    patient_id int not null,
    doctor_id int not null,
    appointment_date datetime not null,
    status varchar(20) not null default 'Pending',
    foreign key (patient_id) references Patients(patient_id),
    foreign key (doctor_id) references Employees(employee_id)
);

create table Inventory (
    item_id int primary key,
    item_name varchar(100) not null,
    stock_quantity int not null default 0
);

create table Medicines (
    medicine_id int primary key,
    name varchar(100) not null,
    price decimal(18,2) not null,
    stock int not null default 0
);

create table Patient_Invoices (
    patient_id int primary key,
    total_due decimal(18,2) not null default 0,
    last_updated datetime default current_timestamp,
    foreign key (patient_id) references Patients(patient_id)
);

create table Products (
    product_id int auto_increment primary key,
    name varchar(150) not null,
    price decimal(18,2) not null,
    stock int not null default 0
);

create table Services (
    service_id int primary key,
    name varchar(100) not null,
    price decimal(18,2) not null
);

create table Wallets (
    patient_id int primary key,
    balance decimal(18,2) not null default 0,
    status varchar(20) not null default 'Active',
    foreign key (patient_id) references Patients(patient_id)
);

create table Service_Usages (
    usage_id int auto_increment primary key,
    patient_id int not null,
    service_id int not null,
    actual_price decimal(18,2) default 0,
    created_at datetime default current_timestamp,
    foreign key (patient_id) references Patients(patient_id),
    foreign key (service_id) references Services(service_id)
);

insert into Patients (patient_id, full_name, phone, date_of_birth) values
(1, 'Nguyen Van An', '0901111222', '1990-05-15'),
(2, 'Tran Thi Binh', '0912222333', '1985-08-20'),
(3, 'Le Hoang Cuong', '0923333444', '2000-12-01');

insert into Employees (employee_id, full_name, position, salary) values
(101, 'Dr. Hoang Minh', 'Doctor', 20000.00),
(102, 'Dr. Lan Anh', 'Doctor', 25000.00),
(103, 'Nurse Thu Ha', 'Nurse', 12000.00);

insert into Departments (dept_id, dept_name) values
(1, 'Khoa Ngoai'),
(2, 'Khoa Noi'),
(3, 'Khoa ICU');

insert into Beds (bed_id, dept_id, patient_id) values
(101, 1, 1),
(201, 2, null),
(301, 3, 2);

insert into Appointments (
    appointment_id,
    patient_id,
    doctor_id,
    appointment_date,
    status
) values
(104, 1, 101, '2026-06-10 08:30:00', 'Pending'),
(105, 2, 102, '2026-05-01 09:00:00', 'Completed'),
(106, 3, 101, '2026-05-02 10:00:00', 'Cancelled');

insert into Inventory (item_id, item_name, stock_quantity) values
(10, 'Khau trang y te N95', 1000),
(11, 'Gang tay vo trung', 500),
(12, 'Dung dich sat khuan', 200);

insert into Medicines (medicine_id, name, price, stock) values
(1, 'Amoxicillin 500mg', 15000, 100),
(2, 'Panadol Extra', 5000, 5);

insert into Patient_Invoices (patient_id, total_due) values
(1, 1500000.00),
(2, 0),
(3, 0);

insert into Products (name, price, stock) values
('May do huyet ap Omron', 850000.00, 20),
('May do duong huyet', 450000.00, 15);

insert into Services (service_id, name, price) values
(1, 'Sieu am o bung', 200000.00),
(2, 'Xet nghiem mau', 150000.00),
(3, 'Chup X-Quang', 250000.00);

insert into Wallets (patient_id, balance, status) values
(1, 500000.00, 'Active'),
(2, 50000.00, 'Active'),
(3, 1000000.00, 'Inactive');

drop procedure if exists CalculateFinalBill;

delimiter $$

create procedure CalculateFinalBill(
    in p_total_cost decimal(18,2),
    in p_patient_type varchar(20),
    out p_final_amount decimal(18,2),
    out p_message varchar(100)
)
begin

    if p_total_cost < 0 then

        set p_final_amount = 0;
        set p_message = 'Lỗi: Chi phí không hợp lệ';

    else

        if p_patient_type = 'BHYT' then

            set p_final_amount = p_total_cost * 0.2;

        elseif p_patient_type = 'VIP' then

            set p_final_amount = p_total_cost * 0.9;

        elseif p_patient_type = 'THUONG' then

            set p_final_amount = p_total_cost;

        else

            set p_final_amount = 0;
            set p_message = 'Lỗi: Diện bệnh nhân không hợp lệ';

        end if;

        if p_patient_type in ('BHYT', 'VIP', 'THUONG') then

            set p_message = 'Đã tính toán xong';

        end if;

    end if;

end$$

delimiter ;

call CalculateFinalBill(
    1000000,
    'BHYT',
    @final_amount,
    @message
);

select @final_amount, @message;

call CalculateFinalBill(
    1000000,
    'VIP',
    @final_amount,
    @message
);

select @final_amount, @message;

call CalculateFinalBill(
    1000000,
    'THUONG',
    @final_amount,
    @message
);

select @final_amount, @message;

call CalculateFinalBill(
    -500000,
    'VIP',
    @final_amount,
    @message
);

select @final_amount, @message;