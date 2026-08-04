drop table if exists zepto;

create table zepto(
sku_id SERIAL primary key,
category varchar(120),
name varchar(150) NOT NULL,
mrp NUMERIC(8,2),
discountPercent NUMERIC(5,2),
availableQuantity INTEGER,
discountedSellingPrice NUMERIC(8,2),
weightINGms INTEGER,
outOfStock BOOLEAN,
quantity INTEGER
);

--DATA EXPLORATION

--COUNT OF ROWS
SELECT COUNT(*) FROM ZEPTO;

--SAMPLE DATA 
SELECT * FROM ZEPTO
LIMIT 10;

--NULL VALUES
SELECT * FROM zepto
WHERE category is NULL
OR
name is NULL
OR
mrp is NULL
OR
discountpercent is NULL
OR
availablequantity is NULL
OR
discountedsellingprice is NULL
OR
weightingms is NULL
OR
outofstock is NULL
OR
quantity is NULL;

--DIFFERENT PRODUCT CATEGORIES
SELECT distinct category 
from zepto
order by category;

--PRODUCT IN STOCK VS OUT OF STOCK
SELECT outofstock , count(sku_id)  from zepto
group by outofstock;

--PRODUCT NAMES PRESENT MULTIPLE TIMES
select name, count(sku_id) as "Number of SKUs" from zepto
group by name
having count(sku_id) > 1
ORDER BY count(sku_id) DESC;

--DATA CLEANING
select * from zepto
where mrp = 0 or discountedsellingprice = 0;

--DELETIING THE PRODUCT WHERE MRP IS 0
DELETE FROM zepto
where mrp = 0;

--CONVERTING PAISE TO RUPEES
UPDATE zepto
set mrp = mrp/100.0,
discountedsellingprice = discountedsellingprice/100.0;

---------------------------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------------------------
--1. TOP 10 BEST VALUE PRODUCTS BASED ON DISCOUNT PERCENTAGE

select DISTINCT name ,  mrp, discountpercent from zepto
order by discountpercent desc
LIMIT 10

--2.PRODCUCTS WITH HIGH MRP BUT OUT OF STOCK
select DISTINCT name ,  mrp from zepto
where outofstock = TRUE AND mrp > 300
order by mrp desc;

--3.CALCULATE THE ESTIMATED REVENUE FOR EACH CATEGORY
select category, sum(discountedsellingprice * availablequantity) as total_revenue  from zepto
group by category
order by total_revenue;

--4.PRODUCTS WHERE MRP IS GREATER THAN 500 AND DISCOUNT IS LESS THAN 10%
select distinct name ,  mrp , discountpercent from zepto
where mrp > 500 and discountpercent < 10
order by mrp desc ,  discountpercent desc;

--5.TOP 5 CATEGORIES OFFERING HIGHEST AVG DISCOUNT PERCENT
select distinct category , ROUND(avg(discountpercent),2) as avg_disc_percent from zepto
group by category
order by avg_disc_percent DESC
LIMIT 5;

--6.PRICE PER GM FOR PRODUCTS ABOVE 100GM AND SORT BY BEST VALUE
select distinct name , weightingms ,discountedsellingprice , ROUND(discountedsellingprice/weightingms , 2) as price_per_gm 
from zepto
WHERE weightingms >=100
order by price_per_gm;

--7.GROUPING THE PRODUCTS INTO CATEGORIES LIKE LOW , MEDIUM , BULK
SELECT DISTINCT NAME , weightingms, 
CASE WHEN weightingms < 1000 THEN 'Low'
	 WHEN weightingms < 5000 THEN 'Medium'
	 ELSE 'Bulk'
END AS weight_category
FROM ZEPTO;

--8.CALCULATING TOTAL INVENTORY WEIGHT PER CATEGORY
select category , sum(weightingms * availableQuantity) as total_weight
from zepto
group by category
order by total_weight
