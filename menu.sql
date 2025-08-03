--add new vehicle
exec AddNewVehicle('BR101','AC');
exec AddNewVehicle('BR102','NON-AC');
exec AddNewVehicle('BR103','AC');
select * from buses;

--add new drivers
exec AddNewDriver('DR101','Raj',9234832345);
exec AddNewDriver('DR102','Anant',8734582678);
exec AddNewDriver('DR103','Jojo',6543562678);
select * from drivers;

exec print_drivers_and_buses;

--add new customers
insert into customers values(100,'Kush','Goyal',8383023483);
insert into customers values(101,'Yash','Raj',7878023483);
insert into customers values(102,'Akhil','Sharma',8383854321);
insert into customers values(103,'Aryan','Kumar',7876543789);
select * from customers;

--procedure to add new trip
exec AddNewTrip('TRP101','Delhi','Shimla','10-May-2024','12-May-2024',2000,30);
exec AddNewTrip('TRP102','Delhi','Jammu','07-May-2024','09-May-2024',4000,30);
exec AddNewTrip('TRP103','Mumbai','Goa','12-May-2024','15-May-2024',4000,30);
exec AddNewTrip('TRP102','Delhi','Jammu','05-May-2024','06-May-2024',4000,30);
exec viewAllTrips;

--procedure to book
exec book_trip(100,'TRP102',5);
exec book_trip(101,'TRP102',2);
exec book_trip(101,'TRP101',7);
exec book_trip(101,'TRP103',1);
exec book_trip(103,'TRP102',10);

select * from bookings;
exec payment_method(1101,'CARD');
exec payment_method(1102,'UPI');
exec payment_method(1103,'NETBANKING');

select * from bookings;     
exec viewAllTrips;
select * from payments;     --trigger called for new payment record

--procedure to cancel booking
exec cancel_booking(1110);

select * from bookings;   
select * from payments;   --trigger called for delete payment record

--procedure to update trip status
--exec viewTripsStatus('UPCOMING');
exec viewAllTrips;
exec UPDATE_TRIP_STATUS;
exec viewAllTrips;
select * from assign;     --trigger to assign driver,bus
exec print_drivers_and_buses;

-- add reviews
exec AddNewReview(101, 'It was a good experience.');
exec AddNewReview(102, 'Very good services were provided');
exec AddNewReview(103, 'It was a bad experience.');
exec AddNewReview(101, 'The prices are good.');
exec AddNewReview(100, 'Somethings were bad.');
select * from reviews;

--show analysis of reviews
declare
gRev number;
bRev number;
percentage number;
badRev number;
begin
  gRev := goodReviews();
  bRev := badReviews();
  percentage := PrecentgoodReviews(gRev,bRev);
  DBMS_OUTPUT.PUT_LINE('Percentage of Good Reviews: ' || percentage || '%');
  IF gRev+bRev=0 THEN
    badRev:=0;
  ELSE
    badRev:=100-percentage;
  END IF;
  DBMS_OUTPUT.PUT_LINE('Percentage of Bad Reviews: ' || badRev || '%');
end;

--show loyal customers
exec find_loyal_customers;

select * from customers WHERE rownum between 2 and 3;





