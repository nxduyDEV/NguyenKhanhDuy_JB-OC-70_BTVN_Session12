-- Tạo bảng products (thêm cột price)
create table products (
    product_id serial primary key,
    name varchar(50),
    price numeric,
    stock int
);

-- Tạo bảng orders
create table orders (
    order_id serial primary key,
    product_id int references products(product_id),
    quantity int,
    total_amount numeric
);

-- Tạo function để tính tổng tiền tự động
create or replace function calculate_total_amount()
returns trigger as $$
declare
    product_price numeric;
begin
    -- Lấy giá sản phẩm
    select price into product_price 
    from products 
    where product_id = new.product_id;
    
    -- Tính tổng tiền = quantity × price
    new.total_amount = new.quantity * product_price;
    
    return new;
end;
$$ language plpgsql;

-- Tạo trigger BEFORE INSERT
create trigger calculate_total_trigger
    before insert on orders
    for each row
    execute function calculate_total_amount();

-- Thêm dữ liệu sản phẩm
insert into products (name, price, stock) values 
('Laptop', 15000000, 10),
('Mouse', 500000, 50),
('Keyboard', 1200000, 30),
('Monitor', 8000000, 20),
('Headphone', 2500000, 25);

-- Kiểm tra dữ liệu sản phẩm
select * from products;

-- Test: Thêm đơn hàng (không cần điền total_amount)
insert into orders (product_id, quantity) values (1, 2); -- 2 laptop
insert into orders (product_id, quantity) values (2, 5); -- 5 mouse
insert into orders (product_id, quantity) values (3, 3); -- 3 keyboard
insert into orders (product_id, quantity) values (4, 1); -- 1 monitor
insert into orders (product_id, quantity) values (5, 4); -- 4 headphone

-- Kiểm tra kết quả - total_amount được tính tự động
select * from orders;
