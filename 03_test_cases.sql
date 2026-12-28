-- Read-only verification plus non-mutating negative validation tests.
SET SERVEROUTPUT ON;

PROMPT === CUSTOMERS ===
SELECT customer_id,full_name,email,city FROM customers ORDER BY customer_id;
PROMPT === ACCOUNTS ===
SELECT account_id,account_number,account_type,balance,status FROM accounts ORDER BY account_id;
PROMPT === TRANSACTION HISTORY ===
SELECT transaction_id,reference_no,from_account_id,to_account_id,
       transaction_type,amount,transaction_status,description,transaction_at
FROM bank_transactions ORDER BY transaction_id;
PROMPT === AUDIT HISTORY ===
SELECT audit_id,transaction_id,action_name,action_details,action_at
FROM transaction_audit ORDER BY audit_id;
PROMPT === OBJECT STATUS ===
SELECT object_name,object_type,status FROM user_objects
WHERE object_name IN ('BANKING_PKG','TRG_TRANSACTION_AUDIT')
ORDER BY object_name,object_type;

PROMPT === ZERO AMOUNT: EXPECT ORA-20001 ===
BEGIN
 banking_pkg.deposit(1,0,'Negative test');
 DBMS_OUTPUT.PUT_LINE('UNEXPECTED: zero amount accepted');
EXCEPTION WHEN OTHERS THEN
 IF SQLCODE = -20001 THEN DBMS_OUTPUT.PUT_LINE('PASS: ' || SQLERRM);
 ELSE RAISE;
 END IF;
END;
/
PROMPT === INVALID ACCOUNT: EXPECT ORA-20003 ===
BEGIN
 banking_pkg.get_balance(-999);
 DBMS_OUTPUT.PUT_LINE('UNEXPECTED: invalid account accepted');
EXCEPTION WHEN OTHERS THEN
 IF SQLCODE = -20003 THEN DBMS_OUTPUT.PUT_LINE('PASS: ' || SQLERRM);
 ELSE RAISE;
 END IF;
END;
/
PROMPT === SAME ACCOUNT TRANSFER: EXPECT ORA-20005 ===
BEGIN
 banking_pkg.transfer(1,1,100,'Negative test');
 DBMS_OUTPUT.PUT_LINE('UNEXPECTED: same-account transfer accepted');
EXCEPTION WHEN OTHERS THEN
 IF SQLCODE = -20005 THEN DBMS_OUTPUT.PUT_LINE('PASS: ' || SQLERRM);
 ELSE RAISE;
 END IF;
END;
/
PROMPT No successful transaction was executed by this test script.
