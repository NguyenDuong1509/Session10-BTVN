create table customers (
	id serial primary key,
	name varchar(100),
	credit_limit numeric(10,2)
);
create table orders (
	id serial primary key,
	customer_id int references customers(id),
	order_amount numeric (10,2)
);
INSERT INTO customers (name, credit_limit) VALUES
('Nguyễn Văn An', 50000000.00), 
('Trần Thị Bình', 20000000.00), 
('Lê Hoàng Chinh', 15000000.50), 
('Phạm Minh Dũng', 99000000.00), 
('Đặng Thu Thảo', 35000000.00); 
INSERT INTO orders (customer_id, order_amount) VALUES
(1, 5500000),  
(2, 1200000),  
(3, 8000000),  
(4, 75000000), 
(5, 3000000);

create or replace Function check_credit_limit()
Returns trigger  
Language plpgsql
As $$
Declare 
		current_total_spent Numeric(10,2);
		allowed_limit Numeric(10,2);
Begin
	select credit_limit into allowed_limit
	from customers c
	where id = NEW.customer_id;

	select sum(order_amount) into current_total_spent
	from orders
	where customer_id = new.customer_id;

	if (current_total_spent + New.order_amount) > allowed_limit THEN
	raise exception 'Vượt quá hạn mức!';
	end if;
	return new;
end;
$$;

CREATE TRIGGER trg_check_credit_limit
BEFORE INSERT ON orders
FOR EACH ROW
EXECUTE FUNCTION check_credit_limit();

INSERT INTO orders (customer_id, order_amount) VALUES (2, 5000000);

INSERT INTO orders (customer_id, order_amount) VALUES (2, 25000000);


