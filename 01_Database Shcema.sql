create database NewCabBookingDB

use NewCabBookingDB

create table users
(
	user_id INT Primary Key IDENTITY(1,1),
	name varchar(100) NOT NULL,
	phone varchar(15) NOT NULL Unique,
	city varchar(50),
	created_at DATETIME DEFAULT GETDATE()
);

create table drivers
(
	driver_id INT PRIMARY KEY IDENTITY(1,1),
	name varchar(100) NOT NULL,
	phone varchar(15) NOT NULL Unique,
	car_model varchar(50),
	rating DECIMAL(2,1),
	city varchar(50)
);

create table locations
(
	location_id INT PRIMARY KEY IDENTITY(1,1),
	city_name varchar(100) NOT NULL unique
);

create table rides
(
	ride_id INT PRIMARY KEY IDENTITY(1,1),
	user_id INT NOT NULL,
	driver_id INT NOT NULL,
	fare DECIMAL(10,2),
	distance_Km DECIMAL(5,2),
	ride_date DATETIME,
	status varchar(20) DEFAULT 'Completed',

	constraint FK_rides_user foreign key (user_id) references users (user_id),

	constraint FK_rides_drivers foreign key (driver_id) references drivers (driver_id),

	constraint CHK_status check (status IN ('Completed','Cancelled'))
);

create table payments
(
	payment_id INT PRIMARY KEY IDENTITY(1,1),
	ride_id INT unique,
	payment_method varchar(20),
	payment_status varchar(20),

	constraint FK_payments_rides foreign key (ride_id) references rides (ride_id),
	
	constraint chk_payments_method check (payment_method IN ('Cash','Online')),

	constraint chk_payment_status check (payment_status IN ('Paid','Pending'))
);

create table ride_locations
(
	ride_id INT PRIMARY KEY,
	pickup_location_id INT NOT NULL,
	drop_location_id INT NOT NULL,

	constraint FK_rl_ride foreign key (ride_id) references rides (ride_id),

	constraint FK_rl_pickup foreign key (pickup_location_id) references locations (location_id),

	constraint FK_rl_drop foreign key (drop_location_id) references locations (location_id)
);


-------Indexes For Performance Optimization--------

create NONCLUSTERED INDEX idx_rides_driver_date
on rides(driver_id, ride_date);

create NONCLUSTERED INDEX idx_rides_status_date
on rides(status, ride_date);

create NONCLUSTERED INDEX idx_rides_user
on rides(user_id);

create NONCLUSTERED INDEX idx_ride_locations_pickup
on ride_locations(pickup_location_id)

create NONCLUSTERED INDEX idx_rides_revenue
on rides(status, ride_date)
INCLUDE (fare);


EXEC sp_helpindex rides;



select * from users
select * from drivers
select * from rides
select * from locations
select * from payments
select * from ride_locations


drop table users
drop table drivers
drop table rides
drop table locations
drop table payments
drop table ride_locations