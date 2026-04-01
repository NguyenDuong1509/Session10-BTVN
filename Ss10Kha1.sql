create table products (
	id serial primary key,
	name varchar(100),
	price numeric(20,2),
	last_modified date 
);
INSERT INTO products (name, price, last_modified) VALUES
('Laptop Dell XPS 13', 25990000.00, '2026-03-15'),
('Bàn phím cơ Logitech G Pro', 3250000.50, '2026-03-20'),
('Chuột không dây Magic Mouse', 1890000.00, '2026-03-25'),
('Màn hình LG UltraGear 27 inch', 8500000.00, '2026-03-28'),
('Tai nghe Sony WH-1000XM5', 6490000.99, '2026-03-30');

create or replace Function update_last_modified ()
Returns Trigger 
language plpgsql 
as $$
begin
	new.last_modified = CURRENT_DATE;
	RETURN new;
end;
$$;

create trigger trg_update_last_modified
Before update
on products
for each row
execute function update_last_modified();

SELECT * FROM products;