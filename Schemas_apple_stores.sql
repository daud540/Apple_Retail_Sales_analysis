CREATE TABLE stores(
store_id varchar(7) PRIMARY KEY,
store_name varchar(35),
city varchar(25),
country varchar(30)
);


CREATE TABLE category(
category_id varchar(15) PRIMARY KEY,
category_name varchar(20)
);


CREATE TABLE products(
product_id varchar(10) PRIMARY KEY,
product_name varchar(40),
category_id varchar(15),
launch_date date,
price float,
constraint fk_category foreign key (category_id) references category(category_id)
);

CREATE TABLE sales(
sale_id varchar(20) PRIMARY KEY,
sale_date DATE,
store_id varchar(10),
product_id varchar(10),
quantity INT ,
constraint fk_store foreign key (store_id) references stores(store_id),
constraint fk_product foreign key (product_id) references products(product_id)
);


CREATE TABLE warranty(
claim_id varchar(10) PRIMARY KEY,
claim_date date ,
sale_id varchar(10),
repair_status varchar(15),
constraint fk_orders foreign key (sale_id) references sales(sale_id)

);
SELECT * FROM category;
SELECT * FROM products;
SELECT * FROM sales;
SELECT * FROM stores;
SELECT * FROM warranty;