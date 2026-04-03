import joblib
import pandas as pd
import numpy as np


# Load trained model
model = joblib.load("models/disruption_model.pkl")


def predict_impact(trigger_data, rider_data):

    # -----------------------------------
    # 1. Extract Trigger Data
    # -----------------------------------

    trigger_type_map = {
        "rain": 0,
        "heat": 1,
        "aqi": 2,
        "closure": 3
    }

    trigger_type = trigger_type_map.get(
        trigger_data.get("trigger_type", "rain"),
        0
    )

    trigger_duration = float(
        trigger_data.get("trigger_duration", 1)
    )

    trigger_severity = float(
        trigger_data.get("trigger_severity", 0.5)
    )


    # -----------------------------------
    # 2. Rider Data
    # -----------------------------------

    weekly_earnings = float(
        rider_data.get("weekly_earnings", 4000)
    )

    working_hours = float(
        rider_data.get("working_hours", 6)
    )

    coverage_map = {
        "Basic": 0,
        "Standard": 1,
        "Plus": 2
    }

    coverage_tier = coverage_map.get(
        rider_data.get("coverage_tier", "Standard"),
        1
    )


    # -----------------------------------
    # 3. Derived Features
    # -----------------------------------

    avg_hourly_income = weekly_earnings / (working_hours * 5)

    zone_match = 1 if trigger_data.get(
        "zone"
    ) == rider_data.get("operating_zone") else 0


    work_slot_map = {
        "Morning": 0,
        "Lunch": 1,
        "Dinner": 2,
        "Night": 3
    }

    work_slot = work_slot_map.get(
        rider_data.get("active_slot", "Dinner"),
        2
    )


    peak_hour_overlap = 1 if work_slot in [1, 2] else 0

    work_hour_overlap_ratio = float(
        trigger_data.get("overlap_ratio", 0.5)
    )

    zone_activity_intensity = float(
        trigger_data.get("zone_activity", 0.6)
    )

    day_of_week = int(
        trigger_data.get("day_of_week", 3)
    )


    # Duration Class

    if trigger_duration < 1:
        disruption_duration_class = 0
    elif trigger_duration < 2:
        disruption_duration_class = 1
    else:
        disruption_duration_class = 2


    # -----------------------------------
    # 4. Model Input
    # -----------------------------------

    sample = pd.DataFrame([{

        "trigger_type": trigger_type,
        "trigger_duration": trigger_duration,
        "trigger_severity": trigger_severity,
        "weekly_earnings": weekly_earnings,
        "avg_hourly_income": avg_hourly_income,
        "coverage_tier": coverage_tier,
        "zone_match": zone_match,
        "work_slot": work_slot,
        "peak_hour_overlap": peak_hour_overlap,
        "work_hour_overlap_ratio": work_hour_overlap_ratio,
        "zone_activity_intensity": zone_activity_intensity,
        "day_of_week": day_of_week,
        "disruption_duration_class": disruption_duration_class

    }])


    # -----------------------------------
    # 5. Predict Loss
    # -----------------------------------

    predicted_loss = model.predict(sample)[0]

    predicted_loss = round(float(predicted_loss), 2)


    # -----------------------------------
    # 6. Impact Classification
    # -----------------------------------

    if predicted_loss < 150:
        impact_level = "Low"
        payout_recommendation = "No payout"

    elif predicted_loss < 350:
        impact_level = "Moderate"
        payout_recommendation = "Partial payout"

    else:
        impact_level = "High"
        payout_recommendation = "Full payout"


    # -----------------------------------
    # 7. Impact Factors
    # -----------------------------------

    impact_factors = []

    if peak_hour_overlap == 1:
        impact_factors.append("Peak delivery slot affected")

    if trigger_duration > 2:
        impact_factors.append("Long disruption duration")

    if trigger_severity > 0.7:
        impact_factors.append("High severity event")

    if zone_match == 1:
        impact_factors.append("Rider active in affected zone")

    if work_hour_overlap_ratio > 0.7:
        impact_factors.append("Major working hours disrupted")


    # -----------------------------------
    # 8. Final Response
    # -----------------------------------

    return {
        "estimated_income_loss": predicted_loss,
        "impact_level": impact_level,
        "payout_recommendation": payout_recommendation,
        "impact_factors": impact_factors
    }


# -----------------------------------
# Test
# -----------------------------------

if __name__ == "__main__":

    trigger_data = {
        "trigger_type": "rain",
        "trigger_duration": 2.5,
        "trigger_severity": 0.8,
        "zone": "T Nagar",
        "overlap_ratio": 0.8,
        "zone_activity": 0.7,
        "day_of_week": 5
    }

    rider_data = {
        "weekly_earnings": 5500,
        "working_hours": 8,
        "coverage_tier": "Standard",
        "operating_zone": "T Nagar",
        "active_slot": "Dinner"
    }

    result = predict_impact(trigger_data, rider_data)

    print("\nImpact Prediction Result\n")
    print(result)