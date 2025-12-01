// routes/users.js
const express = require('express');
const router = express.Router();
const User = require('../models/User');

// GET /api/users/current
router.get('/current', async (req, res) => {
  try {
    const user = await User.findOne();
    if (!user) return res.status(404).json({ message: 'User not found' });
    res.json({
      _id: user._id,
      name: user.name,
      email: user.email,
      phone: user.phone,
      booksGiven: user.booksGiven ?? 0,
      memberSince: user.memberSince ?? null,
    });
  } catch (err) {
    console.error('Get current user error:', err);
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// PUT /api/users/:id
router.put('/:id', async (req, res) => {
  try {
    const id = req.params.id;
    const { name, phone } = req.body;

    if (!id) return res.status(400).json({ message: 'Invalid user id' });
    const user = await User.findById(id);
    if (!user) return res.status(404).json({ message: 'User not found' });

    if (typeof name !== 'undefined') user.name = name;
    if (typeof phone !== 'undefined') user.phone = phone;

    await user.save();

    res.json({
      _id: user._id,
      name: user.name,
      email: user.email,
      phone: user.phone,
    });
  } catch (err) {
    console.error('Update user error:', err);
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

module.exports = router;
