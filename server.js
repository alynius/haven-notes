const express = require('express');

// Load env vars (in production, use actual env vars; in dev, set manually or use dotenv)
if (!process.env.JWT_SECRET) {
  // For local dev, set a default (NEVER do this in production)
  console.warn('WARNING: JWT_SECRET not set, using insecure default for development');
  process.env.JWT_SECRET = 'dev-secret-change-me-in-production';
}

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(express.json({ limit: '10mb' }));

// Request logging
app.use((req, res, next) => {
  const start = Date.now();
  res.on('finish', () => {
    const duration = Date.now() - start;
    console.log(`${req.method} ${req.path} ${res.statusCode} ${duration}ms`);
  });
  next();
});

// Routes
app.use('/health', require('./routes/health'));
app.use('/auth', require('./routes/auth'));
app.use('/sync', require('./routes/sync'));

// 404 handler
app.use((req, res) => {
  res.status(404).json({ error: 'Not found' });
});

// Error handler
app.use((err, req, res, next) => {
  console.error('Unhandled error:', err);
  res.status(500).json({ error: 'Internal server error' });
});

// Start (only when run directly, not when imported by tests)
if (require.main === module) {
  app.listen(PORT, () => {
    console.log(`Haven sync server running on port ${PORT}`);
    console.log(`Health check: http://localhost:${PORT}/health`);
  });
}

module.exports = app;
