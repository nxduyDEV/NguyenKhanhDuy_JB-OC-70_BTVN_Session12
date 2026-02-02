-- Tạo bảng customers
create table customers (
    customer_id serial primary key,
    name varchar(50),
    email varchar(50)
);

-- Tạo bảng customer_log
create table customer_log (
    log_id serial primary key,
    customer_name varchar(50),
    action_time timestamp
);

-- Tạo function để ghi log
create or replace function log_new_customer()
returns trigger as $$
begin
    insert into customer_log (customer_name, action_time)
    values (new.name, current_timestamp);
    return new;
end;
$$ language plpgsql;

-- Tạo trigger
create trigger customer_insert_trigger
    after insert on customers
    for each row
    execute function log_new_customer();

-- Thêm dữ liệu test
insert into customers (name, email) values 
('Nguyen Van A', 'nguyenvana@email.com'),
('Tran Thi B', 'tranthib@email.com'),
('Le Van C', 'levanc@email.com');

-- Kiểm tra kết quả
select * from customers;
select * from customer_log;
