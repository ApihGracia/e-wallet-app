# E-Wallet App Architecture

## Application Flow

```
┌─────────────────────────────────────────────────────────────┐
│                      Application Start                       │
│                         (main.dart)                          │
└────────────────────────┬────────────────────────────────────┘
                         │
                         ▼
                ┌────────────────┐
                │ Firebase Init  │
                └────────┬───────┘
                         │
                         ▼
                ┌────────────────┐
                │  Auth Wrapper  │
                └────────┬───────┘
                         │
         ┌───────────────┴───────────────┐
         │                               │
    Not Logged In                  Logged In
         │                               │
         ▼                               ▼
  ┌─────────────┐                ┌─────────────┐
  │Login Screen │                │ Home Screen │
  └──────┬──────┘                └──────┬──────┘
         │                               │
         │                               │
         ▼                               ▼
  ┌──────────────┐          ┌──────────────────────┐
  │Register      │          │  Main Features       │
  │Screen        │          │  - Transfer Money    │
  └──────────────┘          │  - Budget Management │
                            │  - Transaction       │
                            │    History           │
                            │  - Receive Money     │
                            └──────────────────────┘
```

## Screen Navigation Flow

```
┌──────────────────────────────────────────────────────┐
│                    Home Screen                       │
│  ┌────────────────────────────────────────────┐    │
│  │  Balance Card: $10,000.00                  │    │
│  └────────────────────────────────────────────┘    │
│                                                      │
│  Quick Actions:                                      │
│  ┌─────────┐ ┌─────────┐ ┌─────────┐ ┌─────────┐ │
│  │Transfer │ │ Budget  │ │ Trans.  │ │ Receive │ │
│  └────┬────┘ └────┬────┘ └────┬────┘ └────┬────┘ │
│       │           │           │           │        │
│       │           │           │           │        │
│       ▼           ▼           ▼           ▼        │
│  ┌─────────┐ ┌─────────┐ ┌─────────┐ ┌─────────┐ │
│  │Transfer │ │ Budget  │ │History  │ │ Dialog  │ │
│  │ Screen  │ │ Screen  │ │ Screen  │ │Show QR  │ │
│  └─────────┘ └─────────┘ └─────────┘ └─────────┘ │
│                                                      │
│  Recent Transactions                                 │
│  ┌────────────────────────────────────────────┐    │
│  │ ↑ To Jane Smith     -$100.00              │    │
│  │ ↓ From John Doe     +$50.00               │    │
│  └────────────────────────────────────────────┘    │
└──────────────────────────────────────────────────────┘
```

## Data Flow Architecture

```
┌─────────────────────────────────────────────────────┐
│                  Presentation Layer                  │
│  ┌───────────┐  ┌───────────┐  ┌───────────┐      │
│  │  Login    │  │   Home    │  │ Transfer  │      │
│  │  Screen   │  │  Screen   │  │  Screen   │      │
│  └─────┬─────┘  └─────┬─────┘  └─────┬─────┘      │
│        │              │              │             │
└────────┼──────────────┼──────────────┼─────────────┘
         │              │              │
         ▼              ▼              ▼
┌─────────────────────────────────────────────────────┐
│              State Management Layer                  │
│  ┌────────────────────────────────────────────┐    │
│  │         UserProvider (Provider)             │    │
│  │  - Current User                             │    │
│  │  - Balance                                  │    │
│  │  - Loading State                            │    │
│  └────────────────────────────────────────────┘    │
└────────────────────┬────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────┐
│                  Service Layer                       │
│  ┌─────────────┐  ┌────────────┐  ┌──────────┐    │
│  │   Auth      │  │Transaction │  │  Budget  │    │
│  │  Service    │  │  Service   │  │ Service  │    │
│  └──────┬──────┘  └──────┬─────┘  └────┬─────┘    │
│         │                │              │          │
└─────────┼────────────────┼──────────────┼──────────┘
          │                │              │
          ▼                ▼              ▼
┌─────────────────────────────────────────────────────┐
│                 Firebase Backend                     │
│  ┌─────────────┐  ┌────────────┐  ┌──────────┐    │
│  │  Firebase   │  │ Firestore  │  │Firestore │    │
│  │    Auth     │  │users       │  │budgets   │    │
│  └─────────────┘  │transactions│  └──────────┘    │
│                   └────────────┘                    │
└─────────────────────────────────────────────────────┘
```

## Database Schema Relationships

```
┌─────────────────────┐
│   users collection  │
│                     │
│  - uid (PK)        │◄─────────┐
│  - email           │          │
│  - fullName        │          │
│  - phoneNumber     │          │
│  - balance         │          │
│  - createdAt       │          │
└─────────────────────┘          │
                                 │
         ┌───────────────────────┼───────────────────────┐
         │                       │                       │
         │                       │                       │
┌────────▼──────────┐   ┌────────▼──────────┐  ┌───────▼─────────┐
│   transactions    │   │   transactions    │  │    budgets      │
│   (from user)     │   │   (to user)       │  │                 │
│                   │   │                   │  │  - budgetId(PK) │
│ - transactionId   │   │ - transactionId   │  │  - userId (FK)  │
│ - fromUserId (FK) │   │ - toUserId (FK)   │  │  - category     │
│ - toUserId        │   │ - fromUserId      │  │  - limitAmount  │
│ - amount          │   │ - amount          │  │  - spentAmount  │
│ - type            │   │ - type            │  │  - startDate    │
│ - category        │   │ - category        │  │  - endDate      │
│ - note            │   │ - note            │  │  - isActive     │
│ - createdAt       │   │ - createdAt       │  └─────────────────┘
└───────────────────┘   └───────────────────┘
```

## Service Layer Architecture

```
┌──────────────────────────────────────────────────────────┐
│                     Auth Service                          │
├──────────────────────────────────────────────────────────┤
│  Methods:                                                 │
│  • signUpWithEmail()      - Create new user              │
│  • signInWithEmail()      - Login user                   │
│  • signOut()              - Logout user                  │
│  • getUserData()          - Fetch user info              │
│  • updateBalance()        - Update user balance          │
│  • searchUsers()          - Find users by email/phone    │
└──────────────────────────────────────────────────────────┘

┌──────────────────────────────────────────────────────────┐
│                 Transaction Service                       │
├──────────────────────────────────────────────────────────┤
│  Methods:                                                 │
│  • sendMoney()            - Transfer between users       │
│  • getUserTransactions()  - Get user's transactions      │
│  • getRecentTransactions()- Get recent transactions      │
│  • createBudgetExpense()  - Create expense transaction   │
│                                                           │
│  Features:                                                │
│  ✓ Atomic transactions (Firestore transactions)          │
│  ✓ Balance validation                                    │
│  ✓ Real-time updates (streams)                           │
└──────────────────────────────────────────────────────────┘

┌──────────────────────────────────────────────────────────┐
│                   Budget Service                          │
├──────────────────────────────────────────────────────────┤
│  Methods:                                                 │
│  • createBudget()         - Create new budget            │
│  • getUserBudgets()       - Get user's budgets           │
│  • updateBudgetSpent()    - Update spent amount          │
│  • addExpenseToBudget()   - Add expense to budget        │
│  • deleteBudget()         - Deactivate budget            │
│  • getBudgetByCategory()  - Find budget by category      │
└──────────────────────────────────────────────────────────┘
```

## State Management Flow

```
┌────────────────────────────────────────────────────┐
│                 User Action                         │
│  (Button Press, Form Submit, etc.)                 │
└─────────────────────┬──────────────────────────────┘
                      │
                      ▼
┌────────────────────────────────────────────────────┐
│              Widget calls Service                   │
│  (e.g., TransactionService.sendMoney())            │
└─────────────────────┬──────────────────────────────┘
                      │
                      ▼
┌────────────────────────────────────────────────────┐
│           Service updates Firebase                  │
│  (Firestore write, Auth call, etc.)                │
└─────────────────────┬──────────────────────────────┘
                      │
                      ▼
┌────────────────────────────────────────────────────┐
│          Provider notifies listeners                │
│  (UserProvider.refreshUser())                      │
└─────────────────────┬──────────────────────────────┘
                      │
                      ▼
┌────────────────────────────────────────────────────┐
│              Widgets rebuild                        │
│  (Consumer<UserProvider> rebuilds)                 │
└────────────────────────────────────────────────────┘
```

## Transaction Processing Flow

```
┌─────────────────────────────────────────────────────┐
│  User initiates transfer ($100 from A to B)         │
└──────────────────────┬──────────────────────────────┘
                       │
                       ▼
┌─────────────────────────────────────────────────────┐
│  1. Validate: Check if User A has $100              │
└──────────────────────┬──────────────────────────────┘
                       │
                       ▼
┌─────────────────────────────────────────────────────┐
│  2. Start Firestore Transaction (atomic)            │
│     ┌─────────────────────────────────────┐        │
│     │  a. Deduct $100 from User A         │        │
│     │  b. Add $100 to User B              │        │
│     │  c. Create transaction record       │        │
│     └─────────────────────────────────────┘        │
└──────────────────────┬──────────────────────────────┘
                       │
         ┌─────────────┴─────────────┐
         │                           │
    SUCCESS                        FAIL
         │                           │
         ▼                           ▼
┌──────────────────┐        ┌──────────────────┐
│ All changes      │        │ All changes      │
│ committed        │        │ rolled back      │
│ ✓ Balances       │        │ ✗ No changes     │
│   updated        │        │   made           │
│ ✓ Transaction    │        │ ✗ Show error     │
│   recorded       │        │                  │
└──────────────────┘        └──────────────────┘
```

## Budget Tracking Flow

```
┌─────────────────────────────────────────────────┐
│  User creates budget: Food - $500/month         │
└──────────────────┬──────────────────────────────┘
                   │
                   ▼
┌─────────────────────────────────────────────────┐
│  Budget stored in Firestore                     │
│  {                                              │
│    category: 'food',                            │
│    limitAmount: 500,                            │
│    spentAmount: 0                               │
│  }                                              │
└──────────────────┬──────────────────────────────┘
                   │
                   ▼
┌─────────────────────────────────────────────────┐
│  User adds expense: $50 groceries               │
└──────────────────┬──────────────────────────────┘
                   │
                   ▼
┌─────────────────────────────────────────────────┐
│  1. Deduct $50 from user balance                │
│  2. Add $50 to budget spentAmount               │
│  3. Create transaction record (type: 'budget')  │
└──────────────────┬──────────────────────────────┘
                   │
                   ▼
┌─────────────────────────────────────────────────┐
│  Budget shows: $50/$500 (10% used) ■□□□□□□□□□  │
└─────────────────────────────────────────────────┘
```

## Security Layer

```
┌──────────────────────────────────────────────────┐
│              App Security Layers                  │
├──────────────────────────────────────────────────┤
│  1. Firebase Authentication                       │
│     • Email/password validation                   │
│     • Session management                          │
│     • Secure token handling                       │
│                                                   │
│  2. Firestore Security Rules                      │
│     • User can only read their data              │
│     • User can only update their balance         │
│     • Transactions require authentication         │
│                                                   │
│  3. App-level Validation                          │
│     • Balance check before transfer              │
│     • Amount validation (> 0)                    │
│     • Form validation                            │
│                                                   │
│  4. Atomic Transactions                           │
│     • All-or-nothing operations                  │
│     • Prevents partial updates                   │
│     • Ensures data consistency                   │
└──────────────────────────────────────────────────┘
```

## Real-time Data Synchronization

```
┌────────────────────────────────────────────────┐
│          Firestore Database                     │
└──────────────────┬─────────────────────────────┘
                   │
                   │ Real-time Stream
                   │
                   ▼
┌────────────────────────────────────────────────┐
│         StreamBuilder Widget                    │
│  • Listens to Firestore changes                │
│  • Automatically rebuilds on updates           │
└──────────────────┬─────────────────────────────┘
                   │
                   ▼
┌────────────────────────────────────────────────┐
│            UI Updates                           │
│  • Balance changes immediately                  │
│  • Transactions appear in real-time            │
│  • Budget updates instantly                    │
└────────────────────────────────────────────────┘
```

This architecture ensures:
- ✅ Separation of concerns
- ✅ Scalability
- ✅ Maintainability
- ✅ Real-time updates
- ✅ Data consistency
- ✅ Security
