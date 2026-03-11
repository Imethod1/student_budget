# Backend Architecture & Implementation Guide

## Overview

The Student Budget Manager backend is built with Node.js and Express, following a clean MVC (Model-View-Controller) architecture. The system is designed for scalability, maintainability, and security.

## Core Concepts

### 1. Authentication Flow

```
User Registration/Login
    ↓
Password Validation (bcryptjs)
    ↓
Generate JWT Token
    ↓
Return Token to Client
    ↓
Client stores token (secure storage)
    ↓
Client includes token in Authorization header
    ↓
Server verifies token on protected routes
```

### 2. Budget Calculation Flow

The backend implements the detailed budget calculation logic from the spec:

```
1. Convert Duration to Weeks
2. Protect Savings First
3. Protect Emergency Reserve
4. Compute Spendable Money
5. Calculate Safe Weekly Budget
6. Check Feasibility
   → If infeasible: Present Solutions
   → If feasible: Allocate remaining money
7. Save allocations to database
```

### 3. Database Architecture

#### Users Table
Stores student account information
- Basic profile (name, email, phone)
- Passwords (bcrypt hashed)
- Status tracking (active / suspended / deleted)
- Timestamps for auditing

#### Budgets Table  
Stores budget instances and all inputs/outputs
- Total money & duration
- All lifestyle cost inputs
- All minimum thresholds
- Future income information
- Calculated allocations (6 categories)
- Feasibility status & solution applied

#### Expenses Table
Stores individual expense transactions
- Amount & category
- Date/time of transaction
- Week number for quick weekly calculations
- Associated budget & user

#### Admin Tables
- `admin_users`: Admin accounts with roles & 2FA
- `activity_logs`: Audit trail of admin actions
- `system_alerts`: Critical errors and warnings
- `system_logs`: Application logs
- `backup_history`: Backup records

## Implementation Roadmap

### Phase 1: Core Authentication ✅ (Scaffolded)

**Create `authController.js` implementation:**

```javascript
// 1. Register endpoint
- Validate inputs (name, email, password)
- Check if user exists
- Hash password with bcryptjs
- Save user to database
- Generate JWT token
- Return token + user data

// 2. Login endpoint
- Validate inputs (email, password)
- Find user in database
- Verify password hash
- Generate new JWT token
- Update last_login timestamp
- Return token + user data

// 3. Password reset flow
- forgotPassword: Generate reset token, send email
- resetPassword: Verify token, hash new password, update DB
```

**Create `userModel.js`:**

```javascript
const User = {
  // Create user
  async create(name, email, passwordHash) {
    const query = `
      INSERT INTO users (name, email, password_hash)
      VALUES ($1, $2, $3)
      RETURNING id, name, email, created_at
    `;
    return await db.query(query, [name, email, passwordHash]);
  },

  // Find by email
  async findByEmail(email) {
    // SELECT * FROM users WHERE email = $1
  },

  // Find by ID
  async findById(id) {
    // SELECT * FROM users WHERE id = $1
  },

  // Update last login
  async updateLastLogin(userId) {
    // UPDATE users SET last_login = NOW() WHERE id = $1
  }
};
```

### Phase 2: Budget Management

**Create `budgetModel.js`:**

```javascript
const Budget = {
  // Create budget with full inputs
  async create(userId, budgetData) {
    // Insert all inputs, calculate allocations, save
  },

  // Get current active budget
  async getCurrentByUserId(userId) {
    // SELECT * FROM budgets WHERE user_id = $1 AND status = 'active'
  },

  // Update budget
  async update(budgetId, updates) {
    // UPDATE budgets SET ... WHERE id = $1
  },

  // Get history
  async getHistory(userId, limit = 10) {
    // SELECT * FROM budgets WHERE user_id = $1 ORDER BY created_at DESC
  }
};
```

**Create `budgetCalculator.js` service:**

```javascript
// Implement the budget calculation algorithm:
// - Convert duration to weeks
// - Calculate living costs from inputs
// - Apply protection floors
// - Determine feasibility
// - Generate solutions if infeasible
// - Return complete allocation breakdown
```

### Phase 3: Expense Tracking

**Create `expenseModel.js`:**

```javascript
const Expense = {
  // Add expense
  async create(budgetId, userId, amount, category, date, note) {
    // Calculate which week this falls in
    // Save to database
    // Return saved expense
  },

  // Get expenses with filters
  async getByBudgetId(budgetId, filters = {}) {
    // date range, category, pagination
  },

  // Generate weekly summary
  async getWeeklySummary(budgetId) {
    // GROUP BY week_number
    // SUM(amount) for each week
    // Return totals vs budget limits
  },

  // Generate category summary
  async getByCategorySummary(budgetId) {
    // GROUP BY category
    // SUM(amount), COUNT, percentage
  }
};
```

### Phase 4: Admin Panel API

**Create `adminController.js` implementation:**

- Dashboard: Aggregate user count, active budgets, expense count, uptime
- User Management: List, suspend, activate, delete users
- System Monitoring: Alerts, logs, backups
- Admin Management: CRUD for admin accounts, role assignment

### Phase 5: Input Validation

Add validation middleware:

```javascript
// For register endpoint
const registerValidator = [
  body('name').notEmpty().trim().isLength({ min: 2, max: 100 }),
  body('email').isEmail().normalizeEmail(),
  body('password').isLength({ min: 8 }).matches(/[A-Z]/).matches(/[0-9]/),
  body('confirmPassword').custom((value, { req }) => value === req.body.password)
];

// For budget creation
const budgetValidator = [
  body('totalMoney').isFloat({ min: 0 }),
  body('durationWeeks').isInt({ min: 1, max: 26 }),
  body('breakfastCost').isFloat({ min: 0 }),
  // ... more validations
];
```

### Phase 6: Error Handling

Implement custom error classes:

```javascript
class AppError extends Error {
  constructor(message, statusCode) {
    super(message);
    this.statusCode = statusCode;
  }
}

class ValidationError extends AppError {
  constructor(message) {
    super(message, 400);
  }
}

class NotFoundError extends AppError {
  constructor(message) {
    super(message, 404);
  }
}

class UnauthorizedError extends AppError {
  constructor(message) {
    super(message, 401);
  }
}
```

## Database Query Examples

### Get user's current budget with expense summary:

```sql
SELECT 
  b.*,
  COALESCE(SUM(e.amount), 0) as total_spent,
  COUNT(e.id) as expense_count
FROM budgets b
LEFT JOIN expenses e ON b.id = e.budget_id
WHERE b.user_id = $1 AND b.status = 'active'
GROUP BY b.id;
```

### Get weekly spending breakdown:

```sql
SELECT 
  week_number,
  category,
  SUM(amount) as total_spent,
  COUNT(*) as transaction_count
FROM expenses
WHERE budget_id = $1
GROUP BY week_number, category
ORDER BY week_number, category;
```

### Get list of users with their budget stats:

```sql
SELECT 
  u.id, u.name, u.email, u.created_at,
  COUNT(DISTINCT b.id) as budget_count,
  COALESCE(SUM(e.amount), 0) as total_expenses
FROM users u
LEFT JOIN budgets b ON u.id = b.user_id AND b.status = 'active'
LEFT JOIN expenses e ON b.id = e.budget_id
WHERE u.status = 'active'
GROUP BY u.id
ORDER BY u.created_at DESC;
```

## Testing Strategy

### Unit Tests (Controllers)
```javascript
describe('authController.register', () => {
  it('should create new user and return JWT token', async () => {
    const res = await request(app)
      .post('/api/auth/register')
      .send({
        name: 'John Doe',
        email: 'john@example.com',
        password: 'SecurePass123'
      });
    
    expect(res.statusCode).toBe(201);
    expect(res.body).toHaveProperty('token');
    expect(res.body.user.email).toBe('john@example.com');
  });
});
```

### Integration Tests (Routes)
```javascript
describe('POST /api/budget', () => {
  it('should create budget and verify calculations', async () => {
    // Login user
    // Create budget with test data
    // Verify allocations sum to total_money
    // Check feasibility status
  });
});
```

## Security Considerations

1. **Password Hashing**: Always use bcryptjs (rounds: 12)
2. **JWT Secrets**: Use strong random secrets, rotate regularly
3. **HTTPS**: Use in production
4. **CORS**: Configure to only allow frontend origins
5. **Rate Limiting**: Add express-rate-limit to auth routes
6. **SQL Injection**: Always use parameterized queries
7. **Input Validation**: Validate & sanitize all inputs
8. **TOTP 2FA**: Implement for admin accounts

## Environment Variables

```env
# Database
DB_HOST=localhost
DB_PORT=5432
DB_NAME=student_budget_manager
DB_USER=postgres
DB_PASSWORD=secure_password

# JWT
JWT_SECRET=your_super_secret_key_min_32_chars
JWT_EXPIRY=7d

# Email (for password resets)
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USER=your_email@gmail.com
SMTP_PASSWORD=app_specific_password

# CORS
CORS_ORIGIN=http://localhost:3000,http://localhost:8080

# Admin 2FA
ADMIN_TOTP_SECRET=your_base32_encoded_secret
```

## Deployment Checklist

- [ ] Update all `.env` variables for production
- [ ] Set `NODE_ENV=production`
- [ ] Enable HTTPS with valid certificates
- [ ] Set up database backups
- [ ] Configure logging & monitoring
- [ ] Set up rate limiting
- [ ] Enable security headers (Helmet)
- [ ] Create admin accounts with 2FA
- [ ] Load test the API
- [ ] Set up health check monitoring
- [ ] Create runbooks for common issues

## Performance Optimization

1. **Database Indexes**: Already defined on high-query columns
2. **Query Optimization**: Use JOINs efficiently, limit result sets
3. **Caching**: Use Redis for dashboard metrics (future)
4. **Pagination**: Implement for list endpoints (users, expenses)
5. **Connection Pooling**: PG pool is configured with defaults

## Next Steps

1. Implement Phase 1 (Authentication) - [Create authController]
2. Implement Phase 2 (Budget) - [Create budgetController & calculations]
3. Implement Phase 3 (Expenses) - [Create expenseController & summaries]
4. Conduct security review
5. Set up automated testing
6. Deploy to staging
7. Conduct load testing
8. Deploy to production
