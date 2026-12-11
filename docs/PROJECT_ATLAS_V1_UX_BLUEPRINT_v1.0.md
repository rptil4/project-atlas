# Project Atlas — V1 UX Blueprint
## Version 1.0

**Purpose:** Define every V1 screen, primary action, navigation path and user action before implementation.

## 1. V1 Navigation

Primary bottom navigation:
1. Home
2. Money
3. Smart Action (+)
4. AI
5. Profile

Global rules:
- Back returns to the previous screen.
- Primary actions use clear labels.
- Destructive actions require confirmation.
- Empty states explain what to do next.
- Loading, success and error states must be designed for every API-backed action.

## 2. Screen Inventory

### A. Onboarding / Setup
- Welcome
- Financial Setup
- Income Setup
- Category/Budget Setup
- Savings Goal Setup
- Setup Complete

### B. Home
- Home / Daily Brief
- Notifications / Important Updates
- Financial Score Details

### C. Money
- Money Overview
- Transactions
- Add Expense
- Add Income
- Transaction Details
- Categories
- Category Details
- Budgets
- Budget Details
- Savings Goals
- Goal Details
- Bills
- Bill Details
- Subscriptions
- Subscription Details

### D. Smart Action
- Smart Action sheet
- Add Expense
- Add Income
- Add Bill
- Add Subscription
- Add Savings Goal

### E. AI
- AI Home
- AI Insight Details
- Ask Atlas
- Recommendation Details

### F. Profile
- Profile
- Settings
- Account
- Data & Privacy
- Notifications
- About

## 3. Onboarding Flow

Welcome
→ Financial Setup
→ Income Setup
→ Category/Budget Setup
→ Savings Goal Setup
→ Setup Complete
→ Home

### Welcome
Primary button: Get Started
Secondary action: Skip for now

### Financial Setup
Fields:
- Currency
- Monthly financial cycle/start date

Primary: Continue

### Income Setup
Fields:
- Income name/source
- Amount
- Frequency

Actions:
- Add income
- Continue

### Category/Budget Setup
Default categories may be presented with editable budgets.

Actions:
- Edit budget
- Add category
- Remove category
- Continue

### Savings Goal Setup
Actions:
- Add goal
- Skip
- Continue

### Setup Complete
Show a concise summary.

Primary: Go to Home

## 4. Home / Daily Brief

Purpose: The screen users should understand within seconds.

Components:
- Greeting
- Safe-to-spend
- Money left
- Financial score
- Important AI insight
- Upcoming bill
- Savings goal progress
- Recent transactions

Actions:
- Tap Safe-to-spend → Safe-to-spend details
- Tap score → Financial Score Details
- Tap insight → AI Insight Details
- Tap bill → Bill Details
- Tap goal → Goal Details
- Tap transaction → Transaction Details
- Smart Action (+) → Smart Action sheet

## 5. Money Overview

Purpose: Detailed financial control.

Components:
- Current balance/available amount
- Income
- Expenses
- Savings
- Budget utilization
- Spending trend
- Upcoming bills

Actions:
- Add Expense
- Add Income
- View Transactions
- View Budgets
- View Goals
- View Bills
- View Subscriptions

## 6. Transactions

List grouped by date.

Each transaction displays:
- Merchant/description
- Category
- Amount
- Date

Actions:
- Filter by month
- Filter by category
- Search
- Tap transaction → Transaction Details
- Add Expense

## 7. Add Expense

Fields:
- Amount
- Category
- Date
- Merchant/description
- Payment method
- Notes/tags (optional)

Actions:
- Save Expense
- Cancel

On Save:
1. Validate fields.
2. Submit API request.
3. Show success.
4. Refresh relevant totals.
5. Return to previous context.

If the transaction causes a meaningful budget/safe-to-spend change, show a concise contextual insight.

## 8. Add Income

Fields:
- Amount
- Source
- Date
- Frequency
- Notes (optional)

Actions:
- Save Income
- Cancel

On Save:
- Validate
- API call
- Update financial snapshot
- Show success

## 9. Categories

Show:
- Category name
- Budget
- Spent
- Remaining

Actions:
- Add Category
- Edit Category
- Delete Category
- Tap category → Category Details

Delete requires confirmation and must explain consequences if transactions are associated with the category.

## 10. Budgets

Show:
- Total budget
- Total spent
- Remaining
- Category utilization

Actions:
- Add/Edit budget
- Tap category → Budget Details

Budget Details:
- Budget amount
- Spent
- Remaining
- Spending trend
- Related transactions

## 11. Savings Goals

Each goal shows:
- Goal name
- Target amount
- Current amount
- Progress
- Target date

Actions:
- Add Goal
- Add Contribution
- Edit Goal
- Delete Goal
- Tap goal → Goal Details

## 12. Bills

Each bill shows:
- Name
- Amount
- Due date
- Recurrence
- Paid/unpaid status

Actions:
- Add Bill
- Mark Paid
- Edit
- Delete
- Tap → Bill Details

## 13. Subscriptions

Each subscription shows:
- Service/name
- Amount
- Billing cycle
- Next billing date

Actions:
- Add Subscription
- Edit
- Cancel/Remove
- Tap → Subscription Details

Atlas should eventually surface unused or unusually expensive recurring subscriptions as AI insights.

## 14. Smart Action (+)

The central action opens a bottom sheet.

Options:
- Add Expense
- Add Income
- Add Bill
- Add Subscription
- Add Savings Goal

Rule: Smart Action must be the fastest path to common data capture.

## 15. AI Home

Purpose: Turn financial data into decisions.

Sections:
- Today's insight
- Spending alerts
- Upcoming pressure
- Savings opportunities
- Recommendations

Actions:
- Tap insight → details
- Ask Atlas
- Take recommended action

## 16. Ask Atlas

User can ask questions such as:
- Can I afford this?
- How much can I spend this week?
- Where am I overspending?
- How much can I save this month?
- What bills are coming up?

AI response must show:
- Answer
- Key calculation/reasoning summary where appropriate
- Relevant source data
- Suggested action

AI must not invent missing information.

## 17. Profile / Settings

Profile:
- User information
- Financial preferences

Settings:
- Currency
- Month start
- Notifications
- Security
- Data & Privacy
- Account
- About

## 18. Navigation Matrix

Home:
- Safe-to-spend → Safe-to-spend details
- Score → Score details
- Insight → AI Insight Details
- Bill → Bill Details
- Goal → Goal Details
- Transaction → Transaction Details
- (+) → Smart Action

Money:
- Transactions → Transactions
- Budgets → Budgets
- Goals → Savings Goals
- Bills → Bills
- Subscriptions → Subscriptions
- Add Expense → Add Expense
- Add Income → Add Income

Smart Action:
- Expense → Add Expense
- Income → Add Income
- Bill → Add Bill
- Subscription → Add Subscription
- Goal → Add Goal

AI:
- Insight → Insight Details
- Recommendation → Recommendation Details
- Ask Atlas → Ask Atlas

Profile:
- Settings → Settings
- Data & Privacy → Data & Privacy
- Account → Account

## 19. API Dependency Map

### Home
Needs:
- Financial snapshot
- Safe-to-spend calculation
- Recent transactions
- Upcoming bills
- Goals
- AI insights

### Money
Needs:
- Income APIs
- Expense APIs
- Category APIs
- Budget APIs
- Goal APIs
- Bill APIs
- Subscription APIs

### AI
Needs:
- Insight API
- Recommendation API
- Ask Atlas API

The exact endpoint names will be finalized during API contract design, but `/api/v1` remains mandatory.

## 20. State Requirements

Every API-backed screen must define:
- Initial loading
- Loaded
- Empty
- Validation error
- API error
- Retry
- Success feedback
- Offline/unavailable state where applicable

## 21. V1 Implementation Order

1. App shell + theme
2. Navigation
3. Onboarding/setup
4. Financial profile
5. Categories
6. Income
7. Expenses
8. Money Overview
9. Budgets
10. Savings Goals
11. Bills
12. Subscriptions
13. Home / Daily Brief
14. Financial snapshot + safe-to-spend
15. AI insight foundation
16. Ask Atlas
17. Notifications/settings
18. Testing + polish

## 22. Naming Contract

Use these exact domain names unless the PSOT is explicitly changed:

`User`
`Income`
`Expense`
`Category`
`Budget`
`SavingsGoal`
`Bill`
`Subscription`
`FinancialSnapshot`
`AIInsight`
`SpendingPrediction`

Use `snake_case` for database fields, `camelCase` for Java/Dart variables, and clear PascalCase for classes/models.

## 23. Definition of Done for a Screen

A screen is not complete until:
- UI exists
- Navigation works
- Loading state works
- Empty state works
- Error state works
- Validation works
- API/data flow works
- Back navigation works
- Success feedback works
- Relevant Git commit exists
- Documentation is updated if behavior changed

# END OF V1 UX BLUEPRINT
