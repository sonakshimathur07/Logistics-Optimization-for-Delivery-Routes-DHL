## Project :- Logistics Optimization for Delivery Routes – DHL
## Task 1: Data Cleaning & Preparation 

-- create a database and use 
create database DHL_Project;
use DHL_Project;

select * from dhl_routes
limit 10;

select count(*) as total_dhl_routes
from dhl_routes;

describe dhl_routes;

-- change column name
alter table dhl_routes
rename column `ï»¿Route_ID` to Route_ID;

-- all tabes show
show tables;

-- table name with total records in each table
SELECT 'Orders' AS Table_Name, COUNT(*) AS Total_Records
FROM dhl_orders

UNION ALL

SELECT 'Shipments', COUNT(*)
FROM dhl_shipments

UNION ALL

SELECT 'Delivery Agents', COUNT(*)
FROM dhl_delivery_agents

UNION ALL

SELECT 'Routes', COUNT(*)
FROM dhl_routes

UNION ALL

SELECT 'Warehouses', COUNT(*)
FROM dhl_warehouses;


describe dhl_orders;
describe dhl_shipments;
describe dhl_delivery_agents;
describe dhl_routes;
describe dhl_warehouses;

-- duplicates shipment_id, order_id
select Shipment_ID, count(*) as cnt
from dhl_shipments
group by Shipment_ID
having count(*) > 1;

SELECT Order_ID, COUNT(*) AS cnt
FROM dhl_orders
GROUP BY Order_ID
HAVING COUNT(*) > 1;

-- Missing Delay_Hours
SELECT COUNT(*) AS missing_delay
FROM dhl_shipments
WHERE Delay_Hours IS NULL;

-- Ensure that no Delivery_Date occurs before Pickup_Date
SELECT Shipment_ID, Pickup_Date, Delivery_Date
FROM dhl_shipments
WHERE Delivery_Date < Pickup_Date;

-- Total shipments or unique orders
SELECT COUNT(*) AS total_shipments,
       COUNT(DISTINCT Order_ID) AS unique_orders
FROM dhl_shipments;

-- Route/warehouse mismatch 
SELECT SUM(s.Route_ID <> o.Route_ID) AS route_mismatch,
       SUM(s.Warehouse_ID <> o.Warehouse_ID) AS warehouse_mismatch
FROM dhl_shipments s
JOIN dhl_orders o 
ON s.Order_ID = o.Order_ID;

-- Format check 
SELECT Pickup_Date, Delivery_Date
FROM dhl_shipments
LIMIT 5;

-- Validate referential integrity between Orders, Routes, Warehouses, and Shipments.
SELECT s.Shipment_ID, s.Order_ID
FROM dhl_shipments s
LEFT JOIN dhl_orders o 
ON s.Order_ID = o.Order_ID
WHERE o.Order_ID IS NULL;

select s.Shipment_ID, s.Warehouse_Id
from dhl_shipments s
left join dhl_warehouses o
on s.Warehouse_ID = o.Warehouse_ID
Where o.Warehouse_ID is null;

select s.Shipment_ID, s.Route_Id
from dhl_shipments s
left join dhl_routes o
on s.Route_ID = o.Route_ID
Where o.Route_ID is null;

select s.Shipment_ID, s.Agent_Id
from dhl_shipments s
left join dhl_delivery_agents d
on s.Agent_ID = d.Agent_ID
Where d.Agent_ID is null;

select o.Order_ID, o.Route_Id
from dhl_orders o
left join dhl_routes r
on o.Route_ID = r.Route_ID
Where r.Route_ID is null;

select o.Order_ID, o.Warehouse_Id
from dhl_orders o
left join dhl_warehouses w
on o.Warehouse_ID = w.Warehouse_ID
Where w.Warehouse_ID is null;


## Task 2: Delivery Delay Analysis
-- Calculate delivery delay (in hours) for each shipment using Delivery_Date – Pickup_Date.

select Shipment_ID, Route_ID,
timestampdiff(minute, Pickup_Date, Delivery_Date)/60  as delivery_delay_hours
from dhl_shipments
order by delivery_delay_hours desc;

-- Find the Top 10 delayed routes based on average delay hours.
select Route_ID,
round(avg(timestampdiff(minute, Pickup_Date, Delivery_Date)/60),2) as avg_delay_hours
from dhl_shipments
group by Route_ID
order by avg_delay_hours desc
limit 10;

-- Use SQL window functions to rank shipments by delay within each Warehouse_ID.
select Shipment_ID, Warehouse_ID,
round(timestampdiff(minute,Pickup_Date, Delivery_Date)/60,2) as delay_hours,
rank() over(
partition by Warehouse_ID
order by timestampdiff(minute, Pickup_Date, Delivery_Date) desc
) delay_rank
from dhl_shipments
order by Warehouse_ID, delay_rank;

-- Identify the average delay per Delivery_Type (Express / Standard) to compare service-level efficiency.
select  o.Delivery_Type,
count(*) as total_shipments,
round(avg(timestampdiff(minute, Pickup_Date, Delivery_Date)/60),2) as avg_delay_hours
from dhl_shipments s
join dhl_orders o
on s.Order_ID = o.Order_ID
group by o.Delivery_Type
order by avg_delay_hours;

-- Task 3: Route Optimization Insights
-- Average transit time (in hours) across all shipments.
-- ● Average delay (in hours) per route.
-- ● Distance-to-time efficiency ratio = Distance_KM / Avg_Transit_Time_Hours.

select  r.Route_ID, r.Source_City, r.Destination_City, r.Distance_KM,
round(avg(timestampdiff(minute, s.Pickup_Date, s.Delivery_Date)/60),2) as avg_transit_hours,
round(avg(s.Delay_Hours),2) as avg_delay_hours,
round(r.Distance_KM/avg(timestampdiff(minute, s.Pickup_Date, s.Delivery_Date)/60),2) as efficiency_ratio
FROM dhl_shipments s
join dhl_routes r
on s.Route_ID = r.Route_ID
group by  r.Route_ID, r.Source_City, r.Destination_City, r.Distance_KM
order by efficiency_ratio;

-- Identify 3 routes with the worst efficiency ratio (lowest distance-to-time).
select  r.Route_ID, r.Source_City, r.Destination_City, r.Distance_KM,
round(avg(timestampdiff(minute, s.Pickup_Date, s.Delivery_Date)/60),2) as avg_transit_hours,
round(avg(s.Delay_Hours),2) as avg_delay_hours,
round(r.Distance_KM/avg(timestampdiff(minute, s.Pickup_Date, s.Delivery_Date)/60),2) as efficiency_ratio
FROM dhl_shipments s
join dhl_routes r
on s.Route_ID = r.Route_ID
group by  r.Route_ID, r.Source_City, r.Destination_City, r.Distance_KM
order by efficiency_ratio
limit 3;

-- Find routes with >20% of shipments delayed beyond expected transit time.
SELECT Route_ID,
       COUNT(*) AS total_shipments,
       SUM(Delivery_Date > Expected_Delivery_Date) AS delayed_shipments,
       ROUND(SUM(Delivery_Date > Expected_Delivery_Date) * 100 / COUNT(*), 2) AS delayed_percent
FROM dhl_shipments
GROUP BY Route_ID
HAVING delayed_percent > 20
ORDER BY delayed_percent DESC;

-- Recommend potential routes or hub pairs for optimization.
SELECT Route_ID, Delay_Reason,
       COUNT(*) AS shipments,
       ROUND(AVG(Delay_Hours), 2) AS avg_delay_hours
FROM dhl_shipments
WHERE Route_ID IN ('R003', 'R015', 'R008')
  AND Delay_Hours > 0
GROUP BY Route_ID, Delay_Reason
ORDER BY Route_ID, shipments DESC;

## Task 4: Warehouse Performance
-- Find the top 3 warehouses with the highest average delay in shipments dispatched.
select s.Warehouse_ID, w.City,
round(avg(Delay_Hours),2) as avg_delay_hours
from dhl_shipments s
join dhl_warehouses w
on s.Warehouse_ID = w.Warehouse_ID
group by s.Warehouse_ID, w.City
order by avg_delay_hours desc
limit 3;

-- Calculate total shipments vs delayed shipments for each warehouse.
select Warehouse_ID,
count(*) as total_shipments,
sum(Delivery_Date > Expected_Delivery_Date) as delayed_shipments
from dhl_shipments
group by Warehouse_ID;

-- Use CTEs to identify warehouses where average delay exceeds the global average delay.
WITH warehouse_avg AS (
    SELECT Warehouse_ID, AVG(Delay_Hours) AS avg_delay
    FROM dhl_shipments
    GROUP BY Warehouse_ID
),
global_avg AS (
    SELECT AVG(Delay_Hours) AS overall_delay
    FROM dhl_shipments
)
SELECT w.Warehouse_ID,
       ROUND(w.avg_delay, 2) AS avg_delay_hours,
       ROUND(g.overall_delay, 2) AS global_avg_hours
FROM warehouse_avg w
CROSS JOIN global_avg g
WHERE w.avg_delay > g.overall_delay
ORDER BY w.avg_delay DESC;

-- Rank all warehouses based on on-time delivery percentage.
select Warehouse_ID,
count(*) as total_shipments,
sum(Delivery_Date <= Expected_Delivery_Date) as on_time_shipments,
round(sum(Delivery_Date <= Expected_Delivery_Date) * 100 / COUNT(*), 2) AS on_time_percent,
rank() over(
ORDER BY SUM(Delivery_Date <= Expected_Delivery_Date) / COUNT(*) DESC
) as warehouse_rank
FROM dhl_shipments
GROUP BY Warehouse_ID
ORDER BY warehouse_rank;

## Task 5: Delivery Agent Performance
-- Rank delivery agents (per route) by on-time delivery percentage.
SELECT Route_ID, Agent_ID,
       COUNT(*) AS total_shipments,
       ROUND(SUM(Delivery_Date <= Expected_Delivery_Date) * 100 / COUNT(*), 2) AS on_time_percent,
       RANK() OVER (
           PARTITION BY Route_ID
           ORDER BY SUM(Delivery_Date <= Expected_Delivery_Date) / COUNT(*) DESC
       ) AS agent_rank
FROM dhl_shipments
GROUP BY Route_ID, Agent_ID
ORDER BY Route_ID, agent_rank;

-- Find agents whose on-time % is below 85%.
select s.Agent_ID, da.Agent_Name,
count(*) as total_shipments,
round(sum(s.Delivery_Date <= s.Expected_Delivery_Date)*100/count(*),2) as  on_time_percent
from dhl_shipments s
join dhl_delivery_agents da 
on s.Agent_ID = da.Agent_ID
group by s.Agent_ID, da.Agent_Name
having on_time_percent < 85
order by  on_time_percent;

-- Compare the average rating and experience (in years) of the top 5 vs bottom 5 agents using subqueries.
SELECT 'Top 5' AS agent_group,
       ROUND(AVG(a.Avg_Rating), 2) AS avg_rating,
       ROUND(AVG(a.Experience_Years), 2) AS avg_experience
FROM (SELECT Agent_ID
      FROM dhl_shipments
      GROUP BY Agent_ID
      ORDER BY SUM(Delivery_Date <= Expected_Delivery_Date) / COUNT(*) DESC, Agent_ID
      LIMIT 5) t
JOIN dhl_delivery_agents a ON t.Agent_ID = a.Agent_ID

UNION ALL

SELECT 'Bottom 5',
       ROUND(AVG(a.Avg_Rating), 2),
       ROUND(AVG(a.Experience_Years), 2)
FROM (SELECT Agent_ID
      FROM dhl_shipments
      GROUP BY Agent_ID
      ORDER BY SUM(Delivery_Date <= Expected_Delivery_Date) / COUNT(*), Agent_ID
      LIMIT 5) b
JOIN dhl_delivery_agents a ON b.Agent_ID = a.Agent_ID;

-- Suggest training or workload balancing strategies for low-performing agents based on insights.

-- All 50 agents were below 85% on-time, so I did not treat it as only an individual problem. 
-- Rating, experience and workload did not clearly explain the gap. I suggested improving route and weather planning first, 
-- then giving targeted training to agents with the lowest on-time percentage.

## Task 6: Shipment Tracking Analytics
-- For each shipment, display the latest status (Delivered, In Transit, or Returned) along with the latest Delivery_Date.
select Shipment_ID, Delivery_Status, Delivery_Date
from dhl_shipments
order by Delivery_Date desc;

-- Identify routes where the majority of shipments are still “In Transit” or “Returned”.
select Route_ID,
count(*) as total_shipments,
round(sum(Delivery_Status in ('In Transit','Returned')) * 100/ count(*),2) AS pending_percent
from dhl_shipments
group by Route_ID
having pending_percent > 50;

-- Find the most frequent delay reasons (if available in delay-related columns or flags).
SELECT Delay_Reason, COUNT(*) AS shipments
FROM dhl_shipments
WHERE Delay_Hours > 0
GROUP BY Delay_Reason
ORDER BY shipments DESC;

-- Identify orders with exceptionally high delay (>120 hours) to investigate potential bottlenecks.
SELECT Order_ID, Shipment_ID, Route_ID, Delay_Hours, Delay_Reason
FROM dhl_shipments
WHERE Delay_Hours > 120
ORDER BY Delay_Hours DESC;

## Task 7: Advanced KPI Reporting
-- Average Delivery Delay per Source_Country.
create table kpi_country_delay as 
select  r.Source_Country,
ROUND(AVG(s.Delay_Hours), 2) AS avg_delay_hours
FROM dhl_shipments s
JOIN dhl_routes r 
ON s.Route_ID = r.Route_ID
GROUP BY r.Source_Country;

select * from kpi_country_delay; 

-- On-Time Delivery % = (Total On-Time Deliveries / Total Deliveries) * 100.
CREATE TABLE kpi_on_time AS
SELECT COUNT(*) AS total_deliveries,
       SUM(CASE WHEN Delivery_Date <= Expected_Delivery_Date THEN 1 ELSE 0 END) AS on_time,
       ROUND(SUM(CASE WHEN Delivery_Date <= Expected_Delivery_Date THEN 1 ELSE 0 END) * 100 / COUNT(*), 2) AS on_time_percent
FROM dhl_shipments
WHERE Delivery_Status = 'Delivered';

select * from kpi_on_time; 

-- Average Delay (in hours) per Route_ID.
CREATE TABLE kpi_route_delay AS
SELECT Route_ID, ROUND(AVG(Delay_Hours), 2) AS avg_delay_hours
FROM dhl_shipments
GROUP BY Route_ID;

select * from kpi_route_delay;

-- Warehouse Utilization % = (Shipments_Handled / Capacity_per_day) * 100.
CREATE TABLE kpi_warehouse_util AS
SELECT w.Warehouse_ID, w.City,
       COUNT(s.Shipment_ID) AS shipments_handled,
       w.Capacity_per_day,
       ROUND(COUNT(s.Shipment_ID) * 100 / w.Capacity_per_day, 2) AS utilization_percent
FROM dhl_warehouses w
LEFT JOIN dhl_shipments s 
ON w.Warehouse_ID = s.Warehouse_ID
GROUP BY w.Warehouse_ID, w.City, w.Capacity_per_day;

select * from kpi_warehouse_util;