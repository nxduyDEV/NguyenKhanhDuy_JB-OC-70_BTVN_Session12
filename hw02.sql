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

-- Tạo function để kiểm tra tồn kho
create or replace function check_stock_before_sale()
returns trigger as $$
declare
    current_stock int;
begin
    -- Lấy số lượng tồn kho hiện tại
    select stock into current_stock 
    from products 
    where product_id = new.product_id;
    
    -- Kiểm tra nếu không đủ tồn kho
    if current_stock < new.quantity then
        raise exception 'Không đủ tồn kho! Tồn kho hiện tại: %, Yêu cầu: %', 
                       current_stock, new.quantity;
    end if;
    
    -- Nếu đủ tồn kho, cập nhật lại số lượng tồn kho
    update products 
    set stock = stock - new.quantity 
    where product_id = new.product_id;
    
    return new;
end;
$$ language plpgsql;

-- Tạo trigger BEFORE INSERT
create trigger stock_check_trigger
    before insert on sales
    for each row
    execute function check_stock_before_sale();

-- Thêm dữ liệu sản phẩm
insert into products (name, stock) values 
('Laptop', 10),
('Mouse', 50),
('Keyboard', 20);

-- Kiểm tra dữ liệu sản phẩm
select * from products;

-- Test 1: Thêm đơn hàng hợp lệ (đủ tồn kho)
insert into sales (product_id, quantity) values (1, 3);
insert into sales (product_id, quantity) values (2, 5);

-- Kiểm tra tồn kho sau khi bán
select * from products;
select * from sales;

-- Test 2: Thử thêm đơn hàng vượt quá tồn kho (sẽ báo lỗi)
insert into sales (product_id, quantity) values (1, 15); -- Laptop chỉ còn 7, yêu cầu 15
insert into sales (product_id, quantity) values (3, 25); -- Keyboard chỉ có 20, yêu cầu 25