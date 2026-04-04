from fraud_rules import rule_engine
import joblib
import pandas as pd

model = joblib.load("models/fraud_model.pkl")


def predict_fraud(trigger_data, rider_data, impact_data):

    # -----------------------
    # Rule Engine
    # -----------------------

    rule_score, flags = rule_engine(
        trigger_data,
        rider_data,
        impact_data
    )

    # -----------------------
    # ML Features
    # -----------------------

    features = {

        "zone_match_score": 1 if trigger_data["zone"] == rider_data["operating_zone"] else 0,

        "work_hour_overlap": 1,

        "active_status_match": 1 if rider_data.get("platform_active",True) else 0,

        "claims_last_7_days": rider_data.get("claims_last_7_days",0),

        "duplicate_event_attempt": 1 if rider_data.get("duplicate_claim",False) else 0,

        "zone_change_recency_days": rider_data.get("zone_last_changed_days",20),

        "trigger_severity": trigger_data["trigger_severity"],

        "payout_amount": impact_data["estimated_income_loss"]

    }

    sample = pd.DataFrame([features])

    anomaly_score = model.decision_function(sample)[0]

# Normalize safely
    ml_score = int(max(0, min(100, (0.5 - anomaly_score) * 100)))

    # -----------------------
    # Hybrid Score
    # -----------------------

    final_score = (rule_score * 0.6) + (ml_score * 0.4)

    # -----------------------
    # Status
    # -----------------------

    if final_score <= 30:
        status = "Verified"
        decision = "Allow payout"

    elif final_score <= 60:
        status = "Needs Review"
        decision = "Hold payout"

    else:
        status = "Flagged"
        decision = "Block payout"


    return {
        "fraud_score": round(final_score,2),
        "rule_score": rule_score,
        "ml_score": ml_score,
        "status": status,
        "decision": decision,
        "fraud_flags": flags
    }