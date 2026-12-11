# Apple_Retail_Sales_analysis
Data analytics showcasing customer behavior using sql
## Project Overview

This project is designed to showcase advanced SQL querying techniques through the analysis of over 1 million rows of Apple retail sales data. The dataset includes information about products, stores, sales transactions, and warranty claims across various Apple retail locations globally. By tackling a variety of questions, from basic to complex, you'll demonstrate your ability to write sophisticated SQL queries that extract valuable insights from large datasets.



---

### What’s Included:
- **100 SQL Practice Problems**: Extensive coverage of major SQL topics for mastering concepts with real-world data.
- **20 Advanced SQL Queries**: Step-by-step solutions for complex queries, enhancing your skills in performance tuning and optimization.
- **5 Detailed Tables**: Comprehensive datasets with over 1 million rows, including sales, stores, product categories, products, and warranties.
- **Query Performance Tuning**: Learn to optimize queries for real-world data handling.
- **Portfolio-Ready Project**: Showcase your SQL expertise through large-scale data analysis.

### Why Choose This Project?
- **Hands-on Learning**: Practical experience with complex datasets and advanced business problem-solving.
- **Comprehensive Coverage**: Each table provides new opportunities to explore SQL concepts.
- **Exceptional Value**: For just **$9**, access 100 SQL problems, 20 advanced query solutions, and a real-world project.
- **Limited Offer**: Special price available for the **first 100 students**!

**Get the guided project/datasets here**: [Get the Project Datasets](https://topmate.io/zero_analyst/1237072)

## Database Schema

The project uses five main tables:

1. **stores**: Contains information about Apple retail stores.
   - `store_id`: Unique identifier for each store.
   - `store_name`: Name of the store.
   - `city`: City where the store is located.
   - `country`: Country of the store.

2. **category**: Holds product category information.
   - `category_id`: Unique identifier for each product category.
   - `category_name`: Name of the category.

3. **products**: Details about Apple products.
   - `product_id`: Unique identifier for each product.
   - `product_name`: Name of the product.
   - `category_id`: References the category table.
   - `launch_date`: Date when the product was launched.
   - `price`: Price of the product.

4. **sales**: Stores sales transactions.
   - `sale_id`: Unique identifier for each sale.
   - `sale_date`: Date of the sale.
   - `store_id`: References the store table.
   - `product_id`: References the product table.
   - `quantity`: Number of units sold.

5. **warranty**: Contains information about warranty claims.
   - `claim_id`: Unique identifier for each warranty claim.
   - `claim_date`: Date the claim was made.
   - `sale_id`: References the sales table.
   - `repair_status`: Status of the warranty claim (e.g., Paid Repaired, Warranty Void).

## Objectives

The project is split into three tiers of questions to test SQL skills of increasing complexity:


1. Find the number of stores in each country.
```sql
SELECT 
     country,
	 count(store_id) as total_stores
from stores
group by 1 
order by 2 desc
```
2. Calculate the total number of units sold by each store.
```sql
SELECT
     s.store_id,
	 st.store_name,
	 sum(s.quantity) as total_unit_sold
from sales as s
join 
stores as st
on
st.store_id = s.store_id
group by 1,2
order by 3 desc
```

3. Identify how many sales occurred in December 2023.
```sql

SELECT 
     count(sale_id) as total_sale
from sales
where to_char(sale_date, 'MM-YYYY' ) = '12-2023'
```

4. Determine how many stores have never had a warranty claim filed.
```sql
SELECT COUNT(*) FROM stores
where store_id NOT IN  (
                    SELECT  
					      distinct store_id
				    from sales as s
					right join warranty as w
					on s.sale_id = w.sale_id
                   );
```
5. Calculate the percentage of warranty claims marked as "Warranty Void".
```sql
select * from warranty

SELECT 
     ROUND
	      (COUNT(claim_id)/
		                  (select count(*) from warranty )::numeric 
		  * 100,
	2) as warranty_void_percentage

from warranty
where repair_status = 'Pending'

```

6. Identify which store had the highest total units sold in the last year.

```sql
SELECT
      s.store_id,
	  st.store_name,
	  sum(s.quantity)
from sales as s
join stores as st
on 
s.store_id = st.store_id
where sale_date >= (current_date - Interval '3 year')
group by 1, 2
order by 3 desc
limit 1;

```
7. Count the number of unique products sold in the last year.
```sql
select 
     count(distinct product_id)
from sales
where sale_date >= (current_date - interval '3 year')

```



8. Find the average price of products in each category.
```sql
SELECT 
     p.category_id,
	 c.category_name,
	 avg(p.price) as avg_price
from products as p
join category as c
on
p.category_id = c.category_id
group by 1,2
order by 3 desc
```
9. How many warranty claims were filed in 2020?
```sql

SELECT 
    count(*) as warranty_claim 
from warranty
where EXTRACT(YEAR  from claim_date) = 2019


```


10. For each store, identify the best-selling day based on highest quantity sold.
```sql
SELECT *
FROM
(
   SELECT 
         store_id,
		 TO_CHAR(sale_date, 'Day') as day_name,
		 sum(quantity) as total_unit_sold,
		 RANK() OVER(PARTITION BY store_id order by sum(quantity) desc) as rank
  from sales
  group by 1,2
) as t1
where rank = 1
```
### Medium to Hard (5 Questions)

11. Identify the least selling product in each country for each year based on total units sold.
```sql
with product_rank
AS
(
SELECT
     st.country,
	 p.product_name,
	 sum(s.quantity) as total_qty_sold,
	 rank() over(partition by st.country order by sum(s.quantity)) as rank
from sales as s
join 
stores as st
on 
s.store_id = st.store_id
join
products as p
on 
s.product_id = p.product_id
group by 1,2
)
select * from product_rank
where rank = 1

```

12. Calculate how many warranty claims were filed within 180 days of a product sale.
```sql
SELECT
    w.*,
	s.sale_date
from warranty as w
left join 
sales as s
on 
s.sale_id = w.sale_id
where 
w.claim_date - sale_date <= 180
```
13. Determine how many warranty claims were filed for products launched in the last two years.
```sql
SELECT 
      p.product_name,
	  count(w.claim_id) as no_claim,
	  count(s.sale_id)
from warranty as w
right join 
sales as s
on s.sale_id = w.sale_id
join products as p
on p.product_id = s.product_id
where p.launch_date >= CURRENT_DATE	- INTERVAL '3 years'
group by 1
having count(s.sale_id) >0
```
14. List the months in the last three years where sales exceeded 5,000 units in the USA.
```sql
SELECT 
      TO_CHAR(sale_date,'MM-YYYY') AS month,
	  sum(s.quantity) as total_unit_sold
from sales as s
join 
stores as st
on s.store_id = st.store_id
where 
     st.country = 'United States'
	 and
	 s.sale_date >= CURRENT_DATE - INTERVAL '3 YEAR'
GROUP BY 1
HAVING sum(s.quantity) > 5000

```
15. Identify the product category with the most warranty claims filed in the last three years.
```sql
SELECT
     c.category_name,
	 count(w.claim_id) as toatl_claims
from warranty as w
left join
sales as s
on
w.sale_id = s.sale_id
join products as p
on p.product_id = s.product_id
join 
category as c
on 
c.category_id = p.category_id
where w.claim_date >= CURRENT_date - INTERVAL '3 year'
group by 1

```
### Complex (5 Questions)


16. Determine the percentage chance of receiving warranty claims after each purchase for each country.
```sql
SELECT 
      country,
	  total_unit_sold,
	  total_claim,
	  coalesce(total_claim::numeric/total_unit_sold::numeric * 100, 0)
	  as risk
from
(select
       st.country,
	   sum(s.quantity) as total_unit_sold,
	   count(w.claim_id) as total_claim
from sales as s
join stores as st
on s.store_id = st.store_id
left join
warranty as w
on w.sale_id = s.sale_id
group by 1)t1
order by 4 desc

```
17. Calculate the correlation between product price and warranty claims for products sold in the last five years, segmented by price range.
```sql
SELECT
      p.price,
	  case 
	      when p.price < 500 then 'less expenses product'
		  when p.price between 500 and 1000 then 'mid range product'
		  else 'expensive product'
	end as price_segment,
	w.claim_id
from warranty as w
left join
sales as s
on w.sale_id = s.sale_id
join
products as p
on 
p.product_id = s.product_id
where claim_date >= current_date - INTERVAL '5 year'
```

- **Complex Joins and Aggregations**: Demonstrating the ability to perform complex SQL joins and aggregate data meaningfully.
- **Window Functions**: Using advanced window functions for running totals, growth analysis, and time-based queries.
- **Data Segmentation**: Analyzing data across different time frames to gain insights into product performance.
- **Correlation Analysis**: Applying SQL functions to determine relationships between variables, such as product price and warranty claims.
- **Real-World Problem Solving**: Answering business-related questions that reflect real-world scenarios faced by data analysts.


## Dataset

- **Size**: 1 million+ rows of sales data.
- **Period Covered**: The data spans multiple years, allowing for long-term trend analysis.
- **Geographical Coverage**: Sales data from Apple stores across various countries.

## Conclusion

By completing this project, you will develop advanced SQL querying skills, improve your ability to handle large datasets, and gain practical experience in solving complex data analysis problems that are crucial for business decision-making. This project is an excellent addition to your portfolio and will demonstrate your expertise in SQL to potential employers.

---
