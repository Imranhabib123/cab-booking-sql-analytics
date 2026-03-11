
use NewCabBookingDB

-- All Business Queries as follows.

--1 Total Revenue (Only Completed Rides)

SELECT SUM(fare) AS total_revenue
FROM rides
WHERE status = 'Completed';

--2 Drivers Total Earning

select driver_id, sum(fare) AS Total_Earning
from rides
where status = 'Completed'
group by driver_id
order by driver_id;

--3 Total Rides

select status, count(*) AS Total_Rides
from rides
group by status;


--2 Monthly Revenue Calculation

select        --- it gives only month as a single number
YEAR(ride_date) AS Year,
MONTH(ride_date) AS Month,
Sum(fare) AS Revenue
from rides
where status = 'Completed'
group by YEAR(ride_date), MONTH(ride_date)
order by Year, Month;

select          --- it gives date as first date of each month
DATEFROMPARTS(YEAR(ride_date), MONTH(ride_date), 1) AS Month,
Sum(fare) AS Revenue
from rides
where status = 'Completed'
group by DATEFROMPARTS(YEAR(ride_date), MONTH(ride_date), 1)
order by Month;


--3 Driver wise monthly earning

select driver_id, YEAR(ride_date) AS Year , MONTH(ride_date) AS Month,
sum(fare) AS Monthly_Earning
from rides
where status = 'Completed'
group by driver_id, YEAR(ride_date), MONTH(ride_date)
order by driver_id, Year, Month;


-- Dashboard Friendly

select driver_id, DATEFROMPARTS(YEAR(ride_date), MONTH(ride_date), 1) AS Month,  -- Dashboard Friendly
sum(fare) AS Monthly_Earning
from rides
where status = 'Completed'
group by driver_id, DATEFROMPARTS(YEAR(ride_date), MONTH(ride_date), 1)
order by driver_id, Month;


--Using CTE

With Drivers_Monthly_Earning AS (   --Using CTE
select driver_id, YEAR(ride_date) AS Year, MONTH(ride_date) AS Month, sum(fare) AS Monthly_Earning
from rides
where status = 'Completed'
group by driver_id, YEAR(ride_date), MONTH(ride_date)
)

select * from Drivers_Monthly_Earning
order by driver_id, Year, Month;


--4 Running_Revenue

SELECT
ride_date,
SUM(fare) OVER(ORDER BY ride_date) AS running_revenue
FROM rides
WHERE status='Completed';


 --5 Calculate monthly revenue and show the running total over months.

with monthly_data AS (
			select YEAR(ride_date) AS year,
				   MONTH(ride_date) AS month,
				   sum(fare) AS Monthly_Revenue_MTD
				from rides
				where status = 'Completed'
				group by YEAR(ride_date), MONTH(ride_date)
)

select *,
	sum(Monthly_Revenue_MTD) over (order by year, month) AS Running_Total_YTD
	from monthly_data
	order by year, month;



--6 Month Over Month Growth Analysis	

WITH monthly_revenue AS
(
SELECT
YEAR(ride_date) AS year,
MONTH(ride_date) AS month,
SUM(fare) AS revenue
FROM rides
WHERE status='Completed'
GROUP BY YEAR(ride_date), MONTH(ride_date)
)

SELECT *,
revenue - LAG(revenue) OVER(ORDER BY year,month) AS revenue_growth
FROM monthly_revenue;


--7 Month Over Month Growth Percentage

with Monthly_Data AS (
		select YEAR(ride_date) AS Years, MONTH(ride_date) AS Months, sum(fare) AS Monthly_Earning
		from rides
		where status = 'Completed'
		group by YEAR(ride_date), MONTH(ride_date)
),

Previous_Month_Cal AS (
		select *,
			LAG(Monthly_Earning) over (order by Years, Months) AS Previous_Month_Earning
		from Monthly_Data
)

select	
		 Years,
		 Months,
		 Monthly_Earning,
		 Previous_Month_Earning,
		 Monthly_Earning - Previous_Month_Earning AS Difference,

		 Round(
				case when previous_month_earning IS NULL or previous_month_earning = 0
					Then NULL
					Else (Monthly_Earning - Previous_Month_Earning) * 100.0
					/ previous_Month_Earning END, 2) AS Growth_Percentage
				
from Previous_Month_Cal
order by Years, Months;

-------------------------------------------------------------------------------------------------------------

WITH Monthly_Data AS (     
    SELECT 
        DATEFROMPARTS(YEAR(ride_date), MONTH(ride_date), 1) AS Month_Date,   -- Better For Analytics
        SUM(fare) AS Monthly_Earning
    FROM rides
    WHERE status = 'Completed'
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



--8 Top 5 Drivers
SELECT TOP 5
driver_id,
SUM(fare) AS total_earning
FROM rides
WHERE status='Completed'
GROUP BY driver_id
ORDER BY total_earning DESC;


--With CTE

WITH Driver_Ranking AS (
    SELECT
        driver_id,
        SUM(fare) AS total_earnings,
        DENSE_RANK() OVER (ORDER BY SUM(fare) DESC) AS driver_rank
    FROM rides
    WHERE status = 'Completed'
    GROUP BY driver_id
)

SELECT *
FROM Driver_Ranking
WHERE driver_rank <= 5
ORDER BY driver_rank;



--9 Top Driver Ranking
SELECT
driver_id,
SUM(fare) AS Total_Earning,
DENSE_RANK() OVER(ORDER BY SUM(fare) DESC) AS rank_position
FROM rides
WHERE status='Completed'
GROUP BY driver_id;

SELECT
driver_id,
SUM(fare) AS Total_Earning,
RANK() OVER(ORDER BY SUM(fare) DESC) AS rank_position
FROM rides
WHERE status='Completed'
GROUP BY driver_id;


--10 Cancellation Rate
SELECT 
COUNT(CASE WHEN status='Cancelled' THEN 1 END)*100.0/COUNT(*) AS cancel_rate
FROM rides;

-- for Round figure
select
Round(
	(sum(case when status = 'Cancelled' Then 1 Else 0 END) * 100.00)
	/ count(*), 2) AS cancelled_percentage
from rides;


--11 User cancellation Rate Calculation

SELECT 
    user_id,
    COUNT(*) AS total_rides,
    SUM(CASE WHEN status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled_rides,
    ROUND(
        SUM(CASE WHEN status = 'Cancelled' THEN 1 ELSE 0 END) * 100.0 
        / COUNT(*), 2
    ) AS cancellation_percentage
FROM rides
GROUP BY user_id
ORDER BY cancellation_percentage DESC;


--12 Driver cancellation Rate Calculation
SELECT 
    driver_id,
    COUNT(*) AS total_rides,
    SUM(CASE WHEN status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled_rides,
    ROUND(
        SUM(CASE WHEN status = 'Cancelled' THEN 1 ELSE 0 END) * 100.0 
        / COUNT(*), 2
    ) AS cancellation_percentage
FROM rides
GROUP BY driver_id
ORDER BY cancellation_percentage DESC;



--13 Drivers Above City Average

with driver_data AS (
		select *,
				AVG(rating) over (partition by city) AS city_avg
		from drivers
)
select *
from driver_data
where rating > city_avg


--14 Drivers whose Monthly Earning is greater that monthly average

WITH Driver_Monthly_Earnings AS (
    SELECT
        driver_id,
        DATEFROMPARTS(YEAR(ride_date), MONTH(ride_date), 1) AS Month_Date,
        SUM(fare) AS Monthly_Earning
    FROM rides
    WHERE status = 'Completed'
    GROUP BY driver_id, YEAR(ride_date), MONTH(ride_date)
),

Monthly_Avg AS (
    SELECT *,
           AVG(Monthly_Earning) OVER (PARTITION BY Month_Date) AS Monthly_Average
    FROM Driver_Monthly_Earnings
)

SELECT *
FROM Monthly_Avg
WHERE Monthly_Earning > Monthly_Average
ORDER BY Month_Date, Monthly_Earning DESC;

--15 Show the latest completed ride for each driver.

with Ranked AS (
		select *,
			ROW_NUMBER() over (partition by driver_id order by ride_date DESC) AS Rn
		from rides
		where status = 'Completed'
)
select *
from Ranked
where Rn = 1;

--16 Show latest ride of every user (by using ROW_NUMBER)
with ranked_rides AS (
		select *,
		ROW_NUMBER() over (partition by user_id order by ride_date DESC, ride_id DESC) AS rn

		from rides
		where status = 'Completed'
)
select *
from ranked_rides
where rn = 1


--17 Show the second latest ride for each user

with Ranked AS (
		select *,
			ROW_NUMBER() over (partition by user_id order by ride_date DESC,ride_id DESC) AS RN
		from rides
		where status = 'Completed'
)
select *
from Ranked
where RN = 2;


--18 For each month, show the ride with the highest fare.

WITH Ranked_Ride AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY YEAR(ride_date), MONTH(ride_date)
            ORDER BY fare DESC
        ) AS Rnk
    FROM rides 
    WHERE status = 'Completed'
)
SELECT *
FROM Ranked_Ride
WHERE Rnk = 1
ORDER BY ride_date;


--19 to showing oldest and latest ride in one single row

SELECT    
    u.user_id,
    u.name,
    MIN(r.ride_date) AS first_ride_date,
    MAX(r.ride_date) AS last_ride_date
FROM rides r
JOIN users u
    ON r.user_id = u.user_id
WHERE r.status = 'Completed'
GROUP BY u.user_id, u.name
ORDER BY u.user_id;


--20 For each driver, show: Total rides, Completed rides, Cancelled rides, Completion percentage

select driver_id, count(*) AS Total_Rides,

sum(case when status = 'Completed' Then 1 Else 0 END) AS Completed_Rides,

sum(case when status = 'Cancelled' Then 1 Else 0 END) AS Cancelled_Rides,

ROUND(sum(case when status = 'Completed' Then 1 Else 0 END) *  100.0 / count(*),2) AS Completion_Percentage

from rides
group by driver_id
order by driver_id

-- with driver name

select d.driver_id, d.name, count(*) AS Total_Rides,

	sum(case when status = 'Completed' Then 1 Else 0 End) AS Completed_Rides,

	sum(case when status = 'Cancelled' Then 1 Else 0 End) AS Cancelled_Rides,

	ROUND(sum(case when status = 'Completed' Then 1 Else 0 End) * 100.00 
				/ count(*),2) AS Completion_Percentage

from rides r JOIN drivers d
on r.driver_id = d.driver_id
group by d.driver_id, d.name
order by d.driver_id, d.name;


--21 For each month, show: Total rides, Total revenue, Average fare.

select YEAR(ride_date) AS year,
	   MONTH(ride_date) AS month,
	   count(*) AS Total_Rides, sum(fare) AS Total_Revenue, avg(fare) AS Average_Fare
from rides
where status = 'Completed'
group by YEAR(ride_date), MONTH(ride_date)
order by YEAR(ride_date), MONTH(ride_date);

--22 City wise ride count(Pickup Based)

select l.city_name, count(r.ride_id) As total_rides
from rides r JOIN ride_locations rl on r.ride_id = rl.ride_id
JOIN locations l on rl.pickup_location_id = l.location_id
group by l.city_name
order by total_rides DESC;

--23 Top 1 city mostly used
SELECT TOP 1
       l.city_name,
       COUNT(*) AS total_rides
FROM ride_locations rl
JOIN locations l 
    ON rl.pickup_location_id = l.location_id
GROUP BY l.city_name
ORDER BY total_rides DESC;


--24 Users Total Spent

select u.user_id, u.name AS user_name, sum(r.fare) AS total_spent
from users u JOIN rides r on u.user_id = r.user_id
where r.status = 'completed'
group by u.user_id, u.name
order by total_spent DESC


--25 driver who earned the highest total revenue.

select Top 1 driver_id, sum(fare) AS Highest_Revenue
from rides
where status = 'Completed'
group by driver_id
order by Highest_Revenue DESC;


--26 Monthly Ride Count

SELECT 
DATEFROMPARTS(YEAR(ride_date), MONTH(ride_date),1) AS Month,
COUNT(*) AS Total_Rides
FROM rides
GROUP BY YEAR(ride_date), MONTH(ride_date)
ORDER BY Month;





