-- Tạo bảng products
create table products (
    product_id serial primary key,
    name varchar(50),
    stock int
);

-- Tạo bảng sales
create table sales (
    sale_id serial primary key,
    product_id int references products(product_id),
    quantity int
);

-- Tạo function để cập nhật tồn kho sau khi bán
create or replace function update_stock_after_sale()
returns trigger as $$
begin
    -- Cập nhật giảm số lượng tồn kho
    update products 
    set stock = stock - new.quantity 
    where product_id = new.product_id;
    
    return new;
end;
$$ language plpgsql;

-- Tạo trigger AFTER INSERT
create trigger update_stock_trigger
    after insert on sales
    for each row
    execute function update_stock_after_sale();

-- Thêm dữ liệu sản phẩm
insert into products (name, stock) values 
('Laptop', 15),
('Mouse', 100),
('Keyboard', 30),
('Monitor', 25);

-- Kiểm tra dữ liệu ban đầu
select * from products;

-- Test: Thêm các đơn hàng
insert into sales (product_id, quantity) values (1, 2); -- Bán 2 laptop
insert into sales (product_id, quantity) values (2, 10); -- Bán 10 mouse
insert into sales (product_id, quantity) values (3, 5); -- Bán 5 keyboard
insert into sales (product_id, quantity) values (1, 3); -- Bán thêm 3 laptop

-- Kiểm tra tồn kho sau khi bán
select * from products;
select * from sales;
