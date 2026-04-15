create database pizza_sales;
use	pizza_sales;

-- ORDER TABLE -- 
create table orders
(
	order_id int primary key,
    order_date date,
    order_time time
);

desc orders;

-- PIZZA TYPES TABLE --
create table pizza_types
(
	pizza_type_id varchar(50) primary key,
    name varchar(100),
    category varchar(50), 
    ingredients text
);

desc pizza_types;

-- PIZZAS TABLE -- 
create table pizzas 
(
	pizza_id varchar(50) primary key,
    pizza_type_id varchar(50),
    size char(1),
    price float,
    foreign key (pizza_type_id) references pizza_types(pizza_type_id)
);

desc pizzas;

alter table pizzas modify column size char(3);
alter table pizzas modify column size varchar(3);
alter table pizzas modify column price decimal(6, 2);

-- ORDER DETAILS TABLE -- 
create table order_details
(
	order_detail_id int primary key,
	order_id int,
	pizza_id varchar(50),
	quantity float,
	foreign key (order_id) references orders(order_id),
    foreign key (pizza_id) references pizzas(pizza_id)

);





