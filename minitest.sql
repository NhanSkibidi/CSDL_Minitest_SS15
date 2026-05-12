create database if not exists Student;
use Student;

create table students (
    student_id varchar(5) primary key,
    full_name varchar(50) not null,
    total_debt decimal(10,2) default 0
);

create table subjects (
    subject_id varchar(5) primary key,
    subject_name varchar(50) not null,
    credits int check (credits > 0)
);

create table grades (
    student_id varchar(5),
    subject_id varchar(5),
    score decimal(4,2) check (score between 0 and 10),
    primary key(student_id, subject_id),
    foreign key(student_id) references students(student_id),
    foreign key(subject_id) references subjects(subject_id)
);

create table grade_log (
    log_id int auto_increment primary key,
    student_id varchar(5),
    old_score decimal(4,2),
    new_score decimal(4,2),
    change_date datetime default current_timestamp,
    foreign key(student_id) references students(student_id)
);

INSERT INTO students (student_id, full_name, total_debt) VALUES
('SV01', 'Nguyen Van An', 6000000),
('SV03', 'Tran Minh Duc', 3000000),
('SV04', 'Le Thu Ha', 0);


INSERT INTO subjects (subject_id, subject_name, credits) VALUES
('MH01', 'Co so du lieu', 3),
('MH02', 'Lap trinh Java', 4),
('MH03', 'Thiet ke Web', 3);


INSERT INTO grades (student_id, subject_id, score) VALUES
('SV01', 'MH01', 8.5),
('SV01', 'MH02', 3.5),
('SV03', 'MH01', 7.0),
('SV04', 'MH03', 2.5);
-- câu 1
delimiter //
create trigger checkScore
before insert on grades
for each row
begin
    if new.score < 0 then
        set new.score = 0;
    elseif new.score > 10 then
        set new.score = 10;
    end if;
end //
delimiter ;
-- câu 2
start transaction;
insert into students(student_id, full_name)
values ('SV02', 'Ha Bich Ngoc');
update students
set total_debt = 5000000
where student_id = 'SV02';
commit;
-- câu 3
delimiter //
create trigger logGradeUpdate
after update on grades
for each row
begin
    if old.score <> new.score then
        insert into grade_log(student_id, old_score, new_score, change_date)
        values (old.student_id, old.score, new.score, now());
    end if;
end //
delimiter ;
-- câu 4
delimiter //
create procedure pay_tuition()
begin
    declare v_debt decimal(10,2);
    declare exit handler for sqlexception
    begin
        rollback;
    end;
    start transaction;
    update students
    set total_debt = total_debt - 2000000
    where student_id = 'SV01';
    select total_debt into v_debt
    from students
    where student_id = 'SV01';
    if v_debt < 0 then
        rollback;
    else
        commit;
    end if;
end //
delimiter ;
-- câu 5
delimiter //
create trigger tg_prevent_pass_update
before update on grades
for each row
begin
    if old.score >= 4.0 then
        signal sqlstate '45000'
        set message_text = 'Từ chối: Sinh viên đã qua môn, không được sửa điểm';
    end if;
end //
delimiter ;

-- Test Trigger checkScore: nhập điểm sai
insert into grades values ('SV03','MH02',12); 
-- sẽ tự động gán score = 10

-- Test Transaction thêm SV02
select * from students where student_id='SV02';

-- Test Trigger logGradeUpdate: sửa điểm
update grades set score=9 where student_id='SV01' and subject_id='MH02';
select * from grade_log;

-- Test Procedure pay_tuition
call pay_tuition();
select * from students where student_id='SV01';

-- Test Trigger tg_prevent_pass_update: sửa điểm qua môn
update grades set score=9.5 where student_id='SV01' and subject_id='MH01';

