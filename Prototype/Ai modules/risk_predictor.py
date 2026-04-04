import joblib
import pandas as pd
import numpy as np

from feature_engineering import create_derived_features
from encoder import encode_slot_type, encode_work_type_categorical, encode_zone_count


# 1. Load the "Intelligence"
model = joblib.load("models/risk_model.pkl")


def predict_risk(raw_data):

    # -------------------------------------------------
    # 2. Feature Engineering (Hybrid Intelligence)
    # -------------------------------------------------
    derived = create_derived_features(raw_data)


    # -------------------------------------------------
    # 3. Encoding Maps
    # -------------------------------------------------
    trust_map = {"high": 1, "low": 0}
    binary_map = {"yes": 1, "no": 0}


    # -------------------------------------------------
    # 4. Construct Feature Vector
    # -------------------------------------------------
    sample_df = pd.DataFrame([{

        "weekly_earnings": float(raw_data.get('weekly_earnings', 0)),
        "working_days": int(raw_data.get('working_days', 0)),
        "working_hours": int(raw_data.get('working_hours', 0)),

        "slot_type": encode_slot_type(
    raw_data.get("slot_type")
),

"work_type": encode_work_type_categorical(
    derived["exposure_score"]
),

"zone_count": encode_zone_count(
    raw_data.get("zone_count")
),

        "avg_rain_days": int(raw_data.get('avg_rain_days', 0)),
        "heat_risk_index": float(raw_data.get('heat_risk_index', 0)),
        "aqi_risk_index": float(raw_data.get('aqi_risk_index', 0)),

        "zone_trust": trust_map.get(
            str(raw_data.get("zone_trust", "low")).lower(), 0
        ),

        "work_rain": binary_map.get(
            str(raw_data.get("work_rain", "no")).lower(), 0
        ),

        "work_heat": binary_map.get(
            str(raw_data.get("work_heat", "no")).lower(), 0
        ),

        "work_pollution": binary_map.get(
            str(raw_data.get("work_pollution", "no")).lower(), 0
        ),

        "disruption_trend": int(
            raw_data.get('disruption_trend', 0)
        ),

        "peak_hour_overlap": float(
            raw_data.get('peak_hour_overlap', 0)
        ),

        # Derived Features
        "outdoor_work_intensity":
            derived["outdoor_work_intensity"],

        "weekly_income_dependency":
            derived["weekly_income_dependency"]

    }])


    # -------------------------------------------------
    # 5. Model Prediction
    # -------------------------------------------------
    prediction = model.predict(sample_df)
    score = prediction[0]


    # -------------------------------------------------
    # 6. Guardrail Logic
    # -------------------------------------------------
    if str(raw_data.get("zone_trust", "low")).lower() == "low":
        score *= 1.25

    final_score = min(100, round(float(score), 2))


    # -------------------------------------------------
    # 7. Risk Category
    # -------------------------------------------------
    if final_score <= 40:
        risk_category = "Low"
    elif final_score <= 70:
        risk_category = "Moderate"
    else:
        risk_category = "High"


    # -------------------------------------------------
    # 8. Risk Factors (Fixed Type Conversion)
    # -------------------------------------------------
    risk_factors = []

    avg_rain_days = float(raw_data.get("avg_rain_days", 0))
    working_hours = float(raw_data.get("working_hours", 0))
    peak_overlap = float(raw_data.get("peak_hour_overlap", 0))
    zone_count = str(raw_data.get("zone_count", "Single"))

    work_rain = str(raw_data.get("work_rain", "no")).lower()
    work_pollution = str(raw_data.get("work_pollution", "no")).lower()
    zone_trust = str(raw_data.get("zone_trust", "high")).lower()


    if avg_rain_days > 10:
        risk_factors.append("High rainfall exposure")

    if working_hours >= 8:
        risk_factors.append("Long working hours")

    if zone_count == "Multiple":
        risk_factors.append("Multi-zone operation")

    if peak_overlap > 0.6:
        risk_factors.append("High peak-hour exposure")

    if work_rain == "yes":
        risk_factors.append("Working during rainfall")

    if work_pollution == "yes":
        risk_factors.append("Exposure to polluted environment")

    if zone_trust == "low":
        risk_factors.append("Low zone reliability")


    # -------------------------------------------------
    # 9. Final Response
    # -------------------------------------------------
    return {
        "risk_score": final_score,
        "risk_category": risk_category,
        "risk_factors": risk_factors,
        "derived_metrics": derived
    }


# -------------------------------------------------
# Test Case
# -------------------------------------------------
if __name__ == "__main__":

    test_input = {
        "weekly_earnings": 5500,
        "working_days": 5,
        "working_hours": 8,
        "slot_type": "Evening",
        "work_type": "Full-time",
        "work_rain": "yes",
        "work_heat": "no",
        "work_pollution": "yes",
        "zone_trust": "high",
        "avg_rain_days": 10,
        "heat_risk_index": 0.4,
        "aqi_risk_index": 0.3,
        "zone_count": "Single",
        "disruption_trend": 1,
        "peak_hour_overlap": 0.6
    }

    result = predict_risk(test_input)

    print("\nRisk Prediction Output:\n")
    print(result)