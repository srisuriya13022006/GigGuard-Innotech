import pandas as pd
import joblib

from sklearn.model_selection import train_test_split
from sklearn.ensemble import RandomForestRegressor
from sklearn.metrics import mean_absolute_error, r2_score


# Load Dataset
df = pd.read_csv("data/premium_dataset.csv")

print("Dataset Loaded")
print(df.head())


# Features and Target
X = df.drop("base_premium", axis=1)
y = df["base_premium"]


# Train Test Split
X_train, X_test, y_train, y_test = train_test_split(
    X, y,
    test_size=0.2,
    random_state=42
)

print("Training Size:", X_train.shape)
print("Testing Size:", X_test.shape)


# Model
model = RandomForestRegressor(
    n_estimators=500,
    max_depth=12,
    random_state=42,
    n_jobs=-1
)

print("Training Premium Model...")

model.fit(X_train, y_train)

print("Training Completed!")


# Predictions
pred = model.predict(X_test)


# Evaluation
mae = mean_absolute_error(y_test, pred)
r2 = r2_score(y_test, pred)

print("\nModel Performance")
print("MAE:", mae)
print("R2 Score:", r2)


# Save Model
joblib.dump(model, "models/premium_model.pkl")

print("\nPremium Model Saved Successfully!")