SELECT * FROM category;
SELECT * FROM products;
SELECT * FROM sales;
SELECT * FROM stores;
SELECT * FROM warranty;





--1.Find the number of stores in each country.
SELECT 
     country,
	 count(store_id) as total_stores
from stores
group by 1 
order by 2 desc



--2.Calculate the total number of units sold by each store.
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



--3.Identify how many sales occurred in December 2023.

SELECT 
     count(sale_id) as total_sale
from sales
where to_char(sale_date, 'MM-YYYY' ) = '12-2023'



--4.Determine how many stores have never had a warranty claim filed.
SELECT COUNT(*) FROM stores
where store_id NOT IN  (
                    SELECT  
					      distinct store_id
				    from sales as s
					right join warranty as w
					on s.sale_id = w.sale_id
                   );



--5.Calculate the percentage of warranty claims marked as "Pending".

select * from warranty

SELECT 
     ROUND
	      (COUNT(claim_id)/
		                  (select count(*) from warranty )::numeric 
		  * 100,
	2) as warranty_void_percentage

from warranty
where repair_status = 'Pending'


--6.Identify which store had the highest total units sold in the three year.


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




--7.Count the number of unique products sold in the three year.
select 
     count(distinct product_id)
from sales
where sale_date >= (current_date - interval '3 year')




--8.Find the average price of products in each category.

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



--9.How many warranty claims were filed in 2020?


SELECT 
    count(*) as warranty_claim 
from warranty
where EXTRACT(YEAR  from claim_date) = 2019






--10.For each store, identify the best-selling day based on highest quantity sold.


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


--11.Identify the least selling product in each country for each year based on total units sold.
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


--12.Calculate how many warranty claims were filed within 180 days of a product sale.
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





--13.Determine how many warranty claims were filed for products launched in the last three years.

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





--14.List the months in the last three years where sales exceeded 5,000 units in the USA.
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




--15.Identify the product category with the most warranty claims filed in the last three years.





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


--16.Determine the percentage chance of receiving warranty claims after each purchase for each country.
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




--17.Calculate the correlation between product price and warranty claims for products sold in the last five years, segmented by price range.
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



















































































