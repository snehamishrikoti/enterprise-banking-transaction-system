# Enterprise Banking Transaction Processing System using Oracle PL/SQL

## Overview
A portfolio database project modelling customer accounts and core banking transactions with Oracle SQL and PL/SQL. It demonstrates relational design, stored procedures/functions, validation, row locking, transaction history and trigger-based audit logging.

## Technology
- Oracle Database Free
- Oracle SQL and PL/SQL
- SQL*Plus
- Docker Desktop

## Database objects
| Object | Purpose |
|---|---|
| CUSTOMERS | Customer details |
| ACCOUNTS | Account details and balances |
| BANK_TRANSACTIONS | Deposit, withdrawal and transfer history |
| TRANSACTION_AUDIT | Audit entries for transaction inserts |
| BANKING_PKG | Deposit, withdrawal, transfer and balance enquiry |
| TRG_TRANSACTION_AUDIT | Inserts audit details after transaction insertion |

## Folder structure
```text
Enterprise_Banking_PL_SQL_Project/
├── README.md
├── 01_schema_and_package.sql
├── 02_sample_data.sql
├── 03_test_cases.sql
├── RESUME_PROJECT_ENTRY.txt
├── APPLICATION_EMAIL_TEMPLATE.txt
├── docs/
│   ├── PROJECT_OVERVIEW.md
│   ├── DATABASE_DESIGN.md
│   └── TEST_RESULTS.md
└── screenshots/
```

## Setup
Use a new, dedicated Oracle schema. Run in order:
```sql
@01_schema_and_package.sql
@02_sample_data.sql
@03_test_cases.sql
```
**Important:** These setup scripts are for a fresh schema. Do not run them against the existing populated BANKING schema; its objects and sample rows already exist. The scripts do not drop existing objects.

## Sample data
| Account | Account number | Type | Initial balance |
|---:|---|---|---:|
| 1 | BA1000000001 | SAVINGS | 25,000.00 |
| 2 | BA1000000002 | SAVINGS | 18,000.00 |
| 3 | BA1000000003 | CURRENT | 50,000.00 |

The development database was subsequently tested with a ₹5,000 deposit into account 1, a ₹2,000 withdrawal from account 2, and a ₹10,000 transfer from account 3 to account 1. The reported resulting balances were ₹40,000, ₹16,000 and ₹40,000. These are test results, not initial sample balances.

## Example usage
```sql
SET SERVEROUTPUT ON;
BEGIN
  banking_pkg.deposit(1,500,'Demo deposit');
END;
/
SELECT banking_pkg.get_balance(1) AS account_balance FROM dual;
```
Package calls change data. Use a disposable schema for demonstrations.

## Validation and audit
The package checks positive amounts, account existence and active status, sufficient funds, and same-account transfers. Transfer locks accounts in ascending account-ID order to reduce deadlock risk. The trigger writes an audit row after a transaction record is inserted.

## Known limitations / future improvements
- Reference numbers use a timestamp formatted to millisecond precision. A unique constraint rejects duplicates, but simultaneous calls could collide. Prefer a sequence-based or UUID-based reference.
- The package does not commit or roll back. Transaction control is the caller's responsibility.
- The transfer procedure has no local savepoint/rollback handler. If a later statement fails after a balance update, the caller must roll back the entire transaction. A future revision should add savepoint-based recovery.
- Account `STATUS` has a default but no check constraint limiting allowed values.
- Audit logging is a basic transaction-insert audit, not a complete tamper-resistant audit system.
- The transfer body contains an unused local variable (`v_dummy`).
- No application UI, authentication/authorization layer, encryption architecture, reconciliation, or production monitoring is included.

This is an academic/portfolio project, not a production banking platform.
