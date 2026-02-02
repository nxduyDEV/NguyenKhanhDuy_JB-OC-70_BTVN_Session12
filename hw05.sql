-- Tạo bảng employees
create table employees (
    emp_id serial primary key,
    name varchar(50),
    position varchar(50)
);

-- Tạo bảng employee_log
create table employee_log (
    log_id serial primary key,
    emp_name varchar(50),
    action_time timestamp
);

-- Tạo function để ghi log khi cập nhật nhân viên
create or replace function log_employee_update()
returns trigger as $$
begin
    -- Ghi log với tên nhân viên mới và thời gian hiện tại
    insert into employee_log (emp_name, action_time)
    values (new.name, current_timestamp);
    
    return new;
end;
$$ language plpgsql;

-- Tạo trigger AFTER UPDATE
create trigger employee_update_trigger
    after update on employees
    for each row
    execute function log_employee_update();

-- Thêm dữ liệu nhân viên ban đầu
insert into employees (name, position) values 
('Nguyen Van A', 'Developer'),
('Tran Thi B', 'Designer'),
('Le Van C', 'Manager'),
('Pham Thi D', 'Tester');

-- Kiểm tra dữ liệu ban đầu
select * from employees;
select * from employee_log;

-- Test: Cập nhật thông tin nhân viên
update employees set position = 'Senior Developer' where emp_id = 1;
update employees set name = 'Nguyen Van An' where emp_id = 1;
update employees set position = 'Lead Designer' where emp_id = 2;
update employees set name = 'Le Van Cuong', position = 'Project Manager' where emp_id = 3;

-- Kiểm tra kết quả
select * from employees;
select * from employee_log;

-- Kiểm tra chi tiết log theo thời gian
select emp_name, action_time from employee_log order by action_time;