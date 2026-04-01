create table employees (
	id serial primary key,
	name varchar(100),
	position varchar(100),
	salary numeric(10,2)
);
create table employees_log (
    log_id serial primary key,
	employee_id int references employees(id),
	operation varchar(10),
	old_data JSONB,
	new_data JSONB,
	change_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
INSERT INTO employees (name, position, salary) VALUES
('Nguyễn Văn An', 'Developer', 15000000),
('Trần Thị Bình', 'Designer', 12000000),
('Lê Hoàng Chinh', 'Manager', 25000000),
('Phạm Minh Dũng', 'Tester', 10000000),
('Đặng Thu Thảo', 'HR', 14000000);
create or replace Function log_employee_changes()
returns trigger 
language plpgsql
as $$
Begin
IF(TG_OP = 'INSERT') THEN
insert into employees_log (employee_id, operation, new_data)
values (new.id,'INSERT',to_jsonb(new));
 return new;
elsif (TG_OP = 'UPDATE') then
 insert into employees_log (employee_id, operation,new_data,old_data)
 values (new.id, 'UPDATE',to_jsonb(new),to_jsonb(old));
 return new;
elsif (TG_OP = 'DELETE') then
	insert into employees_log (employee_id, operation, old_data)
	values (old.id , 'DELETE',to_jsonb(old));
	return new;
end if;
return null;
end;
$$;

create trigger check_employees_log
After insert or update or delete 
On employees
for each row
execute function log_employee_changes();

INSERT INTO employees (name, position, salary) 
VALUES ('Nguyễn Văn A', 'Developer', 15000000);

UPDATE employees 
SET salary = 18000000, position = 'Senior Developer' 
WHERE name = 'Nguyễn Văn A';

DELETE FROM employees WHERE id = 1;

SELECT * FROM employees_log WHERE operation = 'INSERT';
SELECT * FROM employees_log WHERE operation = 'UPDATE';
SELECT * FROM employees_log WHERE operation = 'DELETE';



