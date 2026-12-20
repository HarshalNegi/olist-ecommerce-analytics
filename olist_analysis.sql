-- QUESTION 01: Overall Order Fulfilment

select
COUNT(order_id) 
AS total_orders,
COUNT(order_id) FILTER (WHERE order_status = 'delivered')
AS delivered_orders,
COUNT(order_id) FILTER (WHERE order_status = 'canceled')
AS canceled_orders,
COUNT(order_id) FILTER (WHERE order_status = 'unavailable')
AS unavailable_orders,
ROUND(COUNT(order_id) FILTER (WHERE order_status = 'delivered')*100.0/NULLIF(COUNT(order_id),0),2)  as fulfilment_percentage,
ROUND(COUNT(order_id) FILTER (WHERE order_status = 'canceled')*100.0/ NULLIF(COUNT(order_id),0),2)  as cancellation_percentage
from orders;


-- QUESTION 02: Geographical Order Performance
select 
COUNT(o.order_id) 
AS total_orders,
c.customer_state AS Customer_state,
COUNT(o.order_id) FILTER (WHERE order_status = 'delivered')
AS delivered_orders,
COUNT(o.order_id) FILTER (WHERE order_status = 'canceled')
AS canceled_orders,
COUNT(o.order_id) FILTER (WHERE order_status = 'unavailable')
AS unavailable_orders,
ROUND(COUNT(o.order_id) FILTER (WHERE order_status = 'delivered')*100.0/NULLIF(COUNT(o.order_id),0),2)  as fulfilment_percentage,
ROUND(COUNT(o.order_id) FILTER (WHERE order_status = 'canceled')*100.0/ NULLIF(COUNT(o.order_id),0),2)  as cancellation_percentage
from orders o
left join customers c
on
o.customer_id =c.customer_id
group by c.customer_state
HAVing COUNT(o.order_id) >= 500
ORDER BY fulfilment_percentage
ASC
;

-- QUESTION 03: Product category sales and freight efficiency

select 
p.product_category_name as product_category,
COUNT( DISTINCT o.order_id),
SUM(i.price) as total_merchandise_sales_value,
SUM(i.freight_value) as total_freight_value,
ROUND(SUM(i.freight_value)*100.0/NULLIF(SUM(i.price),0),2) as performance,
Case
     when ROUND(SUM(i.freight_value)*100.0/NULLIF(SUM(i.price),0),2) >=25 then'High'
	 when ROUND(SUM(i.freight_value)*100.0/NULLIF(SUM(i.price),0),2) >=15 then'Moderate'
	 ELSE
	 'Low'
	 END
	 AS
	 freight_classification
from products  p
left join order_items i
ON
p.product_id =i.product_id
left join orders o
ON
i.order_id = o.order_id
where o.order_status = 'delivered' AND p.product_category_name IS NOT NULL
Group by p.product_category_name
Having COUNT( DISTINCT o.order_id) >=100
order by performance desc
;

-- QUESTION 04: Delivery SLA Performance


SELECT
    COUNT(order_id) AS total_delivered_orders,

    COUNT(CASE
        WHEN CAST(order_delivered_customer_date AS DATE)
          <= CAST(order_estimated_delivery_date AS DATE)
        THEN 1 END) AS on_time_deliveries,

    COUNT(CASE
        WHEN CAST(order_delivered_customer_date AS DATE)
          > CAST(order_estimated_delivery_date AS DATE)
        THEN 1 END) AS late_deliveries,

    ROUND(
        COUNT(CASE
            WHEN CAST(order_delivered_customer_date AS DATE)
              <= CAST(order_estimated_delivery_date AS DATE)
            THEN 1 END)
        * 100.0 / NULLIF(COUNT(order_id), 0), 2
    ) AS on_time_percentage,

    ROUND(
        AVG(CAST(order_delivered_customer_date AS DATE) -
            CAST(order_purchase_timestamp AS DATE)), 2
    ) AS avg_delivery_days,

    ROUND(
        AVG(CAST(order_delivered_customer_date AS DATE) -
            CAST(order_estimated_delivery_date AS DATE))
        FILTER (WHERE CAST(order_delivered_customer_date AS DATE) >
                      CAST(order_estimated_delivery_date AS DATE)), 2
    ) AS avg_delay_days

FROM orders
WHERE order_status = 'delivered'
AND order_purchase_timestamp IS NOT NULL
AND order_delivered_customer_date IS NOT NULL
AND order_estimated_delivery_date IS NOT NULL
AND order_delivered_customer_date >= order_purchase_timestamp;



































