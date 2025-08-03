exec add_customer(100,'Aryan','Sharma',8383854321);
exec add_customer(101,'Yash','Bansal',94857654321);
exec add_customer(102,'Mayank','Kumar',8459103485);
exec add_customer(103,'Raj','Kumar',7876543789);
exec add_customer(104,'Digvijay','Kumar',7778889965);

select * from customer_info;

insert into branches values(111,'SBI111','Delhi');
insert into branches values(222,'ICICI222','Goa');
insert into branches values(333,'HDFC333','Mumbai');
select * from branches;

exec Open_New_Account(100,'Savings',111);
exec Open_New_Account(100,'Checking',222);
exec Open_New_Account(101,'Checking',222);
exec Open_New_Account(102,'Savings',111);
exec Open_New_Account(102,'Checking',333);
exec Open_New_Account(103,'Checking',333);
--new account 103-savings, 102-checking
select * from accounts;

--deposit with exception handling of invalid account/cust details
exec deposit(100,11001,500);
exec deposit(102,11004,700);
exec deposit(100,11002,100);
exec deposit(103,11006,600);
exec deposit(101,11003,200);
--exception handling
exec deposit(109,11001,500);  
select * from accounts;

--withdraw with exception handling of invalid details
exec withdrawal(100,11001,100);
--exception handling
exec withdrawal(103,11001,500); 
select * from accounts;

--take loan
exec new_loan(100,222,1000);
exec new_loan(101,222,300);
--exception as account in branch does not exist
exec new_loan(101,333,300);
select * from accounts;
select * from loans;

--get total balance of a customer
declare
total number;
cust_id number;
begin
total:=0;
cust_id:=&Customer_ID;
total:=get_total_balance(cust_id);
if total>0 THEN
DBMS_OUTPUT.PUT_LINE('Customer '||cust_id||' has total balance '||total);
else
DBMS_OUTPUT.PUT_LINE('Customer '||cust_id||' has total balance 0');
end if;
END;

--cannot delete customer having  atleast 1 account or loan
--trigger invoked here
delete customer_info where c_id=102; 

