// models/Rider.js

const mongoose = require("mongoose");

const RiderSchema = new mongoose.Schema({
  name: {
    type: String,
    required: true,
    minlength: 3,
  },

  mobile: {
    type: String,
    required: true,
    match: /^[0-9]{10}$/,
    unique: true,
  },

  city: {
    type: String,
    required: true,
  },

  primary_zone: {
    type: String,
    required: true,
  },

  vehicle_type: {
    type: String,
    enum: ["Bike", "Scooter", "Cycle"],
    required: true,
  },

  working_days: {
    type: Number,
    min: 1,
    max: 7,
    required: true,
  },

  working_hours_per_day: {
    type: Number,
    enum: [4, 6, 8, 10, 12],
    required: true,
  },

  work_type: {
    type: String,
    enum: ["Full-time", "Part-time"],
    required: true,
  },

  delivery_slots: [
    {
      type: String,
      enum: ["Morning", "Afternoon", "Evening", "Night"],
    },
  ],

  intent: {
    rain: { type: Boolean, default: false },
    heat: { type: Boolean, default: false },
    pollution: { type: Boolean, default: false },
  },

  weekly_earnings: {
    type: Number,
    min: 1000,
    required: true,
  },

  selected_plan: {
    type: String,
    enum: ["Basic", "Standard", "Premium"],
    required: true,
  },

  upi_id: {
    type: String,
    required: true,
  },

  consents: {
    location: { type: Boolean, required: true },
    data: { type: Boolean, required: true },
    pricing: { type: Boolean, required: true },
  },

  is_active: {
    type: Boolean,
    default: true,
  },

  created_at: {
    type: Date,
    default: Date.now,
  },
});

module.exports = mongoose.model("Rider", RiderSchema);