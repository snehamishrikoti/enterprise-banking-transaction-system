-- Fresh-schema setup only. Do NOT run against the existing populated BANKING schema.
SET SERVEROUTPUT ON;

CREATE TABLE customers (
 customer_id NUMBER GENERATED ALWAYS AS IDENTITY,
 full_name VARCHAR2(100) NOT NULL,
 email VARCHAR2(100) NOT NULL,
 phone VARCHAR2(15),
 city VARCHAR2(50),
 created_at TIMESTAMP DEFAULT SYSTIMESTAMP,
 CONSTRAINT pk_customers PRIMARY KEY (customer_id),
 CONSTRAINT uq_customers_email UNIQUE (email)
);

CREATE TABLE accounts (
 account_id NUMBER GENERATED ALWAYS AS IDENTITY,
 customer_id NUMBER NOT NULL,
 account_number VARCHAR2(20) NOT NULL,
 account_type VARCHAR2(20) NOT NULL,
 balance NUMBER(14,2) DEFAULT 0 NOT NULL,
 status VARCHAR2(15) DEFAULT 'ACTIVE',
 opened_at TIMESTAMP DEFAULT SYSTIMESTAMP,
 CONSTRAINT pk_accounts PRIMARY KEY (account_id),
 CONSTRAINT uq_accounts_number UNIQUE (account_number),
 CONSTRAINT chk_balance CHECK (balance >= 0),
 CONSTRAINT chk_account_type CHECK (account_type IN ('SAVINGS','CURRENT')),
 CONSTRAINT fk_account_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE bank_transactions (
 transaction_id NUMBER GENERATED ALWAYS AS IDENTITY,
 reference_no VARCHAR2(30) NOT NULL,
 from_account_id NUMBER,
 to_account_id NUMBER,
 transaction_type VARCHAR2(20) NOT NULL,
 amount NUMBER(14,2) NOT NULL,
 transaction_status VARCHAR2(15) DEFAULT 'SUCCESS',
 description VARCHAR2(250),
 transaction_at TIMESTAMP DEFAULT SYSTIMESTAMP,
 CONSTRAINT pk_bank_transactions PRIMARY KEY (transaction_id),
 CONSTRAINT uq_transaction_reference UNIQUE (reference_no),
 CONSTRAINT chk_txn_amount CHECK (amount > 0),
 CONSTRAINT fk_txn_from FOREIGN KEY (from_account_id) REFERENCES accounts(account_id),
 CONSTRAINT fk_txn_to FOREIGN KEY (to_account_id) REFERENCES accounts(account_id)
);

CREATE TABLE transaction_audit (
 audit_id NUMBER GENERATED ALWAYS AS IDENTITY,
 transaction_id NUMBER NOT NULL,
 action_name VARCHAR2(50),
 action_details VARCHAR2(400),
 action_at TIMESTAMP DEFAULT SYSTIMESTAMP,
 CONSTRAINT pk_transaction_audit PRIMARY KEY (audit_id),
 CONSTRAINT fk_audit_txn FOREIGN KEY (transaction_id) REFERENCES bank_transactions(transaction_id)
);

CREATE OR REPLACE PACKAGE banking_pkg AS
 PROCEDURE deposit(p_account_id IN NUMBER, p_amount IN NUMBER,
                   p_description IN VARCHAR2 DEFAULT 'Cash deposit');
 PROCEDURE withdraw(p_account_id IN NUMBER, p_amount IN NUMBER,
                    p_description IN VARCHAR2 DEFAULT 'Cash withdrawal');
 PROCEDURE transfer(p_from_account IN NUMBER, p_to_account IN NUMBER,
                    p_amount IN NUMBER, p_description IN VARCHAR2 DEFAULT 'Fund transfer');
 FUNCTION get_balance(p_account_id IN NUMBER) RETURN NUMBER;
END banking_pkg;
/

CREATE OR REPLACE PACKAGE BODY banking_pkg AS
 PROCEDURE validate_amount(p_amount NUMBER) IS
 BEGIN
  IF p_amount IS NULL OR p_amount <= 0 THEN
   RAISE_APPLICATION_ERROR(-20001, 'Amount must be greater than zero.');
  END IF;
 END validate_amount;

 PROCEDURE validate_active_account(p_account_id NUMBER) IS
  v_status accounts.status%TYPE;
 BEGIN
  SELECT status INTO v_status FROM accounts
  WHERE account_id = p_account_id FOR UPDATE;
  IF v_status <> 'ACTIVE' THEN
   RAISE_APPLICATION_ERROR(-20002, 'Account is not active.');
  END IF;
 EXCEPTION
  WHEN NO_DATA_FOUND THEN
   RAISE_APPLICATION_ERROR(-20003, 'Account does not exist.');
 END validate_active_account;

 PROCEDURE deposit(p_account_id IN NUMBER, p_amount IN NUMBER,
                   p_description IN VARCHAR2 DEFAULT 'Cash deposit') IS
 BEGIN
  validate_amount(p_amount);
  validate_active_account(p_account_id);
  UPDATE accounts SET balance = balance + p_amount WHERE account_id = p_account_id;
  INSERT INTO bank_transactions(reference_no, to_account_id, transaction_type,
                                amount, transaction_status, description)
  VALUES ('DEP-' || TO_CHAR(SYSTIMESTAMP, 'YYYYMMDDHH24MISSFF3'),
          p_account_id, 'DEPOSIT', p_amount, 'SUCCESS', p_description);
  DBMS_OUTPUT.PUT_LINE('Deposit successful: ' || p_amount);
 END deposit;

 PROCEDURE withdraw(p_account_id IN NUMBER, p_amount IN NUMBER,
                    p_description IN VARCHAR2 DEFAULT 'Cash withdrawal') IS
  v_balance accounts.balance%TYPE;
 BEGIN
  validate_amount(p_amount);
  validate_active_account(p_account_id);
  SELECT balance INTO v_balance FROM accounts WHERE account_id = p_account_id;
  IF v_balance < p_amount THEN
   RAISE_APPLICATION_ERROR(-20004, 'Insufficient funds.');
  END IF;
  UPDATE accounts SET balance = balance - p_amount WHERE account_id = p_account_id;
  INSERT INTO bank_transactions(reference_no, from_account_id, transaction_type,
                                amount, transaction_status, description)
  VALUES ('WDR-' || TO_CHAR(SYSTIMESTAMP, 'YYYYMMDDHH24MISSFF3'),
          p_account_id, 'WITHDRAWAL', p_amount, 'SUCCESS', p_description);
  DBMS_OUTPUT.PUT_LINE('Withdrawal successful: ' || p_amount);
 END withdraw;

 PROCEDURE transfer(p_from_account IN NUMBER, p_to_account IN NUMBER,
                    p_amount IN NUMBER, p_description IN VARCHAR2 DEFAULT 'Fund transfer') IS
  v_balance accounts.balance%TYPE;
  v_dummy NUMBER;
 BEGIN
  validate_amount(p_amount);
  IF p_from_account = p_to_account THEN
   RAISE_APPLICATION_ERROR(-20005, 'Cannot transfer to the same account.');
  END IF;
  -- Lock accounts in ascending order to reduce deadlock risk.
  IF p_from_account < p_to_account THEN
   validate_active_account(p_from_account);
   validate_active_account(p_to_account);
  ELSE
   validate_active_account(p_to_account);
   validate_active_account(p_from_account);
  END IF;
  SELECT balance INTO v_balance FROM accounts WHERE account_id = p_from_account;
  IF v_balance < p_amount THEN
   RAISE_APPLICATION_ERROR(-20004, 'Insufficient funds.');
  END IF;
  UPDATE accounts SET balance = balance - p_amount WHERE account_id = p_from_account;
  UPDATE accounts SET balance = balance + p_amount WHERE account_id = p_to_account;
  INSERT INTO bank_transactions(reference_no, from_account_id, to_account_id,
                                transaction_type, amount, transaction_status, description)
  VALUES ('TRF-' || TO_CHAR(SYSTIMESTAMP, 'YYYYMMDDHH24MISSFF3'),
          p_from_account, p_to_account, 'TRANSFER', p_amount, 'SUCCESS', p_description);
  DBMS_OUTPUT.PUT_LINE('Transfer successful: ' || p_amount);
 END transfer;

 FUNCTION get_balance(p_account_id IN NUMBER) RETURN NUMBER IS
  v_balance accounts.balance%TYPE;
 BEGIN
  SELECT balance INTO v_balance FROM accounts WHERE account_id = p_account_id;
  RETURN v_balance;
 EXCEPTION
  WHEN NO_DATA_FOUND THEN
   RAISE_APPLICATION_ERROR(-20003, 'Account does not exist.');
 END get_balance;
END banking_pkg;
/

CREATE OR REPLACE TRIGGER trg_transaction_audit
AFTER INSERT ON bank_transactions
FOR EACH ROW
BEGIN
 INSERT INTO transaction_audit(transaction_id, action_name, action_details)
 VALUES (:NEW.transaction_id, 'TRANSACTION_CREATED',
         :NEW.transaction_type || ' | Ref: ' || :NEW.reference_no ||
         ' | Amount: ' || TO_CHAR(:NEW.amount, 'FM9999999990.00'));
END;
/

SHOW ERRORS PACKAGE banking_pkg;
SHOW ERRORS PACKAGE BODY banking_pkg;
SHOW ERRORS TRIGGER trg_transaction_audit;
