# Project Atlas — Project Source of Truth (PSOT)
## Version 1.0 — Foundation

**Purpose:** The canonical reference for rebuilding or continuing Project Atlas if the development conversation is lost.

## 1. Product Identity

**Name:** Project Atlas

**Positioning:** An AI-powered Personal Life Operating System for young professionals and working couples.

Atlas is not four separate apps glued together. Its long-term purpose is to help people make better everyday decisions, save money and time, and reduce mental load by connecting personal-life data with useful recommendations.

**Core promise:** Atlas should help answer: Can I afford this? How much can I safely spend? What should I prioritize? Where am I likely to overspend? What should I do today? How can I save more without constantly tracking everything manually?

## 2. Non-Negotiable Product Principles

1. Decision-first, not data-first.
2. Minimal manual effort.
3. Useful within seconds.
4. Simple enough for a non-technical user.
5. Premium, clean, modern UX.
6. AI must provide actionable value, not generic chat.
7. Every feature should reduce mental load.
8. Avoid unnecessary complexity in V1.
9. Build the foundation so later modules can be added without rewriting V1.
10. Do not spend money on paid infrastructure/services until the product demonstrates value or profit.

## 3. Target Users

Primary users are young professionals and working couples who want better control of everyday money decisions and dislike complicated finance spreadsheets/apps.

The key problem: most personal-finance apps show numbers. Atlas should interpret those numbers and turn them into decisions and actions.

## 4. V1 Scope — MONEY

**V1 is money-focused.**

Included:
- Income
- Expenses
- Custom expense categories
- Budgets
- Savings goals
- Bills
- Subscriptions
- Savings tracking
- Spending predictions
- AI insights
- Future-spending timeline
- Affordability / safe-to-spend recommendations
- Daily financial brief

Not V1:
- Full health management
- Grocery management
- Document management
- Home inventory
- Travel/life timeline

## 5. Product Roadmap

**V1 — Money Foundation:** income, expenses, budgets, goals, bills, subscriptions, savings, predictions and AI insights.

**V1.5 — Capture:** receipt scanning and easier expense capture.

**V2 — Groceries:** grocery planning, recurring grocery needs and money-aware recommendations.

**V3 — Health:** personal health/lifestyle information and decision support.

**V4 — Documents & Warranty:** important documents, warranties and reminders.

**V5 — Inventory / Travel / Life Timeline:** personal belongings, travel planning and a broader life timeline.

Future modules must extend the architecture; they must not force a V1 rewrite.

## 6. Core UX

Bottom navigation:
1. Home
2. Money
3. Smart Action (+)
4. AI
5. Profile

Home / Daily Brief should encourage a daily habit and surface:
- Life / financial score
- Money left
- Safe-to-spend amount
- Important updates/feed
- Goals
- Recent transactions
- AI suggestion

UX rules:
- Important actions should take <= 3 taps whenever practical.
- Core information should be understandable in <= 5 seconds.
- Prefer large readable values over dense tables.
- Use concise language.
- Use rounded cards and a premium/light-first visual system.
- Avoid overwhelming dashboards.

## 7. Decision Engine

The decision engine is the heart of Atlas.

It should use available user data to:
- Predict future spending
- Identify risky spending patterns
- Estimate affordability
- Recommend savings actions
- Surface upcoming financial pressure
- Suggest practical actions

Atlas should turn raw data into decisions. For example, instead of only showing a shopping total, it should explain how a purchase affects the user's safe-to-spend amount.

Recommendations should explain why they were made.

## 8. AI Layer

AI is not simply a chatbot.

Responsibilities:
- Explain financial patterns
- Generate useful recommendations
- Answer questions using the user's Atlas data
- Turn data into actions
- Explain predictions
- Provide contextual suggestions

AI output must be grounded in actual Atlas data and clearly distinguish known data, calculated values, predictions and recommendations. Never fabricate financial data.

## 9. Core V1 Data Concepts

Initial domain entities:
- User
- Income
- Expense
- Category
- Budget
- Savings Goal
- Bill
- Subscription
- Financial Snapshot
- AI Insight
- Spending Prediction

Naming must remain consistent across Flutter models, API DTOs, Java domain objects, database tables and API documentation.

## 10. Backend

Current foundation:
- Java 21
- Spring Boot 4.1.0
- Maven
- REST APIs
- Embedded Tomcat during development
- Health endpoint verified

API convention:
- Base path: `/api/v1`
- Health: `GET /api/v1/health`

Current health response:
```json
{"status":"UP","service":"project-atlas-backend","version":"1.0.0"}
```

Backend principles:
- API-first
- Version APIs using `/api/v1`
- Keep controllers thin
- Business logic belongs in services
- Use DTOs at API boundaries
- Centralize error handling
- Validate request data
- Keep naming consistent

## 11. Frontend

Current foundation:
- Flutter 3.47.0
- Dart 3.13.0
- Android SDK 36
- VS Code
- Android Studio
- Windows development environment

Frontend principles:
- Feature-oriented structure
- Reusable widgets
- Centralized theme/design tokens
- Clear separation between UI, state and API/data layers
- Avoid duplicated business logic
- Keep naming consistent

## 12. Repository Structure

```text
project-atlas/
├── backend/
├── frontend/
├── api/
├── assets/
├── database/
├── docs/
└── scripts/
```

Backend: `project-atlas/backend/`

Flutter: `project-atlas/frontend/`

Documentation: `project-atlas/docs/`

## 13. Git / Source Control

GitHub repository: `https://github.com/rptil4/project-atlas`

Visibility: Private

Primary branch: `main`

Initial foundation commit:
`chore: initialize Project Atlas foundation`

Never commit:
- Build output
- `.dart_tool`
- `target`
- `.gradle`
- `local.properties`
- IDE-specific files
- Environment secrets
- `.env` files
- Keystores
- Passwords/API keys/tokens

Every meaningful milestone should be committed with a descriptive message and pushed to GitHub.

## 14. Development Workflow

For every feature:
1. Update PSOT/spec if the product decision changes.
2. Define UX and user flow.
3. Define data model.
4. Define API contract.
5. Implement backend.
6. Test backend.
7. Implement frontend.
8. Test the user flow.
9. Review naming and architecture consistency.
10. Commit to Git.
11. Push to GitHub.
12. Update documentation.

Do not casually rename variables, models, API fields or entities between steps. If a name changes, update all dependent layers consistently.

## 15. Testing Strategy

Backend:
- Unit tests
- Service tests
- Controller/API tests
- Validation tests
- Decision-engine tests

Frontend:
- Widget tests for important UI
- Basic navigation tests
- Critical user-flow tests

Product-level:
Test the complete flow: user action -> API -> business logic -> database -> response -> UI.

## 16. Monetization Principle

Project Atlas follows a profit-first validation mindset.

Do not invest significant money in paid APIs, paid AI services, paid infrastructure, paid databases or paid marketing until there is evidence that users receive enough value to justify monetization.

During development, prefer free/local tooling, free tiers where appropriate, mocked AI where real AI is unnecessary, and architecture that allows providers to be swapped later.

## 17. V1 Success Criteria

A user should be able to:
1. Set up their financial profile.
2. Add income.
3. Define budgets.
4. Add expenses.
5. Track bills/subscriptions.
6. Set savings goals.
7. See how much money is available.
8. Understand safe-to-spend.
9. Receive useful insights.
10. Make a better spending decision because of Atlas.

The desired feeling is: **“Atlas understands my money and tells me what matters.”**

Not: **“Atlas is another spreadsheet where I enter expenses.”**

## 18. Rebuild-from-Scratch Rule

If the conversation is lost:
1. Read this PSOT completely.
2. Inspect the GitHub repository.
3. Recreate the current project structure.
4. Preserve all established names and API conventions.
5. Rebuild the backend foundation first.
6. Verify `/api/v1/health`.
7. Build the frontend against the API.
8. Implement V1 features in documented order.
9. Do not invent conflicting product requirements.
10. Ask only when a decision genuinely cannot be determined from the PSOT or repository.

## 19. Current Status

Completed:
- Windows development environment
- Git installed
- Java 21 configured
- Flutter 3.47.0 configured
- Android SDK 36 configured
- Android licenses accepted
- VS Code available
- Flutter project created
- Spring Boot backend created
- Backend health endpoint working
- Root Git repository initialized
- Initial commit created
- GitHub remote configured
- `main` branch pushed to private GitHub repository

**Current milestone:** Foundation complete.

**Next milestone:** PSOT + UX specification -> V1 financial domain -> database/API contracts -> first real V1 screen.

## 20. Change Log

### v1.0
- Established Project Atlas identity and positioning.
- Defined V1 as Money.
- Defined long-term roadmap.
- Defined core UX/navigation.
- Defined decision-engine role.
- Defined AI principles.
- Documented current technical foundation.
- Documented Git/repository rules.
- Documented rebuild-from-scratch process.

# END OF PSOT v1.0
