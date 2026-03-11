const bcrypt = require('bcryptjs');
const { Pool } = require('pg');
require('dotenv').config();

const pool = new Pool({
  host: process.env.DB_HOST || 'localhost',
  port: process.env.DB_PORT || 5432,
  database: process.env.DB_NAME || 'student_budget_manager',
  user: process.env.DB_USER || 'postgres',
  password: process.env.DB_PASSWORD || 'postgres',
});

(async () => {
  const hash = await bcrypt.hash('Admin123!', 12);
  const r = await pool.query(
    `INSERT INTO admin_users (name, email, password_hash, role, status, created_at, updated_at)
     VALUES ($1, $2, $3, $4, 'active', NOW(), NOW())
     ON CONFLICT (email) DO UPDATE SET password_hash=EXCLUDED.password_hash, status='active'
     RETURNING id, name, email, role`,
    ['Super Admin', 'admin@budget.com', hash, 'super_admin']
  );
  console.log('Admin seeded:', JSON.stringify(r.rows[0]));
  await pool.end();
})().catch(e => { console.error(e.message); process.exit(1); });
