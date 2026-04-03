import pandas as pd
import numpy as np
import joblib
import os
from sklearn.model_selection import train_test_split
from sklearn.ensemble import RandomForestRegressor
from sklearn.metrics import mean_absolute_error, r2_score

# Ensure directory exists
os.makedirs("models", exist_ok=True)

# Load Dataset
df = pd.read_csv("data/risk_dataset.csv")

# --- ARCHITECTURAL FIX: PREPROCESSING ---
# We must map the strings from our CSV to numbers so the model can learn.
# These mappings MUST match your predict_risk.py logic.

binary_map = {"yes": 1, "no": 0}
trust_map = {"high": 1, "low": 0}

df['work_rain'] = df['work_rain'].map(binary_map)
df['work_heat'] = df['work_heat'].map(binary_map)
df['work_pollution'] = df['work_pollution'].map(binary_map)
df['zone_trust'] = df['zone_trust'].map(trust_map)

# Drop non-numeric identity fields if they exist in your CSV
# (Insurance rule: We don't train on Names or Mobile numbers)
cols_to_drop = ["risk_score"]
X = df.drop(cols_to_drop, axis=1)
y = df["risk_score"]
# ---------------------------------------

# Train Test Split
X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.2, random_state=42
)

# Model - Optimized for the "Gaussian Overlap" we created
model = RandomForestRegressor(
    n_estimators=500,
    max_depth=12,         # Slightly lower to prevent overfitting the '100 spike'
    min_samples_split=5,
    min_samples_leaf=2,
    random_state=42,
    n_jobs=-1
)

print("Training Model on Hybrid Data...")
model.fit(X_train, y_train)

# Evaluation
y_pred = model.predict(X_test)
mae = mean_absolute_error(y_test, y_pred)
r2 = r2_score(y_test, y_pred)

print(f"\nModel Performance\nMAE: {mae:.2f}\nR2 Score: {r2:.4f}")

# Save Feature Names (Crucial for the Backend to stay in sync)
model.feature_names_in_ = X.columns.tolist()
joblib.dump(model, "models/risk_model.pkl")

print("\nModel and Feature Schema Saved Successfully!")