# Project Overview

## Title
Enterprise Banking Transaction Processing System using Oracle PL/SQL

## Objective
Design a relational database solution that demonstrates core account operations and transaction processing using Oracle SQL and PL/SQL.

## Functional modules
1. Customer records
2. Account records and balances
3. Deposit processing
4. Withdrawal processing
5. Account-to-account transfer
6. Balance enquiry
7. Transaction history
8. Trigger-based audit insertion

## PL/SQL components
`BANKING_PKG` exposes `DEPOSIT`, `WITHDRAW`, `TRANSFER`, and `GET_BALANCE`. Private helper procedures validate positive amounts and active account existence.

`TRG_TRANSACTION_AUDIT` runs after a row is inserted into `BANK_TRANSACTIONS` and creates a corresponding `TRANSACTION_AUDIT` record.

## Scope
This is a learning and portfolio demonstration, not a production banking system.
