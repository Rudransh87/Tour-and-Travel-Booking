--create tables
CREATE TABLE CUSTOMERS (
  C_ID NUMBER PRIMARY KEY,
  FIRST_NAME VARCHAR2(10) NOT NULL,
  LAST_NAME VARCHAR2(10) NOT NULL,
  PHONE NUMBER NOT NULL
);

CREATE TABLE TRIPS (
  TRIP_ID VARCHAR(10) PRIMARY KEY,
  SRC VARCHAR2(10) NOT NULL,
  DEST VARCHAR2(10) NOT NULL,
  START_DATE DATE NOT NULL,
  END_DATE DATE NOT NULL,
  PRICE NUMBER NOT NULL,
  SEATS_AVAILABLE NUMBER NOT NULL
);

CREATE TABLE TRIP_STATS(
    SNO NUMBER PRIMARY KEY,
    TRIP_ID VARCHAR(10),
    STATUS VARCHAR2(15) NOT NULL,
    FOREIGN KEY (TRIP_ID) REFERENCES TRIPS(TRIP_ID)
);


CREATE TABLE ASSIGN(
    SNO NUMBER PRIMARY KEY,
    TRIP_ID VARCHAR(10),
    BUS_NO VARCHAR(10),
    DRIVER_ID VARCHAR(10),
    FOREIGN KEY (TRIP_ID) REFERENCES TRIPS(TRIP_ID),
    FOREIGN KEY (BUS_NO) REFERENCES BUSES(BUS_NO),
    FOREIGN KEY (DRIVER_ID) REFERENCES DRIVERS(DRIVER_ID)
);

CREATE TABLE BUSES (
  BUS_NO VARCHAR2(10) PRIMARY KEY,
  BUS_TYPE VARCHAR2(10) NOT NULL,
  AVAILABLE VARCHAR2(2) NOT NULL,
  CONSTRAINT CHECK_AVAIL CHECK (AVAILABLE IN('Y','N')),
  CONSTRAINT B_TYPE CHECK (BUS_TYPE IN('AC','NON-AC'))
);

CREATE TABLE DRIVERS (
  DRIVER_ID VARCHAR2(10) PRIMARY KEY,
  D_NAME VARCHAR2(10) NOT NULL,
  PHONE NUMBER NOT NULL,
  AVAILABLE VARCHAR2(2) NOT NULL,
  CONSTRAINT CHECK_AVAIL1 CHECK (AVAILABLE IN('Y','N'))
);

CREATE TABLE BOOKINGS (
  B_ID NUMBER PRIMARY KEY,
  C_ID NUMBER NOT NULL,
  TRIP_ID VARCHAR(10) NOT NULL,
  B_DATE DATE NOT NULL,
  SEATS NUMBER NOT NULL,
  STATUS VARCHAR2(10) NOT NULL,
  FOREIGN KEY (C_ID) REFERENCES CUSTOMERS(C_ID),
  FOREIGN KEY (TRIP_ID) REFERENCES TRIPS(TRIP_ID)
);

CREATE TABLE PAYMENTS (
  PAY_ID NUMBER PRIMARY KEY,
  B_ID NUMBER NOT NULL,
  AMOUNT NUMBER NOT NULL,
  PAY_METHOD VARCHAR2(10),
  FOREIGN KEY (B_ID) REFERENCES BOOKINGS(B_ID) ON DELETE CASCADE,
  CONSTRAINT PAY_TYPE CHECK (PAY_METHOD IN('CARD','NETBANKING','UPI'))
);

CREATE TABLE REVIEWS (
  R_ID NUMBER PRIMARY KEY,
  C_ID NUMBER NOT NULL,
  COMMENTS VARCHAR2(40) NOT NULL,
  FOREIGN KEY (C_ID) REFERENCES CUSTOMERS(C_ID)
);

--sequence to automatically allocate a number(artificial key)
--booking id
CREATE SEQUENCE seq_1 
   INCREMENT BY 1 START WITH 1101 
   MAXVALUE 1500 MINVALUE 0 
   NOCYCLE;
   
--assign id/trip_stats sno
CREATE SEQUENCE seq_2 
   INCREMENT BY 1 START WITH 1 
   MAXVALUE 200 MINVALUE 0 
   NOCYCLE;

--pay/review id/
CREATE SEQUENCE seq_3
   INCREMENT BY 1 START WITH 1
   MAXVALUE 190 MINVALUE 0 
   NOCYCLE;
   
--booking procedure
CREATE OR REPLACE PROCEDURE BOOK_TRIP (cust IN NUMBER,trip IN VARCHAR2,seat_book IN NUMBER) IS
    less_seats EXCEPTION;
    not_upcoming EXCEPTION;
    seat_rem NUMBER;
    book_id NUMBER;
    stats VARCHAR2(20);
    left_s NUMBER;
BEGIN
    SELECT seats_available INTO seat_rem
    FROM TRIPS
    WHERE trip_id = trip;
  
    SELECT status INTO stats
    FROM TRIP_STATS
    WHERE trip_id=trip;

    IF stats='UPCOMING' THEN
        IF seat_rem >= seat_book THEN
            left_s:=seat_rem-seat_book;
            book_id:=seq_1.NEXTVAL;
            INSERT INTO BOOKINGS (b_id,c_id,trip_id, b_date, seats, status)
            VALUES (book_id,cust,trip,SYSDATE,seat_book,'BOOKED');
        
            UPDATE TRIPS
            SET seats_available = left_s
            WHERE trip_id = trip;
            
            dbms_output.put_line('Your booking id is: '|| book_id);
            dbms_output.put_line('Trip ID '||trip||' seats reduced to '||left_s);
        ELSE
            RAISE less_seats;
        END IF;     
    ELSE
        RAISE not_upcoming;
    END IF;
EXCEPTION
  WHEN not_upcoming THEN
    RAISE_APPLICATION_ERROR(-20006, 'Not an upcoming trip.');
  WHEN less_seats THEN
    RAISE_APPLICATION_ERROR(-20001, 'Not enough seats available for this trip.');
WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20001, 'An error occurred while booking the trip.');
END;

-- procedure cancel booking
CREATE OR REPLACE PROCEDURE CANCEL_BOOKING (book_id IN NUMBER) IS
  seat_book NUMBER;
  stats VARCHAR2(15);
  already_cancel EXCEPTION;
BEGIN
  SELECT seats,status INTO seat_book,stats
  FROM BOOKINGS
  WHERE b_id = book_id;

  IF stats='BOOKED' THEN
      UPDATE BOOKINGS
      SET status = 'CANCELLED'
      WHERE b_id = book_id;
    
      UPDATE TRIPS
      SET seats_available = seats_available + seat_book
      WHERE trip_id = (SELECT trip_id FROM BOOKINGS WHERE b_id = book_id);
  ELSE
      RAISE already_cancel;
  END IF;
  dbms_output.put_line('Your booking '|| book_id ||' is cancelled and payment refunded');
  
EXCEPTION
  WHEN already_cancel THEN
    RAISE_APPLICATION_ERROR(-20001, 'Booking already cancelled.');
    WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20001, 'Invalid booking id.');
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20001, 'An error occurred while cancelling the booking.');
END;

--procedure add trip
CREATE OR REPLACE PROCEDURE AddNewTrip (trip IN VARCHAR2,s_loc IN VARCHAR2,e_loc IN VARCHAR2,
s_date IN DATE,e_date IN DATE,rate IN NUMBER,seat_rem IN NUMBER) IS
error1 exception;
BEGIN
   IF e_date<=sysdate THEN
    raise error1;
  END IF;
   INSERT INTO trips (trip_id,src,dest,start_date,end_date,price,seats_available)
   VALUES (trip,s_loc,e_loc,s_date,e_date,rate,seat_rem);
   
   INSERT INTO trip_stats(sno,trip_id,status)
   VALUES (seq_2.NEXTVAL,trip,'UPCOMING');
   
   dbms_output.put_line('New trip successfully added');
  
EXCEPTION
WHEN DUP_VAL_ON_INDEX THEN
    RAISE_APPLICATION_ERROR(-20004, 'Trip with same ID already exists');
WHEN error1 THEN
    RAISE_APPLICATION_ERROR(-20004, 'Trip with invalid timings ');
WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20002, 'An error occurred while adding new trip.');
END;

--add buses
CREATE OR REPLACE PROCEDURE AddNewVehicle (b_no IN VARCHAR2,b_type IN VARCHAR2) IS
BEGIN
   INSERT INTO BUSES (bus_no,bus_type,available) 
   VALUES (b_no,b_type,'Y');
   
   dbms_output.put_line('New bus added');
  
EXCEPTION
  WHEN DUP_VAL_ON_INDEX THEN
    RAISE_APPLICATION_ERROR(-20003, 'Bus with same ID already exists');
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20005, 'An error occurred while adding new bus.');
END;

--add driver
CREATE OR REPLACE PROCEDURE AddNewDriver (d_id IN VARCHAR2,driver_name IN VARCHAR2,p IN NUMBER) IS
BEGIN
   INSERT INTO drivers (driver_id,d_name,phone,available)
   VALUES (d_id,driver_name,p,'Y');
   dbms_output.put_line('New driver added');
EXCEPTION
  WHEN DUP_VAL_ON_INDEX THEN
    RAISE_APPLICATION_ERROR(-20003, 'Driver with same ID already exists');
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20005, 'An error occurred while adding new driver.');
END;

--add review
CREATE OR REPLACE PROCEDURE AddNewReview(customer_id IN NUMBER,comm IN VARCHAR2) IS
    review_id NUMBER;
BEGIN
    review_id:=seq_3.NEXTVAL;
   INSERT INTO reviews (r_id,c_id,comments) 
   VALUES (review_id,customer_id,comm);
   
   dbms_output.put_line('Thanks for the review.');
  
EXCEPTION
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20005, 'Try again after some time');
END;

--update trip status
CREATE OR REPLACE PROCEDURE UPDATE_TRIP_STATUS IS
cursor c1 is select trip_id from trips where start_date<=sysdate and end_date>sysdate;
cursor c2 is select trip_id from trips where end_date<=sysdate;
BEGIN
FOR rec in c1 LOOP
      UPDATE TRIP_STATS
      SET status = 'ONGOING'
      WHERE trip_id=rec.trip_id;
      
      dbms_output.put_line('Trip with ID '||rec.trip_id||' has started');
END LOOP;
FOR rec2 in c2 LOOP
      UPDATE TRIP_STATS
      SET status = 'COMPLETED'
      WHERE trip_id=rec2.trip_id;
      
      dbms_output.put_line('Trip with ID '||rec2.trip_id||' has completed');
END LOOP;
END;

CREATE OR REPLACE PROCEDURE UPDATE_TRIP_STATUS IS
cursor c1 is select trip_id from trips where start_date<=sysdate and end_date>sysdate;
BEGIN
FOR rec in c1 LOOP
      UPDATE TRIP_STATS
      SET status = 'ONGOING'
      WHERE trip_id=rec.trip_id; 
      dbms_output.put_line('Trip with ID '||rec.trip_id||' has started');
END LOOP;
END;

--update payment method
CREATE OR REPLACE PROCEDURE payment_method(book_id IN NUMBER,pay_type IN VARCHAR2) IS
BEGIN
  UPDATE PAYMENTS
  SET pay_method=UPPER(pay_type)
  WHERE b_id=book_id;
  
EXCEPTION
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20008, 'Invalid payment option');
END;

-- function returns count of good reviews
CREATE OR REPLACE FUNCTION goodReviews RETURN NUMBER IS
  CURSOR c IS SELECT * FROM Reviews WHERE comments LIKE '%good%';
  rc c%ROWTYPE;
  cnt NUMBER := 0;
BEGIN
  FOR rc IN c LOOP
    cnt := cnt + 1;
  END LOOP;
  RETURN cnt;
END;

-- function returns count of bad reviews
CREATE OR REPLACE FUNCTION badReviews RETURN NUMBER IS
  CURSOR c IS SELECT * FROM Reviews WHERE comments LIKE '%bad%';
  rc c%ROWTYPE;
  cnt NUMBER := 0;
BEGIN
  FOR rc IN c LOOP
    cnt := cnt + 1;
  END LOOP;
  RETURN cnt;
END;
/

-- function returns percentage of good reviews
CREATE OR REPLACE FUNCTION PrecentgoodReviews(gRev in number, bRev in number) RETURN NUMBER is
  totalRev NUMBER;
  percentage NUMBER;
BEGIN
  totalRev := gRev + bRev;
  IF totalRev > 0 THEN
    percentage := (gRev / totalRev) * 100;
  ELSE
    percentage := 0;
  END IF;
  return percentage;
END;

--procedure to find loyal customers
CREATE OR REPLACE PROCEDURE find_loyal_customers
IS
  CURSOR c_loyal_customers IS
    SELECT c.first_name || ' ' || c.last_name AS customer_name
    FROM customers c
    WHERE c.c_id IN (SELECT b.c_id
                     FROM bookings b
                     WHERE b.status <> 'CANCELLED'
                     GROUP BY b.c_id
                     HAVING COUNT(*) > 2);

  v_customer_name REVIEWS.COMMENTS%TYPE;
BEGIN
  FOR c IN c_loyal_customers
  LOOP
    DBMS_OUTPUT.PUT_LINE('Loyal Customer: ' || c.customer_name);
    DBMS_OUTPUT.PUT_LINE('-----------------------------------');
  END LOOP;
EXCEPTION
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20008, 'Try again later');
END find_loyal_customers;

-- Show all drivers and buses
CREATE OR REPLACE PROCEDURE print_drivers_and_buses AS
  CURSOR driver_cursor IS
    SELECT DRIVER_ID, D_NAME, PHONE, AVAILABLE
    FROM DRIVERS;
  CURSOR bus_cursor IS
    SELECT BUS_NO, BUS_TYPE, AVAILABLE
    FROM BUSES;

BEGIN
  FOR driver_rec IN driver_cursor LOOP
    DBMS_OUTPUT.PUT_LINE('Driver ID: ' || driver_rec.DRIVER_ID);
    DBMS_OUTPUT.PUT_LINE('Driver Name: ' || driver_rec.D_NAME);
    DBMS_OUTPUT.PUT_LINE('Driver Phone: ' || driver_rec.PHONE);
    DBMS_OUTPUT.PUT_LINE('Driver Available: ' || driver_rec.AVAILABLE);
    DBMS_OUTPUT.PUT_LINE('-----------------------------------');
  END LOOP;

  FOR bus_rec IN bus_cursor LOOP
    DBMS_OUTPUT.PUT_LINE('Bus No: ' || bus_rec.BUS_NO);
    DBMS_OUTPUT.PUT_LINE('Bus Type: ' || bus_rec.BUS_TYPE);
    DBMS_OUTPUT.PUT_LINE('Bus Available: ' || bus_rec.AVAILABLE);
    DBMS_OUTPUT.PUT_LINE('-----------------------------------');
  END LOOP;

EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20008, 'No drivers/buses');
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20008, 'Some error, try again later');
END;

--procedure to view trip acc. to status
create or replace procedure viewTripsStatus(stat in varchar) as
  cursor c is select * from Trips;
  rc c%ROWTYPE;
  cursor c_stats is select * from Trip_Stats;
  rc_stats c_stats%ROWTYPE;
begin
  for rc in c loop
    for rc_stats in c_stats loop
      if rc.trip_id = rc_stats.trip_id then
        if rc_stats.status=stat then
        		dbms_output.put_line('Trip from ' || rc.src || ' to ' || rc.dest ||
        	                     ', Starting at ' || rc.start_date ||
                             	', ending at ' || rc.end_date ||
                            	 ', Status: ' || rc_stats.status);
        		dbms_output.put_line('--------------------------------------------------------------------------------');
        	exit; -- like a break statement
	end if;
      end if;
    end loop;
  end loop;
end;

-- view all trips
create or replace procedure viewAllTrips as
  cursor c is select * from Trips;
  rc c%ROWTYPE;
  cursor c_stats is select * from Trip_Stats;
  rc_stats c_stats%ROWTYPE;
begin
  for rc in c loop
    for rc_stats in c_stats loop
      if rc.trip_id = rc_stats.trip_id then
        dbms_output.put_line('Trip from ' || rc.src || ' to ' || rc.dest ||
                             ', Starts at ' || rc.start_date ||
                             ', ends at ' || rc.end_date ||
                             ', price/person: ' || rc.price ||
                             ', Seats: ' || rc.seats_available ||
                             ', Status: ' || rc_stats.status);
        dbms_output.put_line('--------------------------------------------------------------------------------');
        exit; -- like a break statement
      end if;
    end loop;
  end loop;
end;

--trigger assign vehicle,driver
CREATE OR REPLACE TRIGGER ASSIGN_VEHICLE_DRIVER
AFTER UPDATE OF status ON TRIP_STATS
FOR EACH ROW
WHEN (NEW.status = 'ONGOING' AND OLD.status = 'UPCOMING')
DECLARE
  bus_id VARCHAR2(10);
  d_id VARCHAR2(10);
  t_id VARCHAR2(10);
BEGIN
  t_id:=:NEW.trip_id;
 
  SELECT bus_no INTO bus_id FROM buses
  WHERE available='Y' and ROWNUM=1;
  
  SELECT driver_id INTO d_id FROM drivers
  WHERE available='Y' and ROWNUM=1;

  INSERT INTO ASSIGN (sno,trip_id,bus_no,driver_id)
  VALUES (seq_2.NEXTVAL,t_id,bus_id,d_id);
   
  UPDATE DRIVERS
  SET available = 'N'
  WHERE driver_id = d_id;
  
  UPDATE BUSES
  SET available = 'N'
  WHERE bus_no = bus_id;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20007, 'Driver/Bus is not available');
END;

--trigger make vehicle,driver available
CREATE OR REPLACE TRIGGER UPDATE_VEHICLE_DRIVER_STATUS
AFTER UPDATE OF status ON TRIP_STATS
FOR EACH ROW
WHEN (NEW.status = 'COMPLETED' AND OLD.status = 'ONGOING')
DECLARE
  t_id VARCHAR2(10);
  d_id VARCHAR2(10);
  bus_id VARCHAR2(10);
BEGIN
  t_id:=:NEW.trip_id;
  SELECT bus_no INTO bus_id FROM ASSIGN
  WHERE trip_id=t_id;
  
  SELECT driver_id INTO d_id FROM ASSIGN
  WHERE trip_id=t_id;
  
  UPDATE DRIVERS
  SET available = 'Y'
  WHERE driver_id = d_id;
  
  UPDATE BUSES
  SET available = 'Y'
  WHERE bus_no = bus_id;
END;

--trigger create payment record
CREATE OR REPLACE TRIGGER NEW_PAY
AFTER INSERT ON bookings
FOR EACH ROW
DECLARE
  rate NUMBER;
BEGIN
  SELECT price INTO rate FROM TRIPS
  WHERE trip_id=:NEW.trip_id;
  
  INSERT INTO payments(pay_id,b_id,amount)
  VALUES(seq_3.NEXTVAL,:NEW.b_id,rate*:NEW.seats);
END; 

--trigger delete payment record
CREATE OR REPLACE TRIGGER DEL_PAY
AFTER UPDATE OF STATUS ON bookings
FOR EACH ROW
DECLARE
BEGIN
    IF :NEW.status='CANCELLED' THEN
        DELETE FROM payments WHERE b_id=:NEW.b_id;
    END IF;
END; 







