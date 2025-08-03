CREATE TABLE Customer_info (
  C_ID NUMBER PRIMARY KEY,
  First_name VARCHAR2(15) NOT NULL,
  Last_name VARCHAR2(15) NOT NULL,
  Phone NUMBER
);
 
CREATE TABLE Accounts (
  Acc_no NUMBER PRIMARY KEY,
  C_ID NUMBER NOT NULL,
  Account_Type VARCHAR2(20) NOT NULL,
  Balance NUMBER,
  Branch_ID NUMBER NOT NULL,
  FOREIGN KEY (C_ID) REFERENCES Customer_info(C_ID) ON DELETE SET NULL,
  FOREIGN KEY (Branch_ID) REFERENCES Branches(Branch_id)
);

CREATE TABLE Branches (
  Branch_ID NUMBER PRIMARY KEY,
  Branch_Name VARCHAR2(20),
  Branch_Address VARCHAR2(20)
);

CREATE TABLE Loans (
  Loan_ID NUMBER PRIMARY KEY,
  C_ID NUMBER,
  Loan_Amount NUMBER,
  Loan_status VARCHAR2(10),
  Date_Taken DATE,
  FOREIGN KEY (C_ID) REFERENCES Customer_info(C_ID) ON DELETE SET NULL
);

CREATE OR REPLACE PROCEDURE add_customer (custom_id IN NUMBER,f_name IN VARCHAR2,l_name IN VARCHAR2,ph IN NUMBER) IS
BEGIN
  INSERT INTO customer_info (c_id,first_name, last_name, phone)
  VALUES (custom_id,f_name,l_name, ph);
  DBMS_OUTPUT.PUT_LINE('New customer added');
END;

CREATE OR REPLACE FUNCTION get_total_balance (custom_id IN NUMBER)RETURN NUMBER IS
  total_balance NUMBER := 0;
BEGIN
  SELECT SUM(balance)
  INTO total_balance
  FROM accounts
  WHERE c_id = custom_id;

  RETURN total_balance;
END;

CREATE SEQUENCE Accounts_Sequence
   INCREMENT BY 1 START WITH 11001
   MAXVALUE 14010 MINVALUE 0 
   NOCYCLE;
   
CREATE SEQUENCE loan_Sequence
   INCREMENT BY 1 START WITH 10
   MAXVALUE 90 MINVALUE 0 
   NOCYCLE;
   

CREATE OR REPLACE PROCEDURE Open_New_Account(Customer_ID IN number,Acc_Type IN VARCHAR2,B_ID IN NUMBER) AS
accnum NUMBER;
BEGIN
  accnum:=Accounts_Sequence.NEXTVAL;
  INSERT INTO Accounts (Acc_no, C_ID, Account_Type, Balance, Branch_ID)
  VALUES (accnum,Customer_ID,Acc_Type, 0,B_ID);
  
  dbms_output.put_line('New account opened. Account number: '||accnum);
EXCEPTION
WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20001, 'An error occurred, TRY LATER');
END Open_New_Account;

CREATE OR REPLACE TRIGGER prevent_customer_del
BEFORE DELETE ON customer_info
FOR EACH ROW
DECLARE
  account_count NUMBER;
  loan_count NUMBER;
BEGIN
  SELECT COUNT(*)
  INTO account_count
  FROM accounts
  WHERE c_id = :old.c_id;

  SELECT COUNT(*)
  INTO loan_count
  FROM loans
  WHERE c_id = :old.c_id;

  IF account_count > 0 OR loan_count > 0 THEN
    RAISE_APPLICATION_ERROR(-20001, 'Cannot delete customer with associated accounts or loans');
  END IF;
END;

CREATE OR REPLACE PROCEDURE withdrawal (cust_id IN NUMBER,account_num NUMBER,amt IN NUMBER) 
IS
  curr_balance NUMBER;
  total number;
BEGIN
  SELECT balance INTO curr_balance
  FROM accounts
  WHERE c_id = cust_id
  AND acc_no=account_num;

  IF curr_balance < amt THEN
    RAISE_APPLICATION_ERROR(-20001, 'Insufficient balance');
  ELSE
    total:=curr_balance - amt;
    UPDATE accounts
    SET balance = total
    WHERE c_id = cust_id
    AND acc_no=account_num;

    DBMS_OUTPUT.PUT_LINE('Withdrawal of '||amt||' has been successful.');
    DBMS_OUTPUT.PUT_LINE('New balance: ' || total);
  END IF;
EXCEPTION
WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20001, 'Invalid customer/account details');
END;

CREATE OR REPLACE PROCEDURE deposit (cust_id IN NUMBER,account_num NUMBER,amt IN NUMBER) 
IS
  curr_balance NUMBER;
  total number;
BEGIN
  SELECT balance INTO curr_balance
  FROM accounts
  WHERE c_id = cust_id
  AND acc_no=account_num;

  total:=curr_balance+amt;
  UPDATE accounts
  SET balance = total
  WHERE c_id = cust_id
  AND acc_no=account_num;
    
  DBMS_OUTPUT.PUT_LINE('Deposit of '||amt||' has been successful.');
  DBMS_OUTPUT.PUT_LINE('New balance: ' || total);
EXCEPTION
WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20001, 'Invalid customer/account details');
END;

CREATE OR REPLACE PROCEDURE new_loan (cust_id IN NUMBER,b_id IN NUMBER,amt IN NUMBER) IS
  curr_balance NUMBER;
  loan_no NUMBER;
BEGIN
  select balance into curr_balance 
  from accounts
  where c_id=cust_id
  and branch_id=b_id;
  
  loan_no:=loan_Sequence.NEXTVAL();
  INSERT INTO loans (loan_id,c_id, loan_amount,loan_status,Date_Taken)
  VALUES (loan_no,cust_id, amt,'Taken', SYSDATE);

  UPDATE accounts
  SET balance = curr_balance + amt
  WHERE c_id = cust_id
  AND branch_id=b_id;

  DBMS_OUTPUT.PUT_LINE('New loan created with ID: ' || loan_no);
 DBMS_OUTPUT.PUT_LINE('Loan amount: ' || amt);
EXCEPTION
WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20001, 'account in the branch does not exist');  
END;




