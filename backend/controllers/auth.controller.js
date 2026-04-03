const Rider = require('../models/Rider.js');

const signup=async (req, res) => {
  try {
    const data = req.body;

    // Optional: check if mobile already exists
    const existing = await Rider.findOne({ mobile: data.mobile });

    if (existing) {
      return res.status(400).json({
        message: "User already exists",
      });
    }

    const rider = new Rider(data);
    await rider.save();

    res.status(200).json({
      message: "User created successfully",
      rider,
    });

  } catch (err) {
    res.status(500).json({
      message: err.message,
    });
  }
}

module.exports = { signup };