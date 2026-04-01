create table products (
	id serial primary key,
	name varchar(100),
	stock int 
);
create table orders (
	id serial primary key,
	product_id (int) references products(id),
	quantity int 
);

create or replace function f_update_product()
returns trigger 
language plpgsql
as $$
begin 
	if (TG_OP = 'INSERT') then
	Update products
	set stock = stock - new.quantity
	where id = new.product_id;
	elsif (TG_OP = 'UPDATE') then
	UPDATE products
	set stock = stock - new.quantity + old.quantity
	where id = new.product_id;
	elsif (TG_OP ='DELETE') then
    update products
    set stock= stock + old.quantity 
	where id = new.product_id;
end if;
return null;
end;
$$;

CREATE TRIGGER trg_manage_stock
AFTER INSERT OR UPDATE OR DELETE ON orders
FOR EACH ROW
EXECUTE FUNCTION f_update_product();

INSERT INTO orders (product_id, quantity) VALUES (1, 5);

UPDATE orders SET quantity = 12 WHERE id = 1;

DELETE FROM orders WHERE id = 1;
SELECT * FROM products WHERE id = 1;




