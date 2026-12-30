<img width="2560" height="1440" alt="image" src="https://github.com/user-attachments/assets/ebcfab49-cd36-4ebe-b04f-9378b0b48fcb" /># Logistics-Optimization-for-Delivery-Routes-DHL
DHL Logistics Delivery Analysis (MySQL)

SQL analysis of DHL shipment data to find where and why deliveries are delayed.

# Author: Sonakshi Mathur

# Tools
MySQL 8.0 and MySQL Workbench
Microsoft Excel (to convert source files to CSV)
Dataset
File	Table	Records
DHL_orders.xlsx	dhl_orders	300
DHL_Shipments_.xlsx	dhl_shipments	1,000
DHL_routes_.xlsx	dhl_routes	20
DHL_warehouses_.xlsx	dhl_warehouses	10
DHL_delivery_agents.xlsx	dhl_delivery_agents	50
How to run
Save each Excel file as CSV UTF-8, keeping dates as yyyy-mm-dd hh:mm:ss.
In Workbench, run CREATE DATABASE dhl_project;.
Import each CSV with the Table Data Import Wizard, using the table names above. Check that date columns are DATETIME.
Open DHL_Project.sql, run USE dhl_project;, then run the queries task by task.
Before re-running the KPI section, drop the existing kpi_ tables.
# Tasks
Data cleaning and preparation
Delivery delay analysis
Route optimization insights
Warehouse performance
Delivery agent performance
Shipment tracking analytics
KPI reporting

# SQL concepts used
Joins, GROUP BY, HAVING, CASE, subqueries, CTEs, window functions (RANK), and date functions (TIMESTAMPDIFF, DATE_FORMAT).

# Key findings
932 of 1,000 shipments missed the expected delivery date.
All 20 routes have more than 20% of shipments late.
Traffic is the most common delay reason (474 shipments).
Least efficient route: Singapore to Hong Kong (14.55 km per hour).
All 50 delivery agents are below 85% on-time.
On-time delivery among delivered shipments is 7.15%.
# Assumptions
Late means Delivery_Date > Expected_Delivery_Date.
Route and warehouse analysis uses the IDs in the shipments table, which often differ from the orders table.
Warehouse utilization compares total shipments with daily capacity, so it is only a relative measure.
