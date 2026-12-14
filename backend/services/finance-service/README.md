# PakistanOne Finance service

Standalone owner of bills, income/expense entries, budgets, savings goals,
payment-location lookup, and the Bills AI assistant.

- Port: 5008
- Primary gateway path: /api/finance
- Transitional compatibility path: /api/auth/finance
- Authentication: verified through Auth service's internal session endpoint

Set FINANCE_MONGO_URI to the database containing the existing FinanceBook
and PaymentPlaceCache collections to retain current user data.
