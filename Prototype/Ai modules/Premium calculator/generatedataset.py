import numpy as np
import pandas as pd
import random

n_samples = 6000

data = []

for _ in range(n_samples):

    # -----------------------------
    # Module-1 Risk Output
    # -----------------------------
    risk_score = random.randint(10,100)

    if risk_score <= 40:
        risk_category = 0   # Basic
    elif risk_score <= 70:
        risk_category = 1   # Standard
    else:
        risk_category = 2   # Plus


    # -----------------------------
    # Rider Financial Inputs
    # -----------------------------
    weekly_earnings = random.randint(2500,8000)
    working_hours = random.randint(20,60)

    rider_type = random.randint(0,1)
    zone_count = random.randint(1,2)


    # -----------------------------
    # Zone Risk Inputs
    # -----------------------------
    rain_risk = random.uniform(0,1)
    heat_risk = random.uniform(0,1)
    pollution_risk = random.uniform(0,1)
    closure_risk = random.uniform(0,1)


    # -----------------------------
    # Policy Inputs
    # -----------------------------
    protection_level = random.randint(0,2)

    desired_income_protection = weekly_earnings * random.uniform(0.2,0.35)

    max_payout = random.choice([800,1200,1500])


    # -----------------------------
    # Base Premium Calculation
    # (Synthetic Training Target)
    # -----------------------------
    base_premium = (
        risk_score * 0.15 +
        weekly_earnings / 500 +
        working_hours * 0.1 +
        rain_risk * 8 +
        heat_risk * 5 +
        pollution_risk * 4 +
        closure_risk * 6
    )


    # Coverage multiplier
    if risk_category == 0:
        base_premium *= 1.0
    elif risk_category == 1:
        base_premium *= 1.35
    else:
        base_premium *= 1.7


    # Add noise
    base_premium += random.uniform(-3,3)

    base_premium = max(20, min(base_premium, 70))


    data.append([
        risk_score,
        risk_category,
        weekly_earnings,
        working_hours,
        rider_type,
        zone_count,
        rain_risk,
        heat_risk,
        pollution_risk,
        closure_risk,
        protection_level,
        desired_income_protection,
        max_payout,
        base_premium
    ])


columns = [
    "risk_score",
    "risk_category",
    "weekly_earnings",
    "working_hours",
    "rider_type",
    "zone_count",
    "rain_risk_index",
    "heat_risk_index",
    "pollution_risk_index",
    "closure_risk_index",
    "protection_level",
    "desired_income_protection",
    "max_payout_cap",
    "base_premium"
]

df = pd.DataFrame(data, columns=columns)

df.to_csv("data/premium_dataset.csv", index=False)

print("Premium dataset generated successfully!")