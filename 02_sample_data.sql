-- Run once, after 01_schema_and_package.sql, in a clean schema only.
-- Identity values are assigned by Oracle; expected IDs 1-3 in a fresh schema.
INSERT INTO customers(full_name,email,phone,city)
VALUES ('Aarav Sharma','aarav.sharma@example.com',NULL,'Bengaluru');
INSERT INTO customers(full_name,email,phone,city)
VALUES ('Diya Patel','diya.patel@example.com',NULL,'Pune');
INSERT INTO customers(full_name,email,phone,city)
VALUES ('Rohan Mehta','rohan.mehta@example.com',NULL,'Mumbai');

INSERT INTO accounts(customer_id,account_number,account_type,balance,status)
VALUES (1,'BA1000000001','SAVINGS',25000,'ACTIVE');
INSERT INTO accounts(customer_id,account_number,account_type,balance,status)
VALUES (2,'BA1000000002','SAVINGS',18000,'ACTIVE');
INSERT INTO accounts(customer_id,account_number,account_type,balance,status)
VALUES (3,'BA1000000003','CURRENT',50000,'ACTIVE');
COMMIT;

SELECT customer_id,full_name,email,city FROM customers ORDER BY customer_id;
SELECT account_id,customer_id,account_number,account_type,balance,status
FROM accounts ORDER BY account_id;
