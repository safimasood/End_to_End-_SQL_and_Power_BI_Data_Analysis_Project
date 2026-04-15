alter table order_details modify column quantity int;

desc order_details;

show create table order_details;

alter table order_details drop foreign key  order_details_ibfk_1;
alter table order_details drop foreign key  order_details_ibfk_2;

alter table order_details 
add constraint fk_orders 
foreign key (order_id) references orders(order_id);

alter table order_details drop foreign key  fk_orders;

alter table order_details 
add constraint fk_orders 
foreign key (order_id) references orders(order_id)
on delete cascade
on update cascade;

alter table order_details 
add constraint fk_pizzas 
foreign key (pizza_id) references pizzas(pizza_id)
on delete cascade
on update cascade;


select * from orders limit 5;

truncate table order_details;
desc order_details;
truncate table orders;

set FOREIGN_KEY_CHECKS = 0;
truncate table orders;

set FOREIGN_KEY_CHECKS = 1;