// server.js - complete, copy exactly
const express = require('express');
const cors = require('cors');
const path = require('path');
const dotenv = require('dotenv');

dotenv.config();

const app = express();

// --- CORS + body parser (apply BEFORE routes) ---
const corsOptions = {
  origin: '*',
  methods: ['GET','POST','PUT','DELETE','OPTIONS'],
  allowedHeaders: ['Content-Type','Authorization'],
};
app.use(cors(corsOptions));
app.use(express.json({ limit: '20mb' }));
app.use(express.urlencoded({ extended: true, limit: '20mb' }));

// --- mount static uploads ---
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

// --- connect DB and require route modules ---
const connectDB = require('./config/db');
connectDB();

const authRoutes = require('./routes/auth');
const bookRoutes = require('./routes/books');
const usersRoutes = require('./routes/users'); // <-- new users route

// --- mount API routes ---
app.use('/api/auth', authRoutes);
app.use('/api/books', bookRoutes);
app.use('/api/users', usersRoutes);

// root
app.get('/', (req, res) => {
  res.send('KindleNest API is running...');
});

// 404
app.use((req, res) => {
  res.status(404).json({ message: 'Route not found' });
});

// error handler
app.use((err, req, res, next) => {
  console.error(err.stack || err);
  res.status(500).json({ message: 'Server error', error: err.message || err });
});

const PORT = process.env.PORT || 5000;
app.listen(PORT, '0.0.0.0', () => {
  console.log(`Server running on port ${PORT}`);
});

module.exports = app;
