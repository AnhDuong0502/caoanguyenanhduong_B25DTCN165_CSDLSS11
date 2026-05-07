create database RikkeiClinicDB;

use RikkeiClinicDB;

create table Patients (
    patient_id int primary key,
    full_name varchar(100) not null,
    phone varchar(15) unique not null,
    date_of_birth date
);

create table Patient_Invoices (
    patient_id int primary key,
    total_due decimal(18,2) not null default 0,
    last_updated datetime default current_timestamp,
    foreign key (patient_id) references Patients(patient_id)
);

insert into Patients (patient_id, full_name, phone, date_of_birth) values
(1, 'Nguyen Van An', '0901111222', '1990-05-15'),
(2, 'Tran Thi Binh', '0912222333', '1985-08-20'),
(3, 'Le Hoang Cuong', '0923333444', '2000-12-01');

insert into Patient_Invoices (patient_id, total_due) values
(1, 1500000.00),
(2, 500000.00),
(3, 0);

drop procedure if exists GetPatientDebt;

delimiter $$

create procedure GetPatientDebt(
    in p_patient_id int,
    in p_phone varchar(15),
    out p_total_due decimal(18,2),
    out p_message varchar(100)
)
begin

    declare v_count int default 0;

    if p_patient_id is null and p_phone is null then

        set p_total_due = 0;
        set p_message = 'Lỗi: Vui lòng nhập thông tin tra cứu';

    elseif p_patient_id is not null then

        select count(*)
        into v_count
        from Patients
        where patient_id = p_patient_id;

        if v_count = 0 then

            set p_total_due = 0;
            set p_message = 'Không tìm thấy bệnh nhân';

        else

            select pi.total_due
            into p_total_due
            from Patient_Invoices pi
            where pi.patient_id = p_patient_id;

            set p_message = 'Tra cứu thành công';

        end if;

    elseif p_phone is not null then

        select count(*)
        into v_count
        from Patients
        where phone = p_phone;

        if v_count = 0 then

            set p_total_due = 0;
            set p_message = 'Không tìm thấy bệnh nhân';

        else

            select pi.total_due
            into p_total_due
            from Patient_Invoices pi
            join Patients p
                on pi.patient_id = p.patient_id
            where p.phone = p_phone;

            set p_message = 'Tra cứu thành công';

        end if;

    end if;

end$$

delimiter ;

call GetPatientDebt(
    1,
    null,
    @total_due,
    @message
);

select @total_due, @message;

call GetPatientDebt(
    null,
    '0912222333',
    @total_due,
    @message
);

select @total_due, @message;

call GetPatientDebt(
    null,
    null,
    @total_due,
    @message
);

select @total_due, @message;

call GetPatientDebt(
    999,
    null,
    @total_due,
    @message
);

select @total_due, @message;