import numpy as np
import pandas as pd
import os

# Set seed for reproducibility (Crucial for Hackathons)
np.random.seed(42)
n_samples = 5000

data = []

# Define "Profiles" instead of "Hard Buckets"
# Format: (Mean, Standard Deviation)
profiles = {
    "low": {
        "earnings": (3000, 500), "days": (4, 1), "hours": (5, 1), 
        "rain_days": (3, 2), "heat": (0.2, 0.1), "aqi": (0.2, 0.1), "peak": (0.2, 0.1)
    },
    "moderate": {
        "earnings": (4500, 800), "days": (5, 1), "hours": (7, 2), 
        "rain_days": (8, 3), "heat": (0.5, 0.15), "aqi": (0.5, 0.15), "peak": (0.5, 0.15)
    },
    "high": {
        "earnings": (7000, 1200), "days": (6, 1), "hours": (10, 2), 
        "rain_days": (15, 4), "heat": (0.8, 0.1), "aqi": (0.8, 0.1), "peak": (0.8, 0.1)
    }
}

for i in range(n_samples):
    # Probabilistically assign a profile to maintain balance
    group_key = np.random.choice(["low", "moderate", "high"])
    p = profiles[group_key]

    # Generate Continuous Features using Gaussian Normal Distributions
    weekly_earnings = np.random.normal(*p["earnings"])
    working_days = np.random.normal(*p["days"])
    working_hours = np.random.normal(*p["hours"])
    avg_rain_days = np.random.normal(*p["rain_days"])
    heat_risk_index = np.random.normal(*p["heat"])
    aqi_risk_index = np.random.normal(*p["aqi"])
    peak_hour_overlap = np.random.normal(*p["peak"])

    # Physical Constraints (Clipping)
    working_days = np.clip(int(working_days), 1, 7)
    working_hours = np.clip(int(working_hours), 1, 16)
    peak_hour_overlap = np.clip(peak_hour_overlap, 0.0, 1.0)
    heat_risk_index = np.clip(heat_risk_index, 0.0, 1.0)
    aqi_risk_index = np.clip(aqi_risk_index, 0.0, 1.0)

    # Categorical Features (Planned MVP Fields)
    slot_type = np.random.randint(0, 4) # Morning, Afternoon, Evening, Night
    zone_count = 1 if group_key == "low" else np.random.choice([1, 2])
    disruption_trend = np.random.choice([-1, 0, 1])
    zone_trust = np.random.choice(["high", "low"], p=[0.7, 0.3]) # 70% API verified
    
    # Intent Toggles (From PDF Step 3)
    # High risk profiles are more likely to work in bad conditions (necessity)
    intent_prob = 0.8 if group_key == "high" else 0.4
    work_rain = "yes" if np.random.random() < intent_prob else "no"
    work_heat = "yes" if np.random.random() < intent_prob else "no"
    work_pollution = "yes" if np.random.random() < intent_prob else "no"

    # Mapping Intent to numeric work_type for the ML engine
    work_rain_val = 1 if work_rain == "yes" else 0
    work_heat_val = 1 if work_heat == "yes" else 0
    work_pollution_val = 1 if work_pollution == "yes" else 0
    exposure_score = (work_rain_val * 0.5) + (work_heat_val * 0.3) + (work_pollution_val * 0.2)
    work_type = 1 if exposure_score > 0.5 else 0

    # Derived Features (The ones we discussed)
    outdoor_work_intensity = working_days * working_hours
    weekly_income_dependency = weekly_earnings * (1 + exposure_score)

    # Actuarial Risk Score Formula (Linear + Interaction)
    base_risk = (
        avg_rain_days * 2 +
        working_hours * 3 +
        peak_hour_overlap * 20 +
        heat_risk_index * 10 +
        aqi_risk_index * 8
    )
    
   

    # Add Gaussian Noise (Standard deviation of 5 points)
    noise = np.random.normal(0, 5)
    risk_score = np.clip(int(base_risk + noise), 0, 100)

    data.append([
        weekly_earnings, working_days, working_hours, slot_type, work_type,
        zone_count, avg_rain_days, heat_risk_index, aqi_risk_index,
        zone_trust, work_rain, work_heat, work_pollution,
        disruption_trend, peak_hour_overlap, 
        outdoor_work_intensity, weekly_income_dependency, risk_score
    ])

# Define Columns matching your planned MVP Fields
columns = [
    "weekly_earnings", "working_days", "working_hours", "slot_type", "work_type",
    "zone_count", "avg_rain_days", "heat_risk_index", "aqi_risk_index",
    "zone_trust", "work_rain", "work_heat", "work_pollution",
    "disruption_trend", "peak_hour_overlap", 
    "outdoor_work_intensity", "weekly_income_dependency", "risk_score"
]

df = pd.DataFrame(data, columns=columns)
os.makedirs("data", exist_ok=True)
df.to_csv("data/risk_dataset.csv", index=False)

print("Gaussian-overlapped dataset generated with all planned features!")