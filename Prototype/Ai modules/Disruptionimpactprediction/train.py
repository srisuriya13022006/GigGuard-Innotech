import pandas as pd
import numpy as np
import joblib

from sklearn.model_selection import train_test_split
from sklearn.ensemble import RandomForestRegressor
from sklearn.metrics import mean_absolute_error, r2_score
from sklearn.preprocessing import StandardScaler


print("Loading Dataset...")

# Load dataset
df = pd.read_csv("disruption_dataset.csv")

print("Dataset Loaded")
print(df.head())


# ----------------------------------
# Feature / Target Split
# ----------------------------------

X = df.drop("estimated_income_loss", axis=1)
y = df["estimated_income_loss"]


# ----------------------------------
# Train Test Split
# ----------------------------------

X_train, X_test, y_train, y_test = train_test_split(
    X,
    y,
    test_size=0.2,
    random_state=42
)

print("\nTraining Size:", X_train.shape)
print("Testing Size:", X_test.shape)


# ----------------------------------
# Model Training
# ----------------------------------

print("\nTraining Model...")

model = RandomForestRegressor(
    n_estimators=200,
    max_depth=12,
    random_state=42,
    n_jobs=-1
)

model.fit(X_train, y_train)

print("Training Completed!")


# ----------------------------------
# Predictions
# ----------------------------------

predictions = model.predict(X_test)


# ----------------------------------
# Model Performance
# ----------------------------------

mae = mean_absolute_error(y_test, predictions)
r2 = r2_score(y_test, predictions)

print("\nModel Performance")
print("MAE:", mae)
print("R2 Score:", r2)


# ----------------------------------
# Feature Importance
# ----------------------------------

feature_importance = pd.DataFrame({
    "feature": X.columns,
    "importance": model.feature_importances_
}).sort_values(by="importance", ascending=False)

print("\nFeature Importance:")
print(feature_importance)


# ----------------------------------
# Save Model
# ----------------------------------

joblib.dump(model, "disruption_model.pkl")

print("\nModel Saved Successfully!")


# ----------------------------------
# Save Feature Importance
# ----------------------------------

feature_importance.to_csv(
    "feature_importance_module3.csv",
    index=False
)

print("Feature Importance Saved!")