# Test Results

## Object verification
The project owner reported successful creation of all four tables, successful compilation of `BANKING_PKG` specification/body and `TRG_TRANSACTION_AUDIT`, and valid object statuses.

## Recorded functional tests
| Test | Operation | Reported outcome |
|---|---|---|
| 1 | Deposit ₹5,000 into account 1 | Successful |
| 2 | Withdraw ₹2,000 from account 2 | Successful |
| 3 | Transfer ₹10,000 from account 3 to account 1 | Successful |
| 4 | Balance enquiry | Successful |
| 5 | Insufficient funds | Expected error |
| 6 | Zero amount | Expected error |
| 7 | Invalid account | Expected error |

Reported balances after the successful operations:
| Account ID | Balance |
|---:|---:|
| 1 | ₹40,000.00 |
| 2 | ₹16,000.00 |
| 3 | ₹40,000.00 |

These results are recorded from the project owner's SQL*Plus report, not independently re-executed here.

## Audit verification
The trigger is an `AFTER INSERT FOR EACH ROW` trigger on `BANK_TRANSACTIONS`. It inserts transaction ID, action name, transaction type, reference number and amount into `TRANSACTION_AUDIT`.

## Rechecking
Run `03_test_cases.sql` for read-only table/history/status checks and selected negative tests. It does not perform successful deposits, withdrawals or transfers.
