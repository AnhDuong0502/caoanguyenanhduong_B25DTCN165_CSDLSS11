create database RikkeiClinicDB;

use RikkeiClinicDB;

create table Patients (
    patient_id int primary key,
    full_name varchar(100) not null,
    phone varchar(15) unique not null,
    date_of_birth date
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
    appointment_date datetime not null,
    status varchar(20) not null,
    foreign key (patient_id) references Patients(patient_id)
);

insert into Patients (patient_id, full_name, phone, date_of_birth) values
(1, 'Nguyen Van An', '0901111222', '1990-05-15'),
(2, 'Tran Thi Binh', '0912222333', '1985-08-20'),
(3, 'Le Hoang Cuong', '0923333444', '2000-12-01');

insert into Departments (dept_id, dept_name) values
(1, 'Khoa Ngoai'),
(2, 'Khoa Noi'),
(3, 'Khoa ICU');

insert into Beds (bed_id, dept_id, patient_id) values
(101, 1, 1),
(102, 1, null),
(201, 2, null),
(301, 3, 2);

insert into Appointments (
    appointment_id,
    patient_id,
    appointment_date,
    status
) values
(1, 1, '2026-05-01 08:00:00', 'Pending'),
(2, 2, '2026-05-01 09:00:00', 'Completed'),
(3, 3, '2026-05-01 10:00:00', 'Pending');

drop procedure if exists FindAvailableBed;
drop procedure if exists TransferPatientBed;

delimiter $$

create procedure FindAvailableBed(
    in p_dept_id int,
    out p_bed_id int
)
begin

    select bed_id
    into p_bed_id
    from Beds
    where dept_id = p_dept_id
    and patient_id is null
    limit 1;

end$$

delimiter ;

delimiter $$

create procedure TransferPatientBed(
    in p_patient_id int,
    in p_target_dept_id int,
    out p_new_bed_id int,
    out p_message varchar(255)
)
begin

    declare v_old_bed_id int;
    declare v_dept_count int default 0;
    declare v_completed_count int default 0;
    declare v_dept_name varchar(100);

    start transaction;

    select count(*)
    into v_dept_count
    from Departments
    where dept_id = p_target_dept_id;

    if v_dept_count = 0 then

        rollback;

        set p_new_bed_id = 0;
        set p_message = 'Department does not exist';

    else

        select dept_name
        into v_dept_name
        from Departments
        where dept_id = p_target_dept_id;

        select count(*)
        into v_completed_count
        from Appointments
        where patient_id = p_patient_id
        and status = 'Completed';

        if v_completed_count > 0 then

            rollback;

            set p_new_bed_id = 0;
            set p_message = 'Transfer denied: Patient record completed';

        else

            call FindAvailableBed(
                p_target_dept_id,
                p_new_bed_id
            );

            if p_new_bed_id is null then

                rollback;

                set p_new_bed_id = 0;
                set p_message = concat(
                    'Transfer denied: Department ',
                    v_dept_name,
                    ' has no available bed'
                );

            else

                select bed_id
                into v_old_bed_id
                from Beds
                where patient_id = p_patient_id
                limit 1
                for update;

                update Beds
                set patient_id = null
                where bed_id = v_old_bed_id;

                update Beds
                set patient_id = p_patient_id
                where bed_id = p_new_bed_id;

                commit;

                set p_message = 'Transfer successful';

            end if;

        end if;

    end if;

end$$

delimiter ;

call TransferPatientBed(
    1,
    2,
    @new_bed_id,
    @message
);

select @new_bed_id, @message;

call TransferPatientBed(
    1,
    3,
    @new_bed_id,
    @message
);

select @new_bed_id, @message;

call TransferPatientBed(
    2,
    1,
    @new_bed_id,
    @message
);

select @new_bed_id, @message;

call TransferPatientBed(
    1,
    999,
    @new_bed_id,
    @message
);

select @new_bed_id, @message;