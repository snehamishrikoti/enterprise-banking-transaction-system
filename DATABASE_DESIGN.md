# Database Design

## Relationship summary
- One customer can own multiple accounts.
- A bank transaction can reference a source account and/or destination account.
- One transaction can have an associated audit record.

## Tables
### CUSTOMERS
`CUSTOMER_ID` identity primary key; `FULL_NAME` and `EMAIL` required; `EMAIL` unique; optional phone and city; `CREATED_AT` defaults to `SYSTIMESTAMP`.

### ACCOUNTS
`ACCOUNT_ID` identity primary key; `CUSTOMER_ID` foreign key; unique `ACCOUNT_NUMBER`; `ACCOUNT_TYPE` restricted to SAVINGS or CURRENT; `BALANCE` must be non-negative; status defaults to ACTIVE.

### BANK_TRANSACTIONS
`TRANSACTION_ID` identity primary key; unique `REFERENCE_NO`; source/destination account foreign keys; positive `AMOUNT`; transaction type, status, description and timestamp.

### TRANSACTION_AUDIT
`AUDIT_ID` identity primary key; `TRANSACTION_ID` foreign key; action name/details and timestamp.

## Integrity controls
Primary keys, unique constraints, foreign keys and check constraints protect row identity, uniqueness, relationships, account type, non-negative balances and positive transaction amounts.

## Transaction handling
The package validates requests and uses `SELECT ... FOR UPDATE` to lock account rows. Transfers request locks in ascending account-ID order to reduce deadlock risk. The package does not commit or roll back; the caller controls the transaction and should roll back after an error.

## Design observations
Timestamp references have millisecond precision and may collide under concurrent calls; use a sequence or UUID in a future revision. The audit trigger records transaction insertions but is not a complete audit/security solution.
