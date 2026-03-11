# Cab Booking Analytics Project

## Project Overview

This project analyzes a cab booking system using SQL and Excel to generate meaningful business insights.

The analysis focuses on revenue trends, ride demand patterns, driver performance, and ride completion rates. Advanced SQL concepts such as CTEs, window functions, ranking functions, and indexing were used to perform analytical queries.

An Excel dashboard was built to visualize key metrics including revenue trends, ride distribution, driver earnings, and cancellation rates.

---

## Dashboard Preview

<img width="1287" height="201" alt="KPI_Cards_Dashboard_1" src="https://github.com/user-attachments/assets/0adcbf1b-b54b-4f0c-a3ec-80ea4ea9254d" />
<img width="1113" height="606" alt="Dashboard_2" src="https://github.com/user-attachments/assets/9b6ba48f-0487-4b69-b709-b05302e34370" />
<img width="1124" height="634" alt="Dashboard_3" src="https://github.com/user-attachments/assets/e9fd2c17-c8f7-471b-8bf5-12d742bbc78a" />


---

## Tools Used

* SQL Server
* Microsoft Excel
* Pivot Tables
* Data Visualization

---

## Database Tables

The project uses the following tables:

* Users
* Drivers
* Rides
* Payments
* Locations
* Ride_Locations

---

## SQL Concepts Used

The analysis includes several important SQL concepts:

* Aggregations (SUM, COUNT, AVG)
* GROUP BY
* CASE statements
* CTE (Common Table Expressions)
* Window Functions

  * ROW_NUMBER
  * DENSE_RANK
  * LAG
* Date functions
* Indexes for performance optimization

---

## SQL Query Examples

### Monthly Revenue Trend

```sql
SELECT 
DATEFROMPARTS(YEAR(ride_date), MONTH(ride_date), 1) AS Month,
SUM(fare) AS Revenue
FROM rides
WHERE status = 'Completed'
GROUP BY  DATEFROMPARTS(YEAR(ride_date), MONTH(ride_date), 1)  
ORDER BY Month;
```

### Top Drivers by Earnings

```sql
SELECT 
driver_id,
SUM(fare) AS total_earning,
DENSE_RANK() OVER (ORDER BY SUM(fare) DESC) AS rank_position
FROM rides
WHERE status = 'Completed'
GROUP BY driver_id;
```

### Month-over-Month Revenue Growth

```sql
WITH Monthly_Data AS (
SELECT 
DATEFROMPARTS(YEAR(ride_date), MONTH(ride_date), 1) AS Month_Date,
SUM(fare) AS Monthly_Earning
FROM rides
WHERE status='Completed'
GROUP BY YEAR(ride_date), MONTH(ride_date)
),
Previous_Month_Cal AS (
SELECT *,
LAG(Monthly_Earning) OVER (ORDER BY Month_Date) AS Previous_Month_Earning
FROM Monthly_Data
)
SELECT
    Month_Date,
    Monthly_Earning,
    Previous_Month_Earning,
    Monthly_Earning - Previous_Month_Earning AS Difference,

    ROUND(
        CASE 
            WHEN Previous_Month_Earning IS NULL 
                 OR Previous_Month_Earning = 0
            THEN NULL
            ELSE (Monthly_Earning - Previous_Month_Earning) * 100.0
                 / Previous_Month_Earning
        END, 2
    ) AS Growth_Percentage

FROM Previous_Month_Cal
ORDER BY Month_Date;

```

---

## Dashboard Features

The Excel dashboard includes:

### KPI Cards

* Total Revenue
* Total Rides
* Completed Rides
* Cancellation Rate
* Average Fare

### Charts

* Monthly Revenue Trend
* Monthly Revenue Growth %
* Monthly Ride Count
* Top Drivers by Earnings
* City Ride Distribution
* Ride Status Distribution

---

## Key Insights

* Most rides are successfully completed with a relatively low cancellation rate.
* Revenue trends show variations across months indicating seasonal demand.
* A small group of drivers contributes a significant portion of the total revenue.
* Certain cities generate higher ride demand compared to others.
* Month-over-month growth highlights periods of both revenue increase and decline.

---

## Project Structure

Cab_Booking_SQL_Project

Database_Schema.sql
Sample_Data.sql
Business_Queries.sql

Excel_Dashboard.xlsx

Documentation.docx
README.md

---

## Purpose of the Project

This project demonstrates SQL analytical skills including:

* Data aggregation
* Window functions
* Ranking and trend analysis
* Business insight generation
* Dashboard creation using Excel

It showcases the ability to transform raw data into actionable insights using SQL and visualization tools.
