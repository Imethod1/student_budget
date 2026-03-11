1. Project Overview

1.1 Target Users

Primary Users

University and college students

Students receiving lump-sum money — semester allowance, sponsorship, or family support

Users with limited financial planning experience

User Characteristics

Income arrives once or a few times per semester

Money must last a fixed period of weeks or months

Mostly mobile users on mid-range or low-end Android devices

Prefer simple, fast tools rather than complex finance applications

Important assumption: Students are not accountants. The system must guide decisions automatically, requiring no financial knowledge from the user.

1.2 Core Problem Statement

Students often receive a fixed amount of money intended to last several weeks or months. Despite good intentions, the money consistently runs out before the semester ends, causing stress, borrowing, and academic disruption. The root causes of this problem are:

1.3 Proposed Solution

Build a mobile application that acts as a financial guide — not just a tracker. The system converts total money into automatic weekly spending limits, tracks expenses in five seconds or fewer, surfaces real-time remaining balances, warns users before overspending becomes dangerous, and protects emergency savings automatically. Users perform zero financial calculations themselves.

1.4 Project Goals

User Goals

Understand how much can be safely spent each week

Avoid running out of money before the semester ends

Reduce financial stress caused by uncertainty

System Goals

Budget setup completable in under 2 minutes

Expense entry takes 5 seconds or fewer with 3 taps or fewer

Weekly spending status always visible without navigation

1.5 Scope — Version 1.0 (MVP)

Included

User account creation, login, and password reset

Budget setup wizard with automatic weekly calculation

Expense tracking with category quick-select

Dashboard with real-time remaining balance and status indicator

Spending warnings and push notifications

Emergency reserve and savings protection

Expense history and basic spending reports

Admin panel for system management and user support

Excluded from MVP

Bank integrations and automatic transaction import

Cryptocurrency or investment tracking

Advanced accounting reports or AI predictions

Multi-currency support

1.6 Key Constraints

Students may have slow or intermittent internet connections

Many users rely on low-end Android mobile phones

Users may forget to track expenses daily — entry must be effortless

Financial literacy varies widely — all language must be plain English

Conclusion: Simplicity and clarity are more important than feature quantity.

1.7 Early Risk Register

1.8 One-Sentence Product Definition

2. System Outputs (Deliverables to User)

3. Functional Requirements

3.1 User Account Management

3.2 Budget Setup

3.3 Budget Dashboard

3.4 Expense Management

3.5 Alerts & Warnings

3.6 Emergency Fund Tracking

3.7 History & Reports

4. Non-Functional Requirements

4.1 Performance

4.2 Reliability

4.3 Usability

4.4 Security

4.5 Scalability

4.6 Maintainability

5. Business Rules

MVP Feature Priority

6. Budget Categories

Key distinction: Protected money is never included in weekly spending limits. Only spendable money is used in weekly planning and feasibility calculations.

7. Budget Setup Inputs

7.1 Core Inputs

Total available money (TZS)

Budget duration (weeks or months — converted to total weeks internally)

7.2 Lifestyle Cost Inputs

Food

Average breakfast cost per meal

Average lunch cost per meal

Average dinner cost per meal

Transport

Cost per trip

Trips per day

Campus days per week

Academic

Estimated weekly academic expenses (printing, stationery, materials)

7.3 Minimum Threshold Inputs

To enable intelligent solutions when the budget is infeasible, the system also captures user-defined minimums. These represent the absolute lowest the user can realistically spend in each category.

Minimum breakfast, lunch, and dinner costs

Minimum essential trips per week (classes, groceries, emergencies)

Minimum weekly academic expenses

Minimum emergency fund floor (amount that must never be touched)

Minimum savings floor (amount that must be preserved regardless)

7.4 Future Income Inputs (Optional)

Does the user expect additional income during this period? (Yes / No)

Expected amount in TZS

Expected week of arrival

Certainty level: Very Certain / Somewhat Certain / Just Planning

8. Calculation Order

The following order is mandatory. Deviating from it produces logical inconsistencies where spending limits appear achievable when they are not.

Step 1 — Convert Duration to Weeks

Step 2 — Protect Savings First

Step 3 — Protect Emergency Reserve

Step 4 — Compute Spendable Money

Step 5 — Calculate Safe Weekly Budget

9. Living Cost Estimation

10. Feasibility Check

After calculating weekly_required, the system computes: difference = weekly_budget − weekly_required

When infeasible, Personal and Safety Buffer categories receive ZERO allocation until the gap is resolved.

11. Feasibility Solutions (Infeasible Budget)

Solution 1 — Essential Cost Reduction

The system presents the user's current estimates alongside their own stated minimums, showing the potential savings available in each category. The user selects a combination of reductions that closes the gap, choosing from slider controls bounded by their stated minimums. The system recalculates after each adjustment.

Solution 2 — Protection Reduction

If essential costs cannot be reduced enough, the system calculates the available headroom in the protected funds — the difference between actual protected amounts and the user's stated floors. The user can release some of this headroom into spendable money, but the floor amounts are never violated.

Solution 3 — Duration Extension with Future Income

If future income was declared during setup, the system incorporates it. Three options are presented: wait for the income to arrive (creating a tight period before it arrives), extend the budget duration to spread money more evenly, or combine a partial protection release with the future income for a balanced outcome.

Solution 4 — Bare Essentials Mode

The last resort. The system calculates whether the absolute minimum survival cost (using all user-defined minimums) is achievable within the weekly budget. If it is, the gap was actually solvable — the user underestimated their own minimums. If even survival minimum exceeds the weekly budget, a Crisis Report is generated showing exactly which week the money will be depleted, accompanied by links to university financial support resources.

12. Allocation After Feasibility Passes

Once difference ≥ 0, the remaining flexible weekly money is distributed as follows:

All weekly allocations are then multiplied by total_weeks to produce the semester-total allocation for each category. The sum of all six category totals must equal total_money exactly — this is enforced as a hard validation rule.

13. Design Philosophy

The student application follows a mobile-first, dark-themed design with a calm, modern aesthetic. The colour palette uses deep navy backgrounds, teal and green as primary action colours, amber for warnings, and red for danger states. This traffic-light system is applied consistently across every screen: green means safe, amber means caution, red means danger. Users understand their financial status at a glance without needing to read numbers.

Typography is kept clean and highly legible at small sizes. Financial figures are displayed in larger, bolder typefaces. All labels use plain everyday language — no financial jargon appears anywhere in the interface.

13.1 Navigation Structure

The app is divided into two zones. The Onboarding Flow is passed through once: Splash, Register or Login, Budget Setup Wizard (4 steps), and Feasibility Check. After completing setup, the user enters the Main Application, navigated by a persistent five-tab bottom navigation bar: Home (Dashboard), Add Expense, History, Reports, and Profile.

14. Onboarding Flow Screens

The screen opens with a large rounded square logo icon containing a money bag symbol. The application name is displayed in two large bold lines. A three-line tagline explains the app value in plain terms. Three feature chips display: Auto Weekly Limit, 5-sec Entry, and Protected Savings. Two stacked buttons at the bottom lead to Create Free Account (green primary) and Log In (ghost secondary).

Four labelled input fields stack vertically. A full-width green 'Create Account' button sits below. A divider separates it from Google and Facebook social sign-in buttons. A link at the bottom switches to the Login variant, which shows only email and password fields plus a Forgot Password link.

Duration pill buttons offer presets: 4 weeks, 6 weeks, 10 weeks, 1 semester, Custom. A Calculated Preview card below updates instantly on each duration change, showing the Emergency Reserve deduction (amber), Savings deduction (green), and the resulting Safe Weekly Limit (large teal numeral). The user sees consequences of their choice immediately with zero calculation required.

Three meal cards (Breakfast, Lunch, Dinner) display in a horizontal row with time-of-day icons and TZS cost fields. The Transport section uses tap-to-select campus day pills (3, 4, 5). The Academic section uses a single input field. A teal information panel at the bottom introduces minimum thresholds with a tappable '+ Set minimums' link that expands an optional but recommended additional section.

When infeasible, a two-column comparison grid shows the weekly limit (green) vs estimated costs (red) side by side. A red alert banner shows the exact shortfall. Four solution cards follow, numbered and colour-coded. Each is tappable to expand or navigate to its detail. When feasible, the warning icon is replaced by a green checkmark and a single 'Go to My Dashboard' button is shown.

15. Main Application Screens

Opens with a personalised greeting and waving hand emoji. Total remaining balance is shown in the largest typography on any screen, with a coloured status badge (green Safe Track, amber Use Caution, red Overspending). A gradient weekly budget card shows remaining TZS and days left this week with a progress bar. Alert banners appear below in amber or red when warning conditions are triggered. A 2×2 category grid shows Food, Transport, Academic, and Personal balances, each coloured by current status.

Large amount display with blinking cursor updates in real time. Five category pill buttons (Food, Transport, Academic, Personal, Other) provide instant category selection with one tap. An optional note field sits below. A custom numeric keypad fills the lower half of the screen — standard telephone grid plus a 000 key for round thousands. A full-width green Save Expense button is the third and final required tap.

A horizontally scrollable category filter row (All, Food, Transport, Academic, Personal) sits at the top. A weekly summary bar below shows total spent vs weekly limit with a progress bar. Expense rows use category-coloured icon backgrounds, bold names, muted timestamps, and red negative TZS amounts on the right.

A donut chart shows spending by category with colour-coded arcs (green Food, amber Transport, teal Academic, purple Personal). A legend table below provides category name, percentage, and TZS amount for accessibility. A horizontal bar chart shows weekly spending trends. A teal projection banner at the bottom predicts the week the budget will be depleted at the current spending rate.

Two large cards — Emergency Reserve in amber-tinted styling with a shield and lock icon, Savings in green-tinted styling with a diamond and lock icon. Each shows the TZS amount, the percentage of total budget, and the floor amount on a progress bar. A summary table below shows Total Protected, Total Spendable, and Protection Floor. An info banner confirms these funds are never automatically spent.

Opens with a profile row showing the user's initials avatar, name, email, and Active Budget badge. Three settings groups follow: Notifications (Weekly Alerts, Overspend Warnings, Email Notifications — each with a toggle), Budget (Edit Budget Setup, Protection Floors, Add Future Income — each with a chevron), and Account (Change Password, Export Data, Log Out in red).

16. Student App UX Principles

Speed Above All Else

Every decision on the Add Expense screen eliminates overhead. Custom keypad avoids keyboard animation delays. Date defaults to today. Category chips are large tap targets. Save button is full-width at thumb position.

Status Always Visible

The user should never need to navigate to discover their status. The dashboard surfaces good news and bad news proactively. Alert banners appear without requiring any action.

Protection is Visual

Lock icons, distinct colours, and a separate screen ensure protected funds are never confused with spendable money. Visual language creates intuitive understanding without explanation.

Plain Language Throughout

No financial jargon anywhere. All labels, alerts, and error messages are written as conversational sentences a knowledgeable friend would use.

Guided, Not Instructed

The wizard asks simple lifestyle questions and shows consequences in live previews. The feasibility check offers specific ranked solutions — it never simply tells the user they have failed.

17. Admin Panel Overview

The admin panel is a completely separate React web application deployed at a different URL from the student app. It shares the same backend API and database but has its own login system, session management, and interface. Students cannot access it in any way. It is designed for efficiency and information density — not for delight — because admin users are professionals with specific tasks to accomplish.

The visual language uses a light background with navy and blue structural colours. Red, amber, and green are used exclusively as status indicators — never decoratively. Any admin scanning any screen can identify problems by colour alone.

17.1 Admin Roles

18. Role Permission Matrix

Note: Limited access means Support Admin can view accounts and trigger password reset email. They cannot suspend, delete, or edit any account.

19. Admin Screen Designs

Split-panel layout: left navy panel shows application name and personnel-only reminder; right panel contains the login form. On correct credentials, form transitions to a 6-digit TOTP input view with a countdown timer. Failed attempts show an inline red banner without disrupting the layout.

Persistent left sidebar navigation across all admin screens. Main area: four metric cards (Total Registered Users, Active Budgets, Expenses Recorded Today, System Uptime). A 30-day time-series line chart (registrations, expenses, logins) occupies the left two-thirds. A live Active Alerts panel on the right lists unresolved alerts by severity. Two smaller panels below show Top 5 Active Users and Recent Registrations.

Search field (real-time by name and email), Status filter dropdown (All, Active, Suspended, Deleted), and date range picker sit in a toolbar. The table columns are: Name (with avatar), Email, Registered, Last Login (with relative time), Status badge, Budget indicator, and Actions (three-dot menu). Destructive actions require a confirmation dialog. Pagination with 25/50/100 rows per page. CSV export for Super Admins.

Breadcrumb navigation at top. Profile header card shows avatar, name, email, status badge, dates, and quick-action buttons on the right. Left column (40%) shows Account Details. Right column (60%) shows a 20-item Recent Activity timeline with timestamps and event type labels. Two tab buttons navigate to Budget Review and Expense Log sub-screens.

Two-column detail table: left column lists all wizard inputs; right column shows calculated outputs. A mathematical integrity check panel below confirms or flags whether allocations balance to total money exactly. A Feasibility Result section shows which solution was applied during setup and what adjustments were made.

Filter toolbar: category dropdown, date range picker, and week number selector. Expense table columns: Date and Time, Category (badge), Amount (right-aligned, red), Note, Budget Week. A running weekly total row after each week's expenses shows whether the limit was exceeded. CSV export for Super Admins.

Three metric boxes at top: Critical Errors, Warnings, and Informational Events (all last 24 hours, real-time). Four combinable filters: Severity, date-time range, free-text search, and User ID. Dense log table with timestamp, severity badge, event type, message, and User ID. Clicking any row expands a full stack trace inline. Acknowledge button on critical errors creates an auditable record of when each error was reviewed.

A full-width green (success) or red (failure/overdue) status banner is the first element the admin sees. A 30-entry backup history table shows Date, Type (Automated / Manual), Duration, File Size, Status, and Download link. Failed rows are red with a View Error link. A prominent 'Run Manual Backup Now' button opens a confirmation dialog before executing.

Admin accounts table shows Name, Email, Role, Date Created, Last Login, Status, and Actions (Edit Role, Deactivate). Deactivated accounts remain visible for access history. An 'Add New Admin' button opens a slide-in panel with three fields; submission sends an onboarding email with setup instructions. An immutable Audit Log panel below records all 50 most recent admin management actions permanently.

20. Admin Panel UX Principles

Density Over Simplicity

Tables show up to 50 rows. Detail panels show multiple data categories simultaneously. Every pixel is used purposefully.

Status Colour is Absolute

Red means a problem. Amber means a warning. Green means healthy. These meanings never change across any admin screen.

Read-Only by Default

Every user data screen defaults to read-only. Modification buttons are separated, require explicit clicks, and show confirmation dialogs.

All Actions are Auditable

Every meaningful action is permanently recorded with admin identity and timestamp. These records cannot be deleted.

Role Enforcement is Invisible but Absolute

Support Admins simply do not see restricted screens, buttons, or menu items. No permission error screens are ever shown.

21. Student App — Flutter (Mobile)

22. Admin Panel — React (Web)

23. Backend — Node.js (Shared API)

24. Database

25. Infrastructure and Deployment

26. Development Tooling

27. System Communication Flow

STUDENT BUDGET MANAGER
Complete Project Documentation
─────────────────────────────────
Version 1.0  |  MVP Specification
Flutter (Student App)  +  React (Admin Panel)  +  Node.js Backend
Problem Definition  ·  Requirements  ·  Budget Logic  ·  UI/UX  ·  Admin Panel  ·  Technology Stack

Document Contents
Part I   —   Problem Definition & Project Foundation
Part II  —   Software Requirements Specification (SRS)
Part III —   Budget Calculation Logic & Business Rules
Part IV  —   Student App UI/UX Design Specification (11 Screens)
Part V   —   Admin Panel UI/UX Design Specification (9 Screens)
Part VI  —   Full Technology Stack

PART I
Problem Definition
Project Foundation — Who, What, Why, and Scope

Project Name | Student Budget Manager

Project Type | Mobile-First Application (Flutter for students, React for admin)

Target Users | University and college students receiving lump-sum semester allowances

Core Purpose | Convert fixed lump-sum money into safe weekly spending limits and track daily expenses

Version Scope | MVP — Version 1.0

Platform | Flutter (Android & iOS) for students · React web for admin panel

Cause | Explanation

Lump-sum thinking | Users see total money instead of time-based spending limits

No spending visibility | Users do not know how fast their money is disappearing week by week

Behavioural bias | Early overspending feels safe because the total amount still looks large

Complex tools | Traditional finance apps require too much effort and are built for salaried adults

Lack of prediction | Users are warned only after money is already gone, not before

Risk | Likelihood | Impact | Mitigation

Users stop using app after setup | High | High | Make expense entry ≤ 5 seconds and ≤ 3 taps

Overly complex interface discourages use | Medium | High | Minimal UI; guided setup wizard; plain-language labels

Incorrect budget calculations erode trust | Low | Critical | Unit tests on all calculation logic; formula review

Data loss due to server or database failure | Low | Critical | Daily automated backups; error logging

Slow performance on low-end mobile devices | Medium | High | Flutter native compilation; lightweight assets

Financial literacy gap causes confusion | High | Medium | Contextual help tooltips; visual traffic-light indicators

A mobile application that helps students safely distribute semester money across time, tracking daily expenses automatically, and warning them before the money runs out.

PART II
Software Requirements Specification
What the system must do, and how well it must do it

Output | Description | When Produced

Budget Plan | Weekly spending limit + category allocations for all 6 categories | After budget setup

Dashboard View | Real-time remaining balance, weekly budget left, days remaining, visual status indicator | On every login / after expense

Feasibility Report | Whether entered budget can cover estimated living costs; if not, 4 progressive solutions | During budget setup

Expense Log | Timestamped list of all entered expenses with category, amount, and date | Continuously updated

Spending Alerts | Notifications when weekly spending is high or money is on track to run out early | Triggered automatically

Category Summaries | Weekly and total spend per category (Food, Transport, Academic, Personal, Other) | On demand from History page

Crisis Report | Week-by-week projection showing when money will be depleted if budget is unresolvable | Triggered by Solution 4 logic

ID | Requirement | Priority

FR-01 | The system shall allow users to register with a valid email address and password | High

FR-02 | The system shall allow users to log in and log out securely | High

FR-03 | The system shall provide a password reset flow via email | High

FR-04 | The system shall store user profile data (name, email) securely | High

FR-05 | Each user's budget data shall be isolated and inaccessible to other users | High

ID | Requirement | Priority

FR-06 | The system shall allow users to enter total available money and budget duration | High

FR-07 | The system shall automatically compute weekly spending limit from total money and duration | High

FR-08 | The system shall collect lifestyle cost inputs: meal costs, transport costs, academic costs | High

FR-09 | The system shall collect user-defined minimum thresholds for food, transport, and academic | High

FR-10 | The system shall apply Emergency Reserve of 10% and Savings of 5% by default, with option to adjust | High

FR-11 | The system shall allow users to define minimum floors for Emergency and Savings funds | Medium

FR-12 | The system shall collect optional future income data (amount, expected week, certainty level) | Medium

FR-13 | The system shall perform a feasibility check comparing weekly budget vs estimated weekly living costs | High

FR-14 | The system shall present four progressive solutions when budget is infeasible | High

FR-15 | Budget setup must be completable in under 2 minutes | High

ID | Requirement | Priority

FR-16 | The system shall display total remaining money immediately after login | High

FR-17 | The system shall display the remaining weekly budget and days left in the current week | High

FR-18 | The system shall show a visual spending status indicator (Safe / Warning / Danger) | High

FR-19 | The system shall display allocations per category (Emergency, Savings, Essentials, Academic, Personal, Safety Buffer) | High

FR-20 | The dashboard shall refresh automatically after each expense entry without manual reload | High

ID | Requirement | Priority

FR-21 | The system shall allow users to add an expense by entering an amount, selecting a category, and confirming a date | High

FR-22 | The system shall provide quick-select category buttons: Food, Transport, Academic, Personal, Other | High

FR-23 | The system shall allow users to edit or delete a previously entered expense | High

FR-24 | Expense entry shall complete in 5 seconds or fewer | High

FR-25 | The system shall reject negative expense values | High

FR-26 | The system shall warn the user if an expense would cause the remaining balance to go negative | Medium

ID | Requirement | Priority

FR-27 | The system shall alert users when weekly spending exceeds the safe weekly limit | High

FR-28 | The system shall project money exhaustion date based on current spending rate and warn users | High

FR-29 | The system shall notify users when the weekly budget is nearly exhausted (less than 10% remaining) | High

FR-30 | Alerts shall appear on the dashboard and optionally as push/email notifications | Medium

ID | Requirement | Priority

FR-31 | The system shall reserve and display Emergency Reserve money separately from spendable money | High

FR-32 | The system shall prevent Emergency Reserve from being included in daily spending calculations | High

FR-33 | The system shall display the current Emergency Reserve balance at all times | Medium

ID | Requirement | Priority

FR-34 | The system shall allow users to view a chronological list of all past expenses | Medium

FR-35 | The system shall display weekly spending summaries by category | Medium

FR-36 | The system shall show simple spending patterns (e.g., which category consumes the most) | Low

FR-37 | Advanced financial analytics and AI predictions are excluded from MVP scope | N/A (future)

ID | Requirement | Metric

NFR-01 | All pages shall load within 2 seconds on average mobile internet | ≤ 2 seconds

NFR-02 | Expense saving response time shall be under 1 second | < 1 second

NFR-03 | Dashboard shall update immediately after expense entry | No perceptible delay

NFR-04 | Budget calculations shall complete in under 3 seconds | < 3 seconds

ID | Requirement | Metric

NFR-05 | The system shall maintain at least 99% uptime | ≥ 99% availability

NFR-06 | No previously saved expense data shall be lost | Zero data loss

NFR-07 | Automatic database backups shall run daily | Daily backup

NFR-08 | The system shall handle unexpected failures gracefully with user-facing error messages | No silent failures

ID | Requirement | Metric

NFR-09 | A new user shall be able to complete budget setup in under 2 minutes | < 2 minutes

NFR-10 | Expense entry shall require no more than 3 taps/clicks | ≤ 3 interactions

NFR-11 | The interface shall be fully functional on mobile screens | Mobile-first

NFR-12 | Users with limited financial literacy shall understand the dashboard without training | Self-explanatory UI

NFR-13 | All error messages shall be written in plain, non-technical language | Plain English

ID | Requirement | Metric

NFR-14 | All passwords shall be stored using a strong hashing algorithm (bcrypt) | No plaintext passwords

NFR-15 | All user inputs shall be validated and sanitized to prevent injection attacks | Input validation

NFR-16 | Users shall not be able to access any other user's data | Data isolation

NFR-17 | All data transmission shall use HTTPS encryption | HTTPS only

NFR-18 | User sessions shall expire after a defined period of inactivity | Session timeout

ID | Requirement | Note

NFR-19 | The system shall support multiple concurrent users without performance degradation | Multi-user ready

NFR-20 | The database shall handle growing expense records without restructuring | Scalable schema

NFR-21 | Architecture shall allow future mobile app integration without backend redesign | API-ready design

ID | Requirement | Note

NFR-22 | Codebase shall follow a consistent naming convention and folder structure | Clean code

NFR-23 | All core business logic shall have unit tests | Tested logic

NFR-24 | System logs shall capture errors and key events for debugging | Logging enabled

NFR-25 | New features shall be addable without breaking existing functionality | Modular architecture

Rule ID | Business Rule

BR-01 | Savings are protected first: savings_total = total_money × 0.05

BR-02 | Emergency Reserve is protected second: emergency_total = total_money × 0.10

BR-03 | Spendable money = total_money − savings_total − emergency_total

BR-04 | Weekly budget = spendable_money ÷ total_weeks

BR-05 | Personal and Safety Buffer receive zero allocation until feasibility check passes

BR-06 | User-defined minimums and protection floors can never be violated automatically — only by explicit user choice

BR-07 | An expense amount must be greater than zero

BR-08 | Total allocations across all categories must equal total_money exactly

BR-09 | Emergency Reserve cannot be used in daily spending calculations

BR-10 | Solutions 1–4 must be offered in sequence before declaring a budget unresolvable

Priority | Features / Requirements

High — Must Have | User login/registration, budget setup with auto-calculations, feasibility check, dashboard, expense tracking, spending alerts, emergency fund separation

Medium — Should Have | Password reset, future income input, protection floor configuration, push/email alerts, expense history view, weekly summaries

Low — Post-MVP | Advanced analytics, spending pattern graphs, AI predictions, bank integrations, multi-currency support

PART III
Budget Calculation Logic
Business Rules, Formulas, Feasibility Engine & Solutions

Category | Purpose | Type

Emergency Reserve | Unexpected events — never touched in normal spending | Protected

Savings | Future financial stability — grows throughout the semester | Protected

Essentials | Food and transport combined — required weekly spending | Required

Academic | Study-related costs: printing, stationery, materials | Required

Personal | Flexible lifestyle spending — allocated after feasibility passes | Adjustable

Safety Buffer | Small margin against estimation errors and rounding | Stabilizer

total_weeks = duration_days ÷ 7
Example: 2.5 months ≈ 10 weeks

savings_total = total_money × 0.05  (recommended 5%)

emergency_total = total_money × 0.10  (recommended 10%)

spendable_money = total_money − savings_total − emergency_total
Example: 600,000 − 30,000 (savings) − 60,000 (emergency) = 510,000 spendable

weekly_budget = spendable_money ÷ total_weeks
Example: 510,000 ÷ 10 weeks = 51,000 TZS per week — this is the safe weekly limit

Cost Component | Formula

Daily food cost | breakfast + lunch + dinner

Weekly food cost | daily_food × 7

Weekly transport cost | trip_cost × trips_per_day × campus_days

Weekly essentials | weekly_food + weekly_transport

Weekly academic | user-provided estimate

Total weekly required | weekly_essentials + weekly_academic

Case | Condition | Action

A — Feasible | difference ≥ 0 | Proceed to flexible money distribution and allocation

B — Infeasible | difference < 0 | Trigger the Solution Engine (Solutions 1–4 in sequence)

Category | Allocation Logic

Personal Spending | 70–80% of remaining weekly money after required costs

Safety Buffer | 20–30% of remaining weekly money after required costs

PART IV
Student App UI/UX Design
11 Screens — Flutter Mobile Application

SCREEN 01   Splash / Onboarding
Entry point — first impression and value proposition

Purpose | Introduce the application and direct users to register or log in

Background | Deep navy with a subtle radial green glow centred on the logo

Navigation To | Screen 02 Register or Screen 02 Login

SCREEN 02   Register / Login
Account creation and secure authentication

Form Fields | Full Name, University Email, Password, Confirm Password

Validation | Green tick on valid email; inline error on mismatched passwords; green border on active field

Navigation To | Screen 03 for new users · Screen 06 Dashboard for returning users

SCREEN 03   Budget Setup — Money & Duration
Wizard Step 1 & 2: total money entry and duration selection

Wizard Position | Step 2 of 4 (Step 1 collects total money on its own screen)

Progress Indicator | Four horizontal bars at top — completed steps green, active step green-to-teal gradient, future steps grey

Navigation To | Screen 04 Living Costs

SCREEN 04   Budget Setup — Living Costs & Minimums
Wizard Step 3: meal costs, transport, academic expenses, minimum thresholds

Key Principle | Inputs are used to check feasibility — not to restrict spending, but to plan it intelligently

Navigation To | Screen 05 Feasibility Check

SCREEN 05   Feasibility Check
System result: whether the budget can cover estimated living costs

Two States | Feasible: green checkmark, proceed to dashboard. Infeasible: amber warning, 4 solution cards.

Behaviour | System runs automatically after Step 3 — user does not trigger it manually

Navigation To | Screen 06 Dashboard when feasibility achieved · solution screens when not

SCREEN 06   Dashboard (Home)
Central hub — shown on every login — real-time financial status

Frequency | Seen on every login and every Home tab tap — the primary screen of the app

Auto-refresh | All values update automatically after every expense — no manual reload needed

Navigation To | All five bottom nav tabs · category cards tappable for detail

SCREEN 07   Add Expense
Fastest screen — ≤5 seconds, ≤3 taps required

Access | Centre plus button in bottom nav — visually larger than other nav icons

Validation | Negative amounts blocked; over-balance amounts trigger warning before confirming

Navigation To | Returns to Dashboard after save; balance updates automatically

SCREEN 08   Expense History
Chronological log with category filters and weekly summaries

Organisation | Grouped by date, newest first — each group labelled with day and date

Edit / Delete | Tapping any row opens an edit sheet; a red delete option is available in the same sheet

Navigation To | Edit sheet returns to History · bottom nav to any main screen

SCREEN 09   Reports & Analytics
Spending breakdown and weekly trend — simple charts, MVP scope

Filters | This Semester, This Month, This Week — pill selector at top

MVP Scope | Donut chart and bar chart only — AI predictions excluded per SRS

Navigation To | Informational only — bottom nav to any main screen

SCREEN 10   Protected Funds
Emergency reserve and savings — locked from daily spending

Key Design | Lock icons, amber tint for emergency, green tint for savings — visually distinct from all spendable screens

Access | From Profile tab or Dashboard link

Navigation To | Budget Settings to adjust floors · Dashboard or Profile

SCREEN 11   Profile & Settings
Account management, notifications, budget controls

Access | Profile icon in bottom navigation bar

Security | Log Out displayed in red to distinguish it as a destructive action

Navigation To | Budget wizard (edit), Protection Floors, Future Income, Change Password, Log Out

PART V
Admin Panel UI/UX Design
9 Admin Screens — React Web Application — Internal Use Only

Role | Who Holds It | Scope

Super Admin | Developer / Technical Lead | Full access to all 9 screens including server health, error logs, backups, and admin user management

Support Admin | University Helpdesk Staff | Read-only access to user accounts and budgets, password reset capability only. No access to server screens.

Screen / Feature | Super Admin | Support Admin

Admin Login | Full Access | Full Access

System Overview Dashboard | Full Access | Read Only

User Management Table | Full Access | Limited

Individual User Detail | Full Access | Read Only

Budget Review (per user) | Full Access | Read Only

Expense Log (per user) | Full Access | Read Only

System Error Logs | Full Access | No Access

Backup Status and Controls | Full Access | No Access

Admin User Management | Full Access | No Access

SCREEN A01   Admin Login
2FA enforced — split-panel layout with TOTP verification

Purpose | Authenticate admin users with email, password, and mandatory second factor

2FA Method | Time-based One-Time Password (TOTP) via Google Authenticator or Authy

Session Rules | Super Admin: 30 minutes inactivity timeout. Support Admin: 60 minutes.

Lockout | 5 consecutive failed attempts locks the account for 15 minutes and sends an email alert

Roles | All Admins

SCREEN A02   System Overview Dashboard
First screen after login — 4 metric cards, activity chart, live alerts

Purpose | Complete picture of system health, user activity, and active alerts immediately after login

Refresh Rate | Key metrics every 60 seconds; error alerts real-time via background connection

Roles | All Admins (server metrics and alerts panel visible to Super Admin only)

SCREEN A03   User Management Table
Searchable, filterable, sortable directory of all student accounts

Purpose | Find, review, and take action on any user account

Actions | Super Admin: View, Reset Password, Suspend (amber), Delete (red). Support Admin: View, Reset Password.

Roles | All Admins

SCREEN A04   Individual User Detail
Read-only profile, account stats, and 20-event activity timeline

Purpose | Complete read-only view of one user's account for support investigation

Editing | No field is editable by any admin role — view only, always

Roles | All Admins

SCREEN A05   Budget Review
Read-only inputs-vs-outputs table with mathematical integrity check

Purpose | Verify that the budget setup wizard produced correct results for a specific user

Integrity Check | Automatically verifies all category allocations sum to total money entered

Roles | All Admins

SCREEN A06   Expense Log
Read-only expense history per user with weekly totals and CSV export

Purpose | View and verify the complete expense history for a specific user

Editing | Read-only. Admins cannot add, edit, or delete any expense.

Roles | All Admins

SCREEN A07   System Error Logs
Real-time log viewer — Super Admin only

Purpose | Monitor, search, and investigate all system errors and significant events

Log Sources | Application errors, database errors, API errors, authentication failures, calculation anomalies

Roles | Super Admin only

SCREEN A08   Backup Status and Controls
Database backup monitoring and manual trigger — Super Admin only

Purpose | Verify automated daily backups are running and trigger manual backups when needed

SRS Link | Directly implements NFR-07: Automatic database backups shall run daily

Roles | Super Admin only

SCREEN A09   Admin User Management
Create, manage, and audit all admin accounts — Super Admin only

Purpose | Create new admin accounts, assign roles, and deactivate access when staff leave

Security Note | Every action is permanently logged — records cannot be deleted by any user including Super Admins

Roles | Super Admin only

PART VI
Full Technology Stack
Flutter + React + Node.js + PostgreSQL — Complete Architecture

Layer | Technology | Purpose

Language | Dart | Primary language for all Flutter code

Framework | Flutter | Cross-platform native mobile — Android and iOS from one codebase

State Management | Riverpod | Manages app-wide state — balance, budget data, expense list

Navigation | Go Router | Screen routing and deep linking between all 11 screens

HTTP Client | Dio | API calls to the backend with interceptors for JWT auth tokens

Local Storage | Hive | Offline caching of budget and expense data for low connectivity

Secure Storage | Flutter Secure Storage | Stores JWT tokens safely on device keychain

Charts | FL Chart | Donut chart and bar chart on the Reports screen

Forms & Validation | Flutter built-in + Formz | Budget setup wizard inputs and expense entry validation

Date / Currency | Intl package | Formatting TZS currency, dates, and week calculations

Push Notifications | Firebase Cloud Messaging | Spending alerts and weekly budget warnings delivered to device

Animations | AnimationController | Numpad tap feedback, screen transitions, progress bar animations

Testing | Flutter Test + Mockito | Unit tests for budget calculation logic and widget tests

Layer | Technology | Purpose

Language | TypeScript | Type-safe JavaScript across all admin frontend code

Framework | React 18 + Vite | Component-based UI with fast development builds and HMR

Styling | Tailwind CSS | Utility-first responsive styling for dense admin layouts

Routing | React Router v6 | Navigation between 9 admin screens with role-based route guards

Data Fetching | TanStack Query | Server state management, auto-refresh, loading and error states

Data Tables | TanStack Table | Sortable, filterable, paginated tables for User Management and Logs

Charts | Recharts | Activity line chart and backup history visuals on dashboard

Forms | React Hook Form + Zod | Admin login form, add admin form, filter controls with validation

Auth State | Zustand | Lightweight global store for admin session and role information

Date Handling | Day.js | Formatting timestamps across log entries and user activity

Testing | Vitest + React Testing Library | Component tests and integration tests for admin screens

Layer | Technology | Purpose

Language | TypeScript | Type safety across all backend logic and API routes

Runtime | Node.js 20 LTS | JavaScript server runtime — same language as admin frontend

Framework | Express.js | REST API routing, middleware stack, and request handling

ORM | Prisma | Type-safe database queries and automated schema migration management

Authentication | JSON Web Tokens (JWT) | Stateless session tokens for both student app and admin panel

Password Hashing | Bcrypt | Secure one-way hashing — implements SRS requirement NFR-14

Admin 2FA | Speakeasy | TOTP second-factor generation and verification for admin login

Input Validation | Zod | Schema validation for all incoming API request bodies

Email | Nodemailer + SendGrid | Password reset emails and admin onboarding invitations

Push Notifications | Firebase Admin SDK | Sends spending alert payloads to FCM for delivery to Flutter

Logging | Winston | Structured error and event logging feeding the admin log viewer

Rate Limiting | Express Rate Limit | Prevents brute force attacks on authentication endpoints

CORS | cors package | Controls which origins are permitted to call the API

Environment Config | dotenv | Manages environment variables across development and production

Testing | Jest + Supertest | Unit tests for budget calculation logic and API endpoint tests

Layer | Technology | Purpose

Primary Database | PostgreSQL 16 | Relational storage for Users, Budgets, Categories, Expenses, Alerts

ORM / Migrations | Prisma Migrate | Version-controlled schema changes with safe rollback capability

Connection Pooling | PgBouncer | Manages concurrent database connections efficiently under load

Backup | pg_dump + cron | Daily automated dumps — implements SRS requirement NFR-07

Layer | Technology | Purpose

Student App | Google Play Store + App Store | Native app installation — students install from official stores

Admin Panel Hosting | Vercel | CDN-served React build with automatic deploys on every GitHub push

Backend Hosting | Railway | Managed Node.js hosting with auto-deploy from GitHub

Database Hosting | Railway PostgreSQL | Managed PostgreSQL with daily automated backups included

File Storage | Cloudinary | Profile images and media upload storage (future use)

Push Notifications | Firebase Cloud Messaging | Delivery infrastructure for spending alerts to Flutter devices

SSL / HTTPS | Automatic via Railway + Vercel | Implements SRS requirement NFR-17 — HTTPS only

Environment Secrets | Railway + Vercel env vars | Secure storage of API keys, database URLs, JWT secrets

Monitoring | Sentry | Real-time error tracking for backend and admin frontend

Layer | Technology | Purpose

Version Control | Git + GitHub | Source control, team collaboration, pull request reviews

Flutter IDE | VS Code + Flutter ext or Android Studio | Flutter and Dart development and debugging environment

React IDE | VS Code + ESLint + Prettier | Admin frontend development with automatic linting and formatting

API Testing | Postman or Thunder Client | Manual testing of backend endpoints during development

DB Management | TablePlus or pgAdmin | Visual inspection and querying of PostgreSQL during development

CI/CD | GitHub Actions | Automated test runs and deployment triggers on every push to main

Code Quality | ESLint + Prettier + Dart Analyzer | Enforces consistent style and catches errors before commit

Containerisation | Docker (optional) | Consistent development environment across all team members

Connection | Protocol | Notes

Flutter app → Backend | HTTPS REST API via Dio | JWT token sent in Authorization header on every request

Admin React app → Backend | HTTPS REST API via TanStack Query | JWT + role claim verified by Express middleware on every route

Backend → PostgreSQL | TCP via Prisma + PgBouncer | All queries type-safe through generated Prisma client

Backend → Firebase | Firebase Admin SDK (server-side) | Pushes notification payloads to FCM for delivery

FCM → Flutter app | Firebase SDK (device-side) | Delivers spending alerts as device push notifications

Backend → SendGrid | HTTPS via Nodemailer | Sends transactional emails for password reset and admin invite

End of Complete Project Documentation
Student Budget Manager  |  Version 1.0  |  MVP Specification
Part I: Problem  ·  Part II: SRS  ·  Part III: Budget Logic  ·  Part IV: Student UI/UX  ·  Part V: Admin UI/UX  ·  Part VI: Tech Stack