create database EcomVista_sales;
use EcomVista_sales;

create table date_dimension(
date_id int auto_increment primary key,
date_value date,
cy_date date, 
year_value int, 
month_name varchar(12),
date_yy_mm varchar(10)
);


create table customers(
customer_code varchar(50) primary key,
customer_name varchar(100),
customer_type varchar(50)
);


create table products(
product_code varchar(50) primary key,
product_type varchar(50)
);


create table markets(
market_code varchar(50) primary key,
market_name varchar(100),
zone varchar(50)
);


create table transactions(
transaction_id int auto_increment primary key,
product_code varchar(50),
customer_code varchar(50),
market_code varchar(50),
order_date date,
sales_qt int,
sales_amount decimal(12, 2),
currency varchar(10),
profit_margin decimal(7,2),
profit decimal(12, 2),
cost_price decimal(12,2),
foreign key (product_code) references products(product_code),
foreign key (customer_code) references customers(customer_code),
foreign key (market_code) references markets(market_code)
);


SHOW GLOBAL VARIABLES LIKE 'local_infile';
SET GLOBAL local_infile = 1;

load data infile "C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/dates.csv"
into table date_dimension
fields terminated by ','
lines terminated by '\n'
ignore 1 rows
(date_value, cy_date, year_value, month_name, date_yy_mm);

load data infile "C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/customers.csv"
into table customers
fields terminated by ','
lines terminated by '\n'
ignore 1 rows
(customer_code, customer_name, customer_type);


load data infile "C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/products.csv"
into table products
fields terminated by ','
lines terminated by '\n'
ignore 1 rows
(product_code, product_type);


load data infile "C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/markets.csv"
into table markets
fields terminated by ','
lines terminated by '\n'
ignore 1 rows
(market_code, market_name, zone);


LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/transactions.csv'
INTO TABLE transactions
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(product_code, customer_code, market_code, order_date, sales_qt, sales_amount, currency, profit_margin, profit, cost_price);


SHOW GRANTS FOR 'root'@'localhost';
GRANT FILE ON *.* TO 'root'@'localhost';
FLUSH PRIVILEGES;

SHOW VARIABLES LIKE 'config_file';
SHOW GLOBAL VARIABLES LIKE 'local_infile';

select count(*) from transactions;
select count(*) from customers;
select count(*) from markets;

-- total sales and profit
select round(sum(sales_amount), 2) as total_sales, round(sum(profit), 2) as total_profit, round(avg(profit_margin), 2) as avg_profit_margin
from transactions;


-- Sales by year
select year(order_date), sum(sales_amount) as total_sales, sum(profit) as total_profit
from transactions
group by year(order_date)
order by year(order_date);


-- top 5 products by sale
select p.product_type, sum(t.sales_amount) as total_sales
from transactions t
join products p on t.product_code = p.product_code
group by p.product_type
order by total_sales desc
limit 5;


-- profit by region
select m.zone, sum(t.profit) as total_profit
from transactions t
join markets m on t.market_code = m.market_code
group by m.zone
order by total_profit desc;


-- monthly sales trends
select date_format(order_date, "%y-%m") as month, round(sum(sales_amount), 2) as total_sales
from transactions
group by date_format(order_date, "%y-%m")
order by month;


-- sales by market/zone
select m.zone, m.market_name, round(sum(t.sales_amount), 2) as total_sales, round(sum(t.profit), 2) as total_profit
from transactions t
join markets m on t.market_code = m.market_code
group by m.zone, m.market_name
order by total_sales desc;


-- top 10 products by sales
select p.product_type, round(sum(t.sales_amount), 2) as total_sales, round(sum(t.profit), 2) as total_profit
from transactions t
join products p on t.product_code = p.product_code
group by p.product_type
order by total_sales desc
limit 10;


-- sales by customer type
select c.customer_type, round(sum(t.sales_amount), 2) as total_sales, round(sum(t.profit), 2) as total_profit
from transactions t
join customers c on t.customer_code = c.customer_code
group by c.customer_type
order by total_sales desc;


-- most profitable products
select p.product_type, round(sum(t.profit), 2) as total_profit, round(avg(profit_margin), 2) as avg_profit_margin
from transactions t
join products p on t.product_code = p.product_code
group by  p.product_type
order by total_profit desc
limit 10;


-- high level KPI summary
SELECT COUNT(DISTINCT customer_code) AS total_customers, COUNT(DISTINCT product_code) AS total_products, COUNT(DISTINCT market_code) AS total_markets,
ROUND(SUM(sales_amount), 2) AS total_sales, ROUND(SUM(profit), 2) AS total_profit
FROM transactions;





