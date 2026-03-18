const db = require('../config/database');

const schema = `
-- ============ USERS TABLE ============
CREATE TABLE IF NOT EXISTS users (
  id SERIAL PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  email VARCHAR(255) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  phone_number VARCHAR(20),
  status VARCHAR(50) DEFAULT 'active',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  last_login TIMESTAMP
);

-- ============ BUDGETS TABLE ============
CREATE TABLE IF NOT EXISTS budgets (
  id SERIAL PRIMARY KEY,
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  total_money DECIMAL(12, 2) NOT NULL,
  duration_weeks INTEGER NOT NULL,
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  breakfast_cost DECIMAL(10, 2),
  lunch_cost DECIMAL(10, 2),
  dinner_cost DECIMAL(10, 2),
  transport_cost_per_trip DECIMAL(10, 2),
  transport_trips_per_day INTEGER,
  campus_days_per_week INTEGER,
  academic_weekly_cost DECIMAL(10, 2),
  min_breakfast DECIMAL(10, 2),
  min_lunch DECIMAL(10, 2),
  min_dinner DECIMAL(10, 2),
  min_transport_trips INTEGER,
  min_academic DECIMAL(10, 2),
  min_emergency_fund DECIMAL(10, 2),
  min_savings DECIMAL(10, 2),
  future_income DECIMAL(12, 2),
  future_income_week INTEGER,
  future_income_certainty VARCHAR(50),
  previous_budget_id INTEGER REFERENCES budgets(id) ON DELETE SET NULL,
  savings_carried_forward DECIMAL(12, 2) DEFAULT 0,
  emergency_carried_forward DECIMAL(12, 2) DEFAULT 0,
  total_emergency_withdrawals DECIMAL(12, 2) DEFAULT 0,
  emergency_fund DECIMAL(12, 2) NOT NULL,
  savings_fund DECIMAL(12, 2) NOT NULL,
  food_allocation DECIMAL(12, 2),
  transport_allocation DECIMAL(12, 2),
  academic_allocation DECIMAL(12, 2),
  personal_allocation DECIMAL(12, 2),
  buffer_allocation DECIMAL(12, 2),
  other_allocation DECIMAL(12, 2),
  is_feasible BOOLEAN DEFAULT false,
  feasibility_solution_applied VARCHAR(100),
  status VARCHAR(50) DEFAULT 'active',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============ EXPENSES TABLE ============
CREATE TABLE IF NOT EXISTS expenses (
  id SERIAL PRIMARY KEY,
  budget_id INTEGER NOT NULL REFERENCES budgets(id) ON DELETE CASCADE,
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  amount DECIMAL(10, 2) NOT NULL,
  category VARCHAR(50) NOT NULL,
  note TEXT,
  expense_date DATE NOT NULL,
  expense_time TIME,
  week_number INTEGER,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============ EMERGENCY WITHDRAWALS TABLE ============
CREATE TABLE IF NOT EXISTS emergency_withdrawals (
  id SERIAL PRIMARY KEY,
  budget_id INTEGER NOT NULL REFERENCES budgets(id) ON DELETE CASCADE,
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  amount DECIMAL(12, 2) NOT NULL CHECK (amount > 0),
  reason VARCHAR(100) NOT NULL,
  notes TEXT,
  withdrawn_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  is_approved BOOLEAN NOT NULL DEFAULT true,
  approved_by VARCHAR(255),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============ ADMIN USERS TABLE ============
CREATE TABLE IF NOT EXISTS admin_users (
  id SERIAL PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  email VARCHAR(255) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  role VARCHAR(50) NOT NULL,
  status VARCHAR(50) DEFAULT 'active',
  totp_secret VARCHAR(255),
  totp_enabled BOOLEAN DEFAULT false,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  last_login TIMESTAMP,
  deactivated_at TIMESTAMP
);

-- ============ ACTIVITY LOG TABLE ============
CREATE TABLE IF NOT EXISTS activity_logs (
  id SERIAL PRIMARY KEY,
  admin_id INTEGER REFERENCES admin_users(id) ON DELETE SET NULL,
  action_type VARCHAR(100) NOT NULL,
  target_user_id INTEGER REFERENCES users(id) ON DELETE SET NULL,
  description TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============ SYSTEM ALERTS TABLE ============
CREATE TABLE IF NOT EXISTS system_alerts (
  id SERIAL PRIMARY KEY,
  severity VARCHAR(20) NOT NULL,
  event_type VARCHAR(100) NOT NULL,
  message TEXT NOT NULL,
  user_id INTEGER REFERENCES users(id) ON DELETE SET NULL,
  related_data JSONB,
  acknowledged BOOLEAN DEFAULT false,
  acknowledged_by INTEGER REFERENCES admin_users(id),
  acknowledged_at TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============ SYSTEM LOGS TABLE ============
CREATE TABLE IF NOT EXISTS system_logs (
  id SERIAL PRIMARY KEY,
  level VARCHAR(20) NOT NULL,
  event_type VARCHAR(100) NOT NULL,
  message TEXT NOT NULL,
  stack_trace TEXT,
  user_id INTEGER REFERENCES users(id) ON DELETE SET NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============ BACKUP HISTORY TABLE ============
CREATE TABLE IF NOT EXISTS backup_history (
  id SERIAL PRIMARY KEY,
  backup_type VARCHAR(50) NOT NULL,
  file_name VARCHAR(255),
  file_size BIGINT,
  status VARCHAR(50) NOT NULL,
  duration_seconds INTEGER,
  error_message TEXT,
  started_at TIMESTAMP,
  completed_at TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============ SAFE ALTERS FOR EXISTING BUDGET TABLES ============
ALTER TABLE budgets
  ADD COLUMN IF NOT EXISTS previous_budget_id INTEGER REFERENCES budgets(id) ON DELETE SET NULL;

ALTER TABLE budgets
  ADD COLUMN IF NOT EXISTS savings_carried_forward DECIMAL(12, 2) DEFAULT 0;

ALTER TABLE budgets
  ADD COLUMN IF NOT EXISTS emergency_carried_forward DECIMAL(12, 2) DEFAULT 0;

ALTER TABLE budgets
  ADD COLUMN IF NOT EXISTS total_emergency_withdrawals DECIMAL(12, 2) DEFAULT 0;

-- ============ CREATE INDEXES ============
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_users_status ON users(status);
CREATE INDEX IF NOT EXISTS idx_budgets_user_created ON budgets(user_id, created_at);
CREATE INDEX IF NOT EXISTS idx_budgets_status ON budgets(status);
CREATE INDEX IF NOT EXISTS idx_budgets_previous_budget_id ON budgets(previous_budget_id);
CREATE INDEX IF NOT EXISTS idx_expenses_budget_id ON expenses(budget_id);
CREATE INDEX IF NOT EXISTS idx_expenses_user_id ON expenses(user_id);
CREATE INDEX IF NOT EXISTS idx_expenses_expense_date ON expenses(expense_date);
CREATE INDEX IF NOT EXISTS idx_expenses_category ON expenses(category);
CREATE INDEX IF NOT EXISTS idx_expenses_user_date ON expenses(user_id, expense_date);
CREATE INDEX IF NOT EXISTS idx_expenses_budget_week ON expenses(budget_id, week_number);
CREATE INDEX IF NOT EXISTS idx_emergency_withdrawals_budget ON emergency_withdrawals(budget_id);
CREATE INDEX IF NOT EXISTS idx_emergency_withdrawals_user ON emergency_withdrawals(user_id);
CREATE INDEX IF NOT EXISTS idx_emergency_withdrawals_withdrawn_at ON emergency_withdrawals(withdrawn_at);
CREATE INDEX IF NOT EXISTS idx_admin_users_email ON admin_users(email);
CREATE INDEX IF NOT EXISTS idx_activity_logs_admin_id ON activity_logs(admin_id);
CREATE INDEX IF NOT EXISTS idx_activity_logs_target_user_id ON activity_logs(target_user_id);
CREATE INDEX IF NOT EXISTS idx_activity_logs_action_type ON activity_logs(action_type);
CREATE INDEX IF NOT EXISTS idx_activity_logs_created ON activity_logs(created_at);
CREATE INDEX IF NOT EXISTS idx_system_alerts_severity ON system_alerts(severity);
CREATE INDEX IF NOT EXISTS idx_system_alerts_event_type ON system_alerts(event_type);
CREATE INDEX IF NOT EXISTS idx_system_alerts_acknowledged ON system_alerts(acknowledged);
CREATE INDEX IF NOT EXISTS idx_system_alerts_created ON system_alerts(created_at);
CREATE INDEX IF NOT EXISTS idx_system_logs_level ON system_logs(level);
CREATE INDEX IF NOT EXISTS idx_system_logs_event_type ON system_logs(event_type);
CREATE INDEX IF NOT EXISTS idx_system_logs_created ON system_logs(created_at);
CREATE INDEX IF NOT EXISTS idx_backup_history_status ON backup_history(status);
CREATE INDEX IF NOT EXISTS idx_backup_history_created ON backup_history(created_at);
`;

// Run migration
const runMigration = async () => {
  try {
    console.log('🔄 Running database migration...');
    await db.query(schema);
    console.log('✅ Database schema created successfully');
  } catch (err) {
    console.error('❌ Migration failed:', err.message);
    process.exit(1);
  }
};

module.exports = { runMigration };
