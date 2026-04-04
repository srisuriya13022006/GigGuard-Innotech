const Rider = require('../models/Rider');

const getPrediction = async (req, res) => {
  try {
    const { riderId } = req.body;
    let riderData;

    // Optional: we can either accept raw data from flutter or fetch from DB
    if (riderId) {
      const rider = await Rider.findById(riderId);
      if (!rider) return res.status(404).json({ message: "Rider not found" });
      riderData = rider.toObject();
    } else {
      riderData = req.body;
    }

    // Prepare payload for python server
    const payload = {
      weekly_earnings: riderData.weekly_earnings || 5000,
      working_days: riderData.working_days || 6,
      working_hours: riderData.working_hours_per_day || 8,
      slot_type: riderData.delivery_slots && riderData.delivery_slots.length > 0 ? riderData.delivery_slots[0] : "Evening",
      work_type: riderData.work_type || "Full-time",
      work_rain: riderData.intent?.rain ? "yes" : "no",
      work_heat: riderData.intent?.heat ? "yes" : "no",
      work_pollution: riderData.intent?.pollution ? "yes" : "no",
      zone_trust: "high", // Mock metric
      avg_rain_days: 10,  // Mock metric
      heat_risk_index: 0.4,
      aqi_risk_index: 0.3,
      zone_count: "Single",
      disruption_trend: 1,
      peak_hour_overlap: 0.6,
      selected_plan: riderData.selected_plan || "Standard"
    };

    // Make request to python server
    const response = await fetch("http://127.0.0.1:5000/predict", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(payload)
    });

    if (!response.ok) {
        throw new Error("Python server predict failed");
    }

    const aiData = await response.json();

    res.status(200).json({
      message: "Prediction successful",
      ai_data: aiData
    });

  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

const submitClaim = async (req, res) => {
  try {
    const { 
      riderId, 
      trigger_type, 
      trigger_duration, 
      trigger_severity, 
      zone_activity, 
      overlap_ratio,
      claims_last_7_days,
      duplicate_claim
    } = req.body;

    let riderData = req.body;

    if (riderId) {
      const rider = await Rider.findById(riderId);
      if (rider) {
        riderData = { ...riderData, ...rider.toObject() };
      }
    }

    // Prepare payload for python fraud detect (which also calculates impact)
    const payload = {
        trigger_type: trigger_type || "Rainfall",
        trigger_duration: trigger_duration || 4.5,
        trigger_severity: trigger_severity || 0.85,
        zone: riderData.primary_zone || "Sector 45",
        overlap_ratio: overlap_ratio || 0.9,
        zone_activity: zone_activity || 0.4,
        day_of_week: "Monday", 
        
        weekly_earnings: riderData.weekly_earnings || 5000,
        working_hours: riderData.working_hours_per_day || 8,
        coverage_tier: riderData.selected_plan || "Standard",
        operating_zone: riderData.primary_zone || "Sector 45",
        active_slot: riderData.delivery_slots?.[0] || "Evening",
        
        platform_active: true,
        claims_last_7_days: claims_last_7_days || 0,
        duplicate_claim: duplicate_claim || false,
        zone_last_changed_days: 20
    };

    const response = await fetch("http://127.0.0.1:5000/fraud-detect", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(payload)
    });

    if (!response.ok) {
        throw new Error("Python server fraud detect failed");
    }

    const aiData = await response.json();

    res.status(200).json({
      message: "Claim processed via AI",
      claim_data: aiData
    });

  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

module.exports = {
    getPrediction,
    submitClaim
};
