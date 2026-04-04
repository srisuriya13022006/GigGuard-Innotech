def rule_engine(trigger_data, rider_data, impact_data):

    rule_score = 0
    flags = []

    # Zone Match
    if trigger_data["zone"] != rider_data["operating_zone"]:
        rule_score += 30
        flags.append("Zone mismatch")

    # Platform activity
    if not rider_data.get("platform_active", True):
        rule_score += 25
        flags.append("No platform activity")

    # Duplicate claim
    if rider_data.get("duplicate_claim", False):
        rule_score += 35
        flags.append("Duplicate claim")

    # Claim frequency
    if rider_data.get("claims_last_7_days", 0) > 3:
        rule_score += 20
        flags.append("High claim frequency")

    # Zone recency
    if rider_data.get("zone_last_changed_days", 30) < 7:
        rule_score += 20
        flags.append("Recent zone change")

    return rule_score, flags