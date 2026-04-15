-- Method 2 — LOAD DATA (Faster for large files)
-- sql-- For orders
LOAD DATA INFILE 'D:/Power BI - WSCUBE TECH/Datasets-main/pizza_sales/orders.csv'
INTO TABLE orders
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;  -- skips header row

SHOW VARIABLES LIKE 'secure_file_priv';


-- 1 ️⃣  ORDERS (import first - no FK dependency)
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/orders.csv'
INTO TABLE orders
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;  -- skips header row


select count(*) from orders;



-- 2️  ⃣  PIZZA TYPES (import second - no FK dependency)
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/pizza_types.csv'
INTO TABLE pizza_types
CHARACTER SET latin1              -- ← handles special characters
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'       -- ← OPTIONALLY is more flexible
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(pizza_type_id, name, category, ingredients);  -- ← explicitly map columns

select count(*) from pizza_types;



-- 3 ️⃣  PIZZAS (import third - depends on pizza_types)
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/pizzas.csv'
INTO TABLE pizzas
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;



-- 4 ️⃣  ORDER DETAILS (import last - depends on orders + pizzas)
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/order_details.csv'
INTO TABLE order_details
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

select count(*) from order_details;
