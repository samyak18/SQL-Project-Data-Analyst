create database project;
select * from `amazon (1)`; 
#Data Cleaning
#Checking null values
select OrderDate from `amazon (1)` where OrderDate is null;
select OrderID from `amazon (1)` where OrderID is null;
#Checking for duplicate values
select count(OrderID) from `amazon (1)`;
select count(DISTINCT OrderID) from `amazon (1)`;
select count(distinct OrderStatus) from `amazon (1)`;
SELECT OrderID, Category, Discount, COUNT(*) AS cnt
FROM `amazon (1)`
GROUP BY OrderID, Category, Discount
HAVING COUNT(*) > 1;

#checking data type of columns
describe `amazon (1)`;
#changing data type of order date
alter table `amazon (1)` modify OrderDate DATE;

#Final data check 
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT OrderID) AS unique_orders,
    SUM(TotalAmount) AS total_revenue
FROM `amazon (1)`;

#Total revenue
select round(sum(TotalAmount),1) as Total_Revenue from `amazon (1)`;

#Total orders
select count(OrderID) as Order_count from `amazon (1)` where OrderStatus = "Delivered";

#Total customers
select count(distinct CustomerID) as Customer_count from `amazon (1)`;

#Average order value
select round(avg(TotalAmount),0) as Average_order from `amazon (1)`;

#Total revenue by category
select category, round(sum(TotalAmount),0) as Total_revenue from `amazon (1)` where OrderStatus = "Delivered" group by Category;

#Total revenue by brand
select brand, round(sum(TotalAmount),0) as Total_revenue from `amazon (1)` where OrderStatus = "Delivered" group by brand;

#Monthly sales trend
Select date_format(OrderDate, '%M') as Month, round(sum(TotalAmount), 0) as Monthly_sales from `amazon (1)` where OrderStatus = "Delivered" group by Month;

#Top 10 products by revenue
select ProductID,ProductName, round(sum(TotalAmount), 0) as total_revenue from `amazon (1)` group by ProductID,ProductName order by Total_revenue DESC Limit 10;

#Top 10 products by quantity sold
select ProductID, ProductName, sum(Quantity) as Quantity_sold from `amazon (1)` group by ProductID, ProductName Order by Quantity_sold DESC limit 10;

#Products having low sales but high discounts
select ProductID, ProductName, round(sum(TotalAmount),0) as total_revenue, round(avg(Discount),2) as Discount_amount 
from `amazon (1)` group by ProductID, ProductName Having total_revenue < 90037318 and round(avg(Discount),2) > 0.07;

#Top 10 customers by revenue
select CustomerID, CustomerName, round(sum(TotalAmount), 0) as Total_revenue from `amazon (1)` group by CustomerID,CustomerName order by Total_revenue DESC limit 10;

#Repeated Customer count
select CustomerID, CustomerName,count(OrderID) as Order_count from `amazon (1)` group by CustomerID,CustomerName having order_count > 1;

#Customer lifetime value
SELECT CustomerID,CustomerName, round(SUM(TotalAmount),0) AS CLV
FROM `amazon (1)`
WHERE OrderStatus = "Delivered"
GROUP BY CustomerID,CustomerName;

#Orders placed by each payment method
select PaymentMethod,count(OrderID) as Order_count from `amazon (1)` where OrderStatus = "Delivered" group by PaymentMethod;

#Revenue by payment method
select paymentMethod, round(sum(TotalAmount),0) as total_revenue from `amazon (1)` where OrderStatus = "Delivered" group by PaymentMethod;

#Cancellation rate by payment method
select count(case When OrderStatus = "Cancelled" then 1 END) / count(OrderID) * 100 Cancellation_rate, PaymentMethod from `amazon (1)` group by PaymentMethod;

#Order status distribution
select OrderStatus, count(*) as order_count from `amazon (1)` group by OrderStatus;

#Revenue Loss due to Cancelled orders
select OrderStatus,round(sum(TotalAmount),0) as Revenue_lost from `amazon (1)` where OrderStatus = "Cancelled";

#Revenue by country
select Country, round(sum(TotalAmount),0) as total_revenue from `amazon (1)` group by Country;

#Top 10 cities by revenue
select City, round(sum(TotalAmount),0) as total_revenue from `amazon (1)` group by City order by total_revenue DESC Limit 10;

#Total discount given
select round(sum(Discount),0) as Total_discount from `amazon (1)`;

#Average discount percentage
SELECT 
    ROUND(AVG((Discount / TotalAmount) * 100), 2) AS avg_discount_percentage
FROM `amazon (1)`;

#Total tax collected 
select round(sum(tax),0) as Total_tax from `amazon (1)`;

#Top sellers by revenue
select SellerID, round(sum(TotalAmount),0) as total_revenue from `amazon (1)` group by SellerID order by total_revenue DESC;

#Top category per month by revenue
SELECT Month, Category, revenue
FROM (
    SELECT 
        DATE_FORMAT(OrderDate, '%M') AS month,
        Category,
        round(SUM(TotalAmount),0) AS revenue,
        RANK() OVER (PARTITION BY DATE_FORMAT(OrderDate, '%M') ORDER BY SUM(TotalAmount) DESC) AS rnk
    FROM `amazon (1)`
    GROUP BY month, Category
) t
WHERE rnk = 1;