import numpy as np
import pandas as pd
import random

# Number of samples
NUM_SAMPLES = 7000

data = []

for _ in range(NUM_SAMPLES):

    # -----------------------------
    # Trigger Features
    # -----------------------------
    trigger_type = random.randint(0, 3)  
    # 0 Rain, 1 Heat, 2 AQI, 3 Closure

    trigger_duration = round(np.random.uniform(0.5, 3.5), 2)

    trigger_severity = round(np.random.uniform(0.3, 1.0), 2)


    # -----------------------------
    # Rider Features
    # -----------------------------
    weekly_earnings = random.randint(2500, 8000)

    avg_hourly_income = weekly_earnings / random.randint(25, 40)

    coverage_tier = random.randint(0, 2)  
    # 0 Basic 1 Standard 2 Plus

    zone_match = random.randint(0, 1)

    work_slot = random.randint(0, 3)  
    # 0 Morning 1 Lunch 2 Dinner 3 Night


    # -----------------------------
    # Overlap Features
    # -----------------------------
    peak_hour_overlap = 1 if work_slot in [1, 2] and random.random() > 0.5 else 0

    work_hour_overlap_ratio = round(np.random.uniform(0.0, 1.0), 2)

    zone_activity_intensity = round(np.random.uniform(0.3, 1.0), 2)

    day_of_week = random.randint(0, 6)

    # Duration Class
    if trigger_duration < 1:
        disruption_duration_class = 0
    elif trigger_duration < 2:
        disruption_duration_class = 1
    else:
        disruption_duration_class = 2


    # -----------------------------
    # Severity Weight
    # -----------------------------
    if trigger_severity < 0.5:
        severity_weight = 0.4
    elif trigger_severity < 0.8:
        severity_weight = 0.7
    else:
        severity_weight = 1.0


    # -----------------------------
    # Peak Multiplier
    # -----------------------------
    peak_multiplier = 1.5 if peak_hour_overlap == 1 else 1.0


    # -----------------------------
    # Estimated Loss Formula
    # -----------------------------
    estimated_loss = (
    avg_hourly_income
    * trigger_duration
    * work_hour_overlap_ratio
    * severity_weight
    * peak_multiplier
    * zone_activity_intensity
    * zone_match
    * 1.8   # scaling factor
)


    # Add some noise
    noise = np.random.normal(0, 15)

    estimated_loss = max(0, estimated_loss + noise)

    # Cap Loss
    estimated_loss = min(650, estimated_loss)


    data.append([
        trigger_type,
        trigger_duration,
        trigger_severity,
        weekly_earnings,
        avg_hourly_income,
        coverage_tier,
        zone_match,
        work_slot,
        peak_hour_overlap,
        work_hour_overlap_ratio,
        zone_activity_intensity,
        day_of_week,
        disruption_duration_class,
        estimated_loss
    ])


columns = [
    "trigger_type",
    "trigger_duration",
    "trigger_severity",
    "weekly_earnings",
    "avg_hourly_income",
    "coverage_tier",
    "zone_match",
    "work_slot",
    "peak_hour_overlap",
    "work_hour_overlap_ratio",
    "zone_activity_intensity",
    "day_of_week",
    "disruption_duration_class",
    "estimated_income_loss"
]


df = pd.DataFrame(data, columns=columns)

# Save dataset
df.to_csv("disruption_dataset.csv", index=False)

print("Dataset Created Successfully!")
print(df.head())

print("\nDataset Shape:", df.shape)