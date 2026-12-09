select*from products_v2 ;



SET SQL_SAFE_UPDATES = 0;

 -- discount_v2,returns_v2,logistics_cost_v2,orders_v2,products_v2
 delete from discount_v2
 where order_id IN(
 select order_id
 from orders_v2
 where product_id IN(
 select product_id
 from products_v2
 where cost_price<=0
 or cost_price>mrp
 )
 );
 
 
  delete from return_v2
 where order_id IN(
 select order_id
 from orders_v2
 where product_id IN(
 select product_id
 from products_v2
 where cost_price<=0
 or cost_price>mrp
 )
 );
 
  delete from logistics_cost_v2
 where order_id IN(
 select order_id
 from orders_v2
 where product_id IN(
 select product_id
 from products_v2
 where cost_price<=0
 or cost_price>mrp
 )
 );
 
  delete from products_v2
 where order_id IN(
 select order_id
 from orders_v2
 where product_id IN(
 select product_id
 from products_v2
 where cost_price<=0
 or cost_price>mrp
 )
 );
 
 DELETE from orders_v2
 where product_id IN (
 SELECT product_id
 from products_v2
 where cost_price<=0
 OR cost_price>mrp
 );
 
 DELETE from products_v2
 where cost_price<=0
 OR cost_price>mrp;