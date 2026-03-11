// Middleware for request validation logging
const requestValidator = (req, res, next) => {
  // Add request ID for tracking
  req.id = `${Date.now()}-${Math.random().toString(36).substr(2, 9)}`;
  
  // Log incoming request
  console.log(`📨 [${req.id}] ${req.method} ${req.path}`);
  
  next();
};

module.exports = requestValidator;
