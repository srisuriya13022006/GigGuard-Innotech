import joblib
import pandas as pd


# Load Premium Model
model = joblib.load("models/premium_model.pkl")


def predict_premium(risk_output, raw_data):

    # ---------------------------------------
    # 1. Risk Output
    # ---------------------------------------
    risk_score = risk_output["risk_score"]
    risk_category = risk_output["risk_category"]

    category_map = {
        "Low": 0,
        "Moderate": 1,
        "High": 2
    }

    risk_category_encoded = category_map.get(risk_category, 1)

       
    # ---------------------------------------
    # 2. Model Input
    # ---------------------------------------
    sample = pd.DataFrame([{

        "risk_score": risk_score,
        "risk_category": risk_category_encoded,

        "weekly_earnings":
            float(raw_data.get("weekly_earnings", 0)),

        "working_hours":
            float(raw_data.get("working_hours", 0)),

        "rider_type":
            1 if raw_data.get("work_type") == "Full-time" else 0,

        "zone_count":
            2 if raw_data.get("zone_count") == "Multiple" else 1,

        "rain_risk_index":
            float(raw_data.get("avg_rain_days", 0)) / 30,

        "heat_risk_index":
            float(raw_data.get("heat_risk_index", 0)),

        "pollution_risk_index":
            float(raw_data.get("aqi_risk_index", 0)),

        "closure_risk_index":
            float(raw_data.get("disruption_trend", 0)),

        "protection_level":
            int(raw_data.get("protection_level", 1)),

        "desired_income_protection":
            float(raw_data.get("weekly_earnings", 0)) * 0.3,

        "max_payout_cap":
            1500

    }])


    # ---------------------------------------
    # 3. Base Premium
    # ---------------------------------------
    base_premium = model.predict(sample)[0]
    basic_premium = round(base_premium * 0.85)
    standard_premium = round(base_premium)
    plus_premium = round(base_premium * 1.2)


    # ---------------------------------------
    # 4. Risk Margin
    # ---------------------------------------
    if risk_category == "High":
        base_premium += 4
    elif risk_category == "Moderate":
        base_premium += 2
    else:
        base_premium += 1


    base_premium = max(29, base_premium)


    # ---------------------------------------
    # 5. Plan Tiers
    # ---------------------------------------
    weekly_earnings = float(raw_data.get("weekly_earnings", 0))

    basic_premium = max(29, round(base_premium * 0.85))
    standard_premium = max(35, round(base_premium))
    plus_premium = max(45, round(base_premium * 1.2))
    print(risk_category)
    risk_multiplier = {
    "Low": 0.20,
    "Moderate": 0.25,
    "High": 0.30
}
    coverage_cap = {
    "Basic": 800,
    "Standard": 1200,
    "Plus": 1500
}
    coverage = weekly_earnings * risk_multiplier[risk_category]

    plans = [
    {
        "plan": "Basic",
        "premium": basic_premium,
         "coverage": min(coverage,coverage_cap["Basic"])
    },
    {
        "plan": "Standard",
        "premium": standard_premium,
        "coverage": min(coverage,coverage_cap["Standard"])
    },
    {
        "plan": "Plus",
        "premium": plus_premium,
         "coverage": min(coverage,coverage_cap["Plus"])
    }
]
    # ---------------------------------------
    # 6. AI Recommendation
    # ---------------------------------------
    if base_premium <= 35:
        recommended_plan = plans[0]

    elif base_premium <= 45:
        recommended_plan = plans[1]

    else:
        recommended_plan = plans[2]


    # ---------------------------------------
    # 7. Pricing Explanation
    # ---------------------------------------
    pricing_factors = []

    if risk_category == "High":
        pricing_factors.append("High disruption risk")

    if float(raw_data.get("working_hours", 0)) > 8:
        pricing_factors.append("Long working hours")

    if raw_data.get("zone_count") == "Multiple":
        pricing_factors.append("Multi-zone exposure")

    if float(raw_data.get("avg_rain_days", 0)) > 10:
        pricing_factors.append("Frequent rainfall risk")


    # ---------------------------------------
    # 8. Final Response
    # ---------------------------------------
    return {
        "recommended_plan": recommended_plan,
        "available_plans": plans,
        "pricing_factors": pricing_factors
    }


# ---------------------------------------
# Test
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
        "zone_count": "Multiple",
        "avg_rain_days": 12,
        "heat_risk_index": 0.4,
        "aqi_risk_index": 0.3,
        "disruption_trend": 1
    }

    result = predict_premium(risk_output, raw_data)

    print(result)