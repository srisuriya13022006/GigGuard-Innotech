# feature_engineering.py

def create_derived_features(data):
    """
    Calculates non-linear risk features and intent-based exposure.
    Directly feeds into the risk profile and premium calculation.
    """
    # Raw numeric inputs from UI/API
    weekly_earnings = float(data.get('weekly_earnings', 0))
    working_days = float(data.get('working_days', 0))
    working_hours = float(data.get('working_hours', 0))
    # 1. Intent Mapping (The 'Gold Data' from Onboarding Step 2)
    # These determine payout eligibility for specific trigger events [cite: 61]
    intents = {
        "rain": 1 if str(data.get('work_rain', 'no')).lower() == 'yes' else 0,
        "heat": 1 if str(data.get('work_heat', 'no')).lower() == 'yes' else 0,
        "pollution": 1 if str(data.get('work_pollution', 'no')).lower() == 'yes' else 0
    }

    # 2. Composite Exposure Index
    # We weigh Rain highest (0.5) because it causes the most disruption [cite: 60, 79]
    exposure_score = (intents["rain"] * 0.5) + (intents["heat"] * 0.3) + (intents["pollution"] * 0.2)

    # 3. Derived Features
    # Defines the 'Exposure Duration' [cite: 33]
    outdoor_work_intensity = working_days * working_hours
    
    # Scales dependency based on intent 
    weekly_income_dependency = weekly_earnings * (1 + exposure_score)

    return {
        "outdoor_work_intensity": outdoor_work_intensity,
        "weekly_income_dependency": weekly_income_dependency,
        "exposure_score": exposure_score,
        "intents": intents
    }