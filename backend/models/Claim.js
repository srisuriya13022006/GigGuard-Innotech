// models/Claim.js

const mongoose = require("mongoose");

const ClaimSchema = new mongoose.Schema({
  rider_id: {
    type: mongoose.Schema.Types.ObjectId,
    ref: "Rider",
    required: true,
  },

  trigger_type: {
    type: String,
    enum: ["rain", "heat", "aqi", "closure"],
    required: true,
  },

  trigger_time: {
    type: Date,
    default: Date.now,
  },

  estimated_loss: {
    type: Number,
    required: true,
  },

  fraud_status: {
    type: String,
    enum: ["approved", "review", "flagged"],
    required: true,
  },

  payout_amount: {
    type: Number,
    required: true,
  },

  status: {
    type: String,
    enum: ["pending", "paid"],
    default: "pending",
  },

  created_at: {
    type: Date,
    default: Date.now,
  },
});

module.exports = mongoose.model("Claim", ClaimSchema);