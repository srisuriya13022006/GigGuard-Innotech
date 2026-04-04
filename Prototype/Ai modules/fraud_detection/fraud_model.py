import numpy as np
import pandas as pd
from sklearn.ensemble import IsolationForest
import joblib


# ----------------------------
# Generate Synthetic Data
# ----------------------------

np.random.seed(42)

n_samples = 1500

data = pd.DataFrame({

    "zone_match_score": np.random.choice([0,1], n_samples, p=[0.2,0.8]),

    "work_hour_overlap": np.random.choice([0,1], n_samples, p=[0.3,0.7]),

    "active_status_match": np.random.choice([0,1], n_samples, p=[0.15,0.85]),

    "claims_last_7_days": np.random.randint(0,6,n_samples),

    "duplicate_event_attempt": np.random.choice([0,1], n_samples, p=[0.9,0.1]),

    "zone_change_recency_days": np.random.randint(1,30,n_samples),

    "trigger_severity": np.random.uniform(0.2,1.0,n_samples),

    "payout_amount": np.random.uniform(50,600,n_samples)

})


# ----------------------------
# Train Isolation Forest
# ----------------------------

model = IsolationForest(
    n_estimators=150,
    contamination=0.12,
    random_state=42
)

model.fit(data)


# ----------------------------
# Save Model
# ----------------------------

joblib.dump(model, "models/fraud_model.pkl")

print("Fraud Model Trained Successfully")