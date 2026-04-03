// models/Policy.js

const mongoose = require("mongoose");

const PolicySchema = new mongoose.Schema({
  rider_id: {
    type: mongoose.Schema.Types.ObjectId,
    ref: "Rider",
    required: true,
  },

  plan: {
    type: String,
    enum: ["Basic", "Standard", "Premium"],
    required: true,
  },

  weekly_premium: {
    type: Number,
    required: true,
  },

  coverage_limit: {
    type: Number,
    required: true,
  },

  status: {
    type: String,
    enum: ["active", "inactive"],
    default: "active",
  },

  created_at: {
    type: Date,
    default: Date.now,
  },
});

module.exports = mongoose.model("Policy", PolicySchema);