import joblib
import pandas as pd
import numpy as np
from feature_engineering import create_derived_features
from encoder import encode_slot_type, encode_work_type_categorical, encode_zone_count

# 1. Load the "Intelligence"
model = joblib.load("models/risk_model.pkl")

def get_model_prediction(raw_data):
    # 2. Process Raw UI Input (This is the 'Hybrid' step) 
    derived = create_derived_features(raw_data)
    
    # 3. Categorical Encoding (Matching your train.py)
    # We must convert strings back to the numeric format the model learned
    trust_map = {"high": 1, "low": 0}
    binary_map = {"yes": 1, "no": 0}

    # 4. Construct the Full 17-Feature Vector
    # THE ORDER MUST MATCH THE TRAINING CSV EXACTLY
    sample_df = pd.DataFrame([{
        "weekly_earnings": float(raw_data.get('weekly_earnings', 0)),
        "working_days": int(raw_data.get('working_days', 0)),
        "working_hours": int(raw_data.get('working_hours', 0)),
        "slot_type": encode_slot_type(raw_data.get("slot_type")),
        "work_type": encode_work_type_categorical(derived["exposure_score"]),
        "zone_count": encode_zone_count(raw_data.get("zone_count")),
        "avg_rain_days": int(raw_data.get('avg_rain_days', 0)),
        "heat_risk_index": float(raw_data.get('heat_risk_index', 0)),
        "aqi_risk_index": float(raw_data.get('aqi_risk_index', 0)),
        "zone_trust": trust_map.get(str(raw_data.get("zone_trust", "low")).lower(), 0),
        "work_rain": binary_map.get(str(raw_data.get("work_rain", "no")).lower(), 0),
        "work_heat": binary_map.get(str(raw_data.get("work_heat", "no")).lower(), 0),
        "work_pollution": binary_map.get(str(raw_data.get("work_pollution", "no")).lower(), 0),
        "disruption_trend": int(raw_data.get('disruption_trend', 0)),
        "peak_hour_overlap": float(raw_data.get('peak_hour_overlap', 0)),
        "outdoor_work_intensity": derived["outdoor_work_intensity"],
        "weekly_income_dependency": derived["weekly_income_dependency"]
    }])

    # 5. Execute Prediction
    prediction = model.predict(sample_df)
    
    # Apply the Anti-Spoofing Penalty manually if needed (Insurance Guardrail) 
    score = prediction[0]
    if raw_data.get("zone_trust") == "low":
        score *= 1.25
        
    return min(100, round(float(score), 2))

# --- TEST CASE (Screen 3 & 4 data) --- [cite: 121, 130]
test_input = {
    "weekly_earnings": 5500,
    "working_days": 5,
    "working_hours": 8,
    "slot_type": "Evening",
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

final_score = get_model_prediction(test_input)
print(f"Risk Score: {final_score}")