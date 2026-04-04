import joblib
import pandas as pd


# Load Premium Model
model = joblib.load("models/premium_model.pkl")


def predict_premium(risk_output, raw_data):

    # ---------------------------------------
    # 1. Extract Risk Module Output
    # ---------------------------------------
    risk_score = risk_output["risk_score"]
    risk_category = risk_output["risk_category"]


    # Convert Category to Numeric
    category_map = {
        "Low": 0,
        "Moderate": 1,
        "High": 2
    }

    risk_category_encoded = category_map.get(risk_category, 1)


    # ---------------------------------------
    # 2. Build Model Input
    # ---------------------------------------
    sample = pd.DataFrame([{

        "risk_score": risk_score,
        "risk_category": risk_category_encoded,

        "weekly_earnings": float(
            raw_data.get("weekly_earnings", 0)
        ),

        "working_hours": int(
            raw_data.get("working_hours", 0)
        ),

        "rider_type": 1 if raw_data.get("work_type") == "Full-time" else 0,

        "zone_count": 2 if raw_data.get("zone_count") == "Multiple" else 1,

        "rain_risk_index":
            float(raw_data.get("heat_risk_index", 0)),

        "heat_risk_index":
            float(raw_data.get("heat_risk_index", 0)),

        "pollution_risk_index":
            float(raw_data.get("aqi_risk_index", 0)),

        "closure_risk_index":
            float(raw_data.get("disruption_trend", 0)),

        "protection_level":
            int(raw_data.get("protection_level", 1)),

        "desired_income_protection":
            float(
                raw_data.get("weekly_earnings", 0) * 0.3
            ),

        "max_payout_cap":
            int(raw_data.get("max_payout", 1200))

    }])


    # ---------------------------------------
    # 3. Base Premium Prediction
    # ---------------------------------------
    base_premium = model.predict(sample)[0]


    # ---------------------------------------
    # 4. Business Rule Layer
    # ---------------------------------------

    # Risk Margin
    if risk_category == "High":
        base_premium += 4
    elif risk_category == "Moderate":
        base_premium += 2
    else:
        base_premium += 1


    # Minimum Premium
    base_premium = max(29, base_premium)


    # ---------------------------------------
    # 5. Tier Rounding
    # ---------------------------------------

    if base_premium <= 35:
        final_premium = 29
        plan = "Basic"

    elif base_premium <= 45:
        final_premium = 39
        plan = "Standard"

    else:
        final_premium = 49
        plan = "Plus"


    # ---------------------------------------
    # 6. Protected Income Calculation
    # ---------------------------------------
    weekly_earnings = raw_data.get("weekly_earnings", 0)

    if plan == "Basic":
        income_cap = weekly_earnings * 0.25

    elif plan == "Standard":
        income_cap = weekly_earnings * 0.30

    else:
        income_cap = weekly_earnings * 0.35


    # ---------------------------------------
    # 7. Pricing Explanation
    # ---------------------------------------
    pricing_factors = []

    if risk_category == "High":
        pricing_factors.append("High disruption risk")

    if raw_data.get("working_hours", 0) > 8:
        pricing_factors.append("Long working hours")

    if raw_data.get("zone_count") == "Multiple":
        pricing_factors.append("Multi-zone exposure")

    if raw_data.get("avg_rain_days", 0) > 10:
        pricing_factors.append("Frequent rainfall risk")


    # ---------------------------------------
    # 8. Final Output
    # ---------------------------------------
    return {
        "final_weekly_premium": final_premium,
        "plan_tier": plan,
        "protected_income_cap": round(income_cap, 2),
        "pricing_factors": pricing_factors
    }


# ---------------------------------------
# Testing
# ---------------------------------------
if __name__ == "__main__":

    risk_output = {
        "risk_score": 72,
        "risk_category": "High"
    }

    raw_data = {
        "weekly_earnings": 5500,
        "working_hours": 8,
        "work_type": "Full-time",
        "zone_count": "Single",
        "avg_rain_days": 10,
        "heat_risk_index": 0.4,
        "aqi_risk_index": 0.3,
        "disruption_trend": 1
    }

    result = predict_premium(risk_output, raw_data)

    print("\nPremium Output:\n")
    print(result)