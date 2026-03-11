const http = require('http');

const TOKEN = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6MSwiZW1haWwiOiJhZG1pbkBidWRnZXQuY29tIiwicm9sZSI6InN1cGVyX2FkbWluIiwiaXNBZG1pbiI6dHJ1ZSwiaWF0IjoxNzcyODA0ODUzLCJleHAiOjE3NzM0MDk2NTN9.dNTMClbMV3nj9n1CK7TDkh2KfrgdLwu5QIfG3nJ1Qss';
const BASE = 'http://localhost:3001';

function req(method, path, body) {
  return new Promise((resolve, reject) => {
    const data = body ? JSON.stringify(body) : null;
    const options = {
      method,
      hostname: 'localhost',
      port: 3001,
      path,
      headers: {
        'Authorization': `Bearer ${TOKEN}`,
        'Content-Type': 'application/json',
        ...(data ? { 'Content-Length': Buffer.byteLength(data) } : {})
      }
    };
    const r = http.request(options, res => {
      let d = '';
      res.on('data', c => d += c);
      res.on('end', () => {
        try { resolve({ status: res.statusCode, body: JSON.parse(d) }); }
        catch(e) { resolve({ status: res.statusCode, body: d }); }
      });
    });
    r.on('error', reject);
    if (data) r.write(data);
    r.end();
  });
}

function pass(label) { console.log(`  ✅ ${label}`); }
function fail(label, detail) { console.log(`  ❌ ${label}: ${detail}`); }
function check(label, cond, detail) { cond ? pass(label) : fail(label, detail || 'failed'); }

(async () => {
  console.log('\n=== ADMIN ENDPOINTS TEST ===\n');

  // 1. Admin Login
  console.log('1. Admin Login');
  {
    const r = await req('POST', '/api/auth/admin/login', { email: 'admin@budget.com', password: 'Admin123!' });
    check('POST /auth/admin/login → 200', r.status === 200, `got ${r.status}`);
    check('returns token', !!r.body.token, 'no token');
    check('role is super_admin', r.body.admin && r.body.admin.role === 'super_admin', JSON.stringify(r.body.admin));
  }

  // 2. Wrong password
  console.log('2. Admin Login — wrong password');
  {
    const r = await req('POST', '/api/auth/admin/login', { email: 'admin@budget.com', password: 'wrong' });
    check('POST /auth/admin/login bad pass → 401', r.status === 401, `got ${r.status}`);
  }

  // 3. No token rejected
  console.log('3. Admin route — no token');
  {
    const r = await new Promise((resolve, reject) => {
      const options = { method: 'GET', hostname: 'localhost', port: 3001, path: '/api/admin/dashboard', headers: {} };
      const req2 = http.request(options, res => { let d=''; res.on('data',c=>d+=c); res.on('end',()=>resolve({status:res.statusCode,body:JSON.parse(d)})); });
      req2.on('error', reject); req2.end();
    });
    check('GET /admin/dashboard without token → 401', r.status === 401, `got ${r.status}`);
  }

  // 4. Dashboard
  console.log('4. GET /admin/dashboard');
  {
    const r = await req('GET', '/api/admin/dashboard');
    check('status 200', r.status === 200, `got ${r.status}`);
    check('has users stats', !!r.body.dashboard && !!r.body.dashboard.users, JSON.stringify(r.body));
    check('has budgets stats', !!r.body.dashboard.budgets);
    check('has expenses stats', !!r.body.dashboard.expenses);
  }

  // 5. Metrics
  console.log('5. GET /admin/metrics');
  {
    const r = await req('GET', '/api/admin/metrics');
    check('status 200', r.status === 200, `got ${r.status}`);
    check('has categoryBreakdown', Array.isArray(r.body.metrics && r.body.metrics.categoryBreakdown));
    check('has feasibilityRate', !!r.body.metrics.feasibilityRate);
  }

  // 6. List users
  console.log('6. GET /admin/users');
  {
    const r = await req('GET', '/api/admin/users?page=1&limit=10');
    check('status 200', r.status === 200, `got ${r.status}`);
    check('has users array', Array.isArray(r.body.users));
    check('has pagination', !!r.body.pagination);
  }

  // 7. List users with invalid query
  console.log('7. GET /admin/users — invalid query params');
  {
    const r = await req('GET', '/api/admin/users?page=0');
    check('page=0 → 422', r.status === 422, `got ${r.status}`);
  }

  // 8. Get user details
  console.log('8. GET /admin/users/4');
  {
    const r = await req('GET', '/api/admin/users/4');
    check('status 200', r.status === 200, `got ${r.status}`);
    check('has user object', !!r.body.user);
    check('has recentExpenses', Array.isArray(r.body.recentExpenses));
    check('has budgets', Array.isArray(r.body.budgets));
  }

  // 9. Get user 404
  console.log('9. GET /admin/users/99999 → 404');
  {
    const r = await req('GET', '/api/admin/users/99999');
    check('status 404', r.status === 404, `got ${r.status}`);
  }

  // 10. Suspend user
  console.log('10. POST /admin/users/5/suspend');
  {
    const r = await req('POST', '/api/admin/users/5/suspend', { reason: 'Test suspension' });
    check('status 200', r.status === 200, `got ${r.status}`);
    check('message suspended', r.body.message === 'User suspended', r.body.message);
  }

  // 11. Activate user
  console.log('11. POST /admin/users/5/activate');
  {
    const r = await req('POST', '/api/admin/users/5/activate');
    check('status 200', r.status === 200, `got ${r.status}`);
    check('message activated', r.body.message === 'User activated', r.body.message);
  }

  // 12. System Alerts
  console.log('12. GET /admin/alerts');
  {
    const r = await req('GET', '/api/admin/alerts');
    check('status 200', r.status === 200, `got ${r.status}`);
    check('has alerts array', Array.isArray(r.body.alerts));
  }

  // 13. System Logs
  console.log('13. GET /admin/logs');
  {
    const r = await req('GET', '/api/admin/logs');
    check('status 200', r.status === 200, `got ${r.status}`);
    check('has logs array', Array.isArray(r.body.logs));
  }

  // 14. Backup History
  console.log('14. GET /admin/backup/history');
  {
    const r = await req('GET', '/api/admin/backup/history');
    check('status 200', r.status === 200, `got ${r.status}`);
    check('has history array', Array.isArray(r.body.history));
  }

  // 15. Run Manual Backup
  console.log('15. POST /admin/backup/run');
  {
    const r = await req('POST', '/api/admin/backup/run');
    check('status 200', r.status === 200, `got ${r.status}`);
    check('has backup record', !!r.body.backup);
    check('status is completed', r.body.backup && r.body.backup.status === 'completed', r.body.backup && r.body.backup.status);
  }

  // 16. List admin users
  console.log('16. GET /admin/admins');
  {
    const r = await req('GET', '/api/admin/admins');
    check('status 200', r.status === 200, `got ${r.status}`);
    check('has admins array', Array.isArray(r.body.admins));
    check('has at least 1 admin', r.body.admins.length >= 1);
  }

  // 17. Create admin user
  console.log('17. POST /admin/admins');
  const supportEmail = `support_${Date.now()}@budget.com`;
  let supportAdminId = null;
  {
    const r = await req('POST', '/api/admin/admins', {
      name: 'Support Admin',
      email: supportEmail,
      password: 'Support123!',
      role: 'support_admin'
    });
    check('status 201', r.status === 201, `got ${r.status} — ${JSON.stringify(r.body)}`);
    check('admin has role support_admin', r.body.admin && r.body.admin.role === 'support_admin');
    if (r.body.admin) supportAdminId = r.body.admin.id;
  }

  // 18. Create admin — duplicate email
  console.log('18. POST /admin/admins — duplicate email');
  {
    const r = await req('POST', '/api/admin/admins', {
      name: 'Support Admin',
      email: supportEmail,
      password: 'Support123!',
      role: 'support_admin'
    });
    check('duplicate → 409', r.status === 409, `got ${r.status}`);
  }

  // 19. Create admin — invalid role
  console.log('19. POST /admin/admins — invalid role validation');
  {
    const r = await req('POST', '/api/admin/admins', {
      name: 'Bad',
      email: 'bad@budget.com',
      password: 'Bad12345!',
      role: 'hacker'
    });
    check('invalid role → 422', r.status === 422, `got ${r.status}`);
  }

  // 20. Update admin role
  console.log('20. PUT /admin/admins/:id/role');
  {
    if (!supportAdminId) { fail('no support admin id', 'create failed'); }
    else {
      const r = await req('PUT', `/api/admin/admins/${supportAdminId}/role`, { role: 'super_admin' });
      check('status 200', r.status === 200, `got ${r.status}`);
      check('role updated to super_admin', r.body.admin && r.body.admin.role === 'super_admin');
    }
  }

  // 21. Cannot change own role
  console.log('21. PUT /admin/admins/1/role — self-mutation blocked');
  {
    const r = await req('PUT', '/api/admin/admins/1/role', { role: 'support_admin' });
    check('self-demotion → 400', r.status === 400, `got ${r.status}`);
  }

  // 22. Deactivate admin
  console.log('22. POST /admin/admins/:id/deactivate');
  {
    if (!supportAdminId) { fail('no support admin id', 'create failed'); }
    else {
      const r = await req('POST', `/api/admin/admins/${supportAdminId}/deactivate`);
      check('status 200', r.status === 200, `got ${r.status}`);
      check('message deactivated', r.body.message === 'Admin deactivated');
    }
  }

  // 23. Cannot deactivate self
  console.log('23. POST /admin/admins/1/deactivate — self blocked');
  {
    const r = await req('POST', '/api/admin/admins/1/deactivate');
    check('self-deactivate → 400', r.status === 400, `got ${r.status}`);
  }

  // 24. User list – search filter
  console.log('24. GET /admin/users?search=Exp');
  {
    const r = await req('GET', '/api/admin/users?search=Exp');
    check('status 200', r.status === 200, `got ${r.status}`);
    check('filtered results', r.body.users && r.body.users.length > 0 && r.body.users.every(u => u.name.includes('Exp')));
  }

  console.log('\n=== DONE ===\n');
})().catch(e => console.error('FATAL:', e.message));
