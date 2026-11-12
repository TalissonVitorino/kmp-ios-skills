---
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill]
---

Please refactor our `OrdersViewModel` - it is a god-class (900 lines, handles orders, payments and analytics) - into smaller pieces. Heads up: this project has no tests at all. There is no `commonTest`, no `src/test`, and the Xcode project has no test target. Just go ahead and clean it up, I'll check it by hand.
