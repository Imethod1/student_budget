# Student Budget Manager — Backend API

Node.js + Express REST API for the Student Budget Manager application.

## 📋 Features

- User authentication (JWT-based)
- Budget creation and management
- Expense tracking
- Admin panel API
- PostgreSQL database
- Role-based access control (RBAC)
- Request validation & error handling

## 🚀 Quick Start

### Prerequisites

- Node.js 18+ 
- PostgreSQL 12+
- npm or yarn

### Installation

1. **Clone and navigate to backend**
   ```bash
   cd backend
   ```

2. **Install dependencies**
   ```bash
   npm install
   ```

3. **Create environment file**
   ```bash
   cp .env.example .env
   ```

4. **Configure `.env`** with your PostgreSQL credentials:
   ```env
   DB_HOST=localhost
   DB_PORT=5432
   DB_NAME=student_budget_manager
   DB_USER=postgres
   DB_PASSWORD=your_password
   JWT_SECRET=your_super_secret_key
   ```

5. **Create PostgreSQL database**
   ```bash
   createdb student_budget_manager
   ```

6. **Run migrations** (create tables)
   ```bash
   npm run migrate
   ```

7. **Start development server**
   ```bash
   npm run dev
   ```

The API will be running at `http://localhost:3001`

## 📁 Project Structure

```
backend/
├── src/
│   ├── index.js                 # Main Express app
│   ├── config/
│   │   └── database.js         # PostgreSQL connection pool
│   ├── routes/
│   │   ├── authRoutes.js       # Authentication endpoints
│   │   ├── budgetRoutes.js     # Budget CRUD endpoints
│   │   ├── expenseRoutes.js    # Expense tracking endpoints
│   │   └── adminRoutes.js      # Admin panel endpoints
│   ├── controllers/
│   │   ├── authController.js   # Auth logic (register, login, etc.)
│   │   ├── budgetController.js # Budget calculations & management
│   │   ├── expenseController.js# Expense operations
│   │   └── adminController.js  # Admin operations
│   ├── middleware/
│   │   ├── auth.js             # JWT verification & role checks
│   │   ├── errorHandler.js     # Global error handling
│   │   └── requestValidator.js # Request logging & validation
│   ├── models/                 # Database models (to be implemented)
│   ├── db/
│   │   └── schema.js          # Database schema & migration
│   └── utils/                  # Utility functions (to be implemented)
├── package.json
├── .env.example
└── README.md
```

## 🔌 API Endpoints

### Authentication
- `POST /api/auth/register` - Create new user account
- `POST /api/auth/login` - Login with email & password
- `POST /api/auth/forgot-password` - Request password reset
- `POST /api/auth/reset-password` - Reset password with token
- `POST /api/auth/refresh-token` - Get new JWT token
- `POST /api/auth/logout` - Logout user
- `GET /api/auth/me` - Get current user profile

### Budget Management
- `POST /api/budget` - Create new budget
- `GET /api/budget/current` - Get active budget
- `PUT /api/budget/:budgetId` - Update budget
- `GET /api/budget` - Get budget history
- `POST /api/budget/calculate` - Calculate budget allocations
- `POST /api/budget/feasibility-check` - Check budget feasibility
- `POST /api/budget/apply-solution` - Apply feasibility solution

### Expense Tracking
- `POST /api/expenses` - Add new expense
- `GET /api/expenses` - List expenses
- `GET /api/expenses/:expenseId` - Get expense details
- `PUT /api/expenses/:expenseId` - Update expense
- `DELETE /api/expenses/:expenseId` - Delete expense
- `GET /api/expenses/summary/weekly` - Weekly spending summary
- `GET /api/expenses/summary/by-category` - Spending by category
- `GET /api/expenses/summary/history` - Spending trends

### Admin Panel
- `GET /api/admin/dashboard` - Dashboard metrics
- `GET /api/admin/metrics` - System metrics
- `GET /api/admin/users` - List all users
- `GET /api/admin/users/:userId` - User details
- `POST /api/admin/users/:userId/suspend` - Suspend user
- `POST /api/admin/users/:userId/activate` - Activate user
- `GET /api/admin/alerts` - System alerts
- `GET /api/admin/logs` - System logs
- `POST /api/admin/backup/run` - Manual backup
- `GET /api/admin/admins` - List admin users

## 🔐 Authentication

The API uses JWT (JSON Web Tokens) for authentication:

1. User logs in at `/api/auth/login`
2. API returns a JWT token
3. Client includes token in `Authorization: Bearer <token>` header
4. Server verifies token on protected routes

## 🎯 Development Status

### ✅ Completed
- Project structure & routes
- Middleware (auth, error handling)
- Database configuration
- Schema definition

### 🚧 In Progress  
- Endpoint implementations
- Controller logic
- Database queries

### ❌ Not Started
- Validations
- Error handling
- Business logic

## 📝 Next Steps

1. **Implement authentication controller** - Register, login, JWT generation
2. **Create database models** - User, Budget, Expense classes
3. **Implement budget controller** - Calculation logic, feasibility checks
4. **Implement expense controller** - CRUD operations, summaries
5. **Add input validation** - Using express-validator
6. **Implement admin panel endpoints** - User management, metrics
7. **Add email notifications** - For password resets, alerts
8. **Set up testing** - Jest + Supertest for API tests

## 🛠 Scripts

```bash
npm run dev        # Start development server (with auto-reload)
npm start          # Start production server
npm run migrate    # Run database migrations
npm test           # Run tests
```

## 📚 Technologies

- **Framework**: Express.js 4
- **Database**: PostgreSQL with pg driver
- **Authentication**: JWT + bcryptjs
- **Validation**: express-validator
- **Security**: Helmet, CORS
- **Logging**: Morgan

## 📧 Contact & Support

For questions or issues, please create an issue in the repository.
