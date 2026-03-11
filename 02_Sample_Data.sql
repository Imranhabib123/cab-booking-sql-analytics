
use NewCabBookingDB


INSERT INTO locations (city_name)
VALUES 
('Mumbai'),('Delhi'),('Bangalore'),('Hyderabad'),
('Pune'),('Chennai'),('Kolkata'),('Ahmedabad'),
('Jaipur'),('Lucknow');


INSERT INTO users (name, phone, city)
SELECT 
'User_' + CAST(number AS VARCHAR),
'9' + CAST(ABS(CHECKSUM(NEWID())) % 1000000000 AS VARCHAR),
CASE 
WHEN number % 3 = 0 THEN 'Mumbai'
WHEN number % 3 = 1 THEN 'Delhi'
ELSE 'Bangalore'
END
FROM master..spt_values
WHERE type='P' AND number BETWEEN 1 AND 300;



INSERT INTO drivers (name, phone, car_model, rating, city)
SELECT 
'Driver_' + CAST(number AS VARCHAR),
'8' + CAST(ABS(CHECKSUM(NEWID())) % 1000000000 AS VARCHAR),
CASE 
WHEN number % 3 = 0 THEN 'Swift'
WHEN number % 3 = 1 THEN 'WagonR'
ELSE 'Dzire'
END,
ROUND((RAND(CHECKSUM(NEWID()))*2)+3,1),
'Mumbai'
FROM master..spt_values
WHERE type='P' AND number BETWEEN 1 AND 120;



INSERT INTO rides (user_id, driver_id, fare, distance_km, ride_date, status)
SELECT
ABS(CHECKSUM(NEWID())) % 300 + 1,
ABS(CHECKSUM(NEWID())) % 120 + 1,
ABS(CHECKSUM(NEWID())) % 500 + 100,
ABS(CHECKSUM(NEWID())) % 20 + 1,
DATEADD(DAY,-ABS(CHECKSUM(NEWID()))%365,GETDATE()),
CASE 
WHEN ABS(CHECKSUM(NEWID())) % 6 = 0 THEN 'Cancelled'
ELSE 'Completed'
END
FROM master..spt_values
WHERE type='P' AND number BETWEEN 1 AND 5000;



INSERT INTO ride_locations (ride_id, pickup_location_id, drop_location_id)
SELECT
ride_id,
ABS(CHECKSUM(NEWID())) % 10 + 1,
ABS(CHECKSUM(NEWID())) % 10 + 1
FROM rides;



INSERT INTO payments (ride_id, payment_method, payment_status)
SELECT
r.ride_id,
CASE 
WHEN r.ride_id % 2 = 0 THEN 'Online'
ELSE 'Cash'
END,
CASE 
WHEN r.status='Completed' THEN 'Paid'
ELSE 'Pending'
END
FROM rides r;



SELECT name, definition
FROM sys.check_constraints
WHERE parent_object_id = OBJECT_ID('payments');



SELECT COUNT(*) FROM users As Usres;
SELECT COUNT(*) FROM drivers AS Drivers;
SELECT COUNT(*) FROM rides AS Rides;
SELECT COUNT(*) FROM payments AS Payments;
SELECT COUNT(*) FROM ride_locations AS Ride_Locations


