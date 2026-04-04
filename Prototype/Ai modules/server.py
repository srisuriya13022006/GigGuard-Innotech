# # app.py
# from flask import Flask, request, jsonify
# from risk_predictor import predict_risk

# app = Flask(__name__)

# @app.route('/riskpredict', methods=['POST'])
# def predict():
#     try:
#         data = request.get_json()
#         if not data:
#             return jsonify({"status": "error", "message": "No input provided"}), 400

#         # The 'predict_risk' function now returns the FULL response object
#         response = predict_risk(data)

#         # Return it directly. Do not re-wrap it.
#         return jsonify(response)

#     except Exception as e:
#         return jsonify({"status": "error", "message": str(e)}), 400

# if __name__ == '__main__':
#     app.run(debug=True, port=5000)

# from flask import Flask, request, jsonify
# from risk_predictor import predict_risk
# from premium_predictor import predict_premium

# app = Flask(__name__)


# @app.route('/predict', methods=['POST'])
# def predict():

#     try:
#         data = request.get_json()

#         if not data:
#             return jsonify({
#                 "status": "error",
#                 "message": "No input provided"
#             }), 400


#         # -------------------------------------
#         # Module 1 — Risk Predictor
#         # -------------------------------------
#         risk_output = predict_risk(data)


#         # -------------------------------------
#         # Module 2 — Premium Predictor
#         # -------------------------------------
#         premium_output = predict_premium(
#             risk_output,
#             data
#         )


#         # -------------------------------------
#         # Final Combined Response
#         # -------------------------------------
#         final_response = {
#             "risk_analysis": risk_output,
#             "premium_plan": premium_output
#         }


#         return jsonify(final_response)


#     except Exception as e:
#         return jsonify({
#             "status": "error",
#             "message": str(e)
#         }), 400


# if __name__ == '__main__':
#     app.run(debug=True, port=5000)
from flask import Flask, request, jsonify

from risk_predictor import predict_risk
from premium_predictor import predict_premium
from impact_predictor import predict_impact
from fraud_predictor import predict_fraud

app = Flask(__name__)


# -------------------------------------
# Main Predict API (Module 1 + 2)
# -------------------------------------
@app.route('/predict', methods=['POST'])
def predict():

    try:
        data = request.get_json()

        risk_output = predict_risk(data)

        premium_output = predict_premium(
            risk_output,
            data
        )

        return jsonify({
            "risk_analysis": risk_output,
            "premium_plan": premium_output
        })

    except Exception as e:
        return jsonify({
            "status": "error",
            "message": str(e)
        }), 400


# -------------------------------------
# Module 3 — Impact Predictor API
# -------------------------------------
@app.route('/impact-predict', methods=['POST'])
def impact_predict():


    try:
        data = request.get_json()

        if not data:
            return jsonify({
                "status": "error",
                "message": "No input provided"
            }), 400


        # Trigger Data
        trigger_data = {
            "trigger_type": data.get("trigger_type"),
            "trigger_duration": data.get("trigger_duration"),
            "trigger_severity": data.get("trigger_severity"),
            "zone": data.get("zone"),
            "overlap_ratio": data.get("overlap_ratio"),
            "zone_activity": data.get("zone_activity"),
            "day_of_week": data.get("day_of_week")
        }


        # Rider Data
        rider_data = {
            "weekly_earnings": data.get("weekly_earnings"),
            "working_hours": data.get("working_hours"),
            "coverage_tier": data.get("coverage_tier"),
            "operating_zone": data.get("operating_zone"),
            "active_slot": data.get("active_slot")
        }


        impact_output = predict_impact(
            trigger_data,
            rider_data
        )


        return jsonify({
            "impact_prediction": impact_output
        })


    except Exception as e:
        return jsonify({
            "status": "error",
            "message": str(e)
        }), 400


# -------------------------------------
# Module 4 — Fraud Detection API
# -------------------------------------
@app.route('/fraud-detect', methods=['POST'])
def fraud_detect():

    try:

        data = request.get_json()

        # ---------------------------
        # Trigger Data
        # ---------------------------

        trigger_data = {
            "trigger_type": data.get("trigger_type"),
            "trigger_duration": data.get("trigger_duration"),
            "trigger_severity": data.get("trigger_severity"),
            "zone": data.get("zone"),
            "overlap_ratio": data.get("overlap_ratio"),
            "zone_activity": data.get("zone_activity"),
            "day_of_week": data.get("day_of_week")
        }

        # ---------------------------
        # Rider Data
        # ---------------------------

        rider_data = {
            "weekly_earnings": data.get("weekly_earnings"),
            "working_hours": data.get("working_hours"),
            "coverage_tier": data.get("coverage_tier"),
            "operating_zone": data.get("operating_zone"),
            "active_slot": data.get("active_slot"),

            # Fraud fields
            "platform_active": data.get("platform_active", True),
            "claims_last_7_days": data.get("claims_last_7_days", 0),
            "duplicate_claim": data.get("duplicate_claim", False),
            "zone_last_changed_days": data.get("zone_last_changed_days", 20)
        }

        # ---------------------------
        # First Run Impact Module
        # ---------------------------

        impact_output = predict_impact(
            trigger_data,
            rider_data
        )

        # ---------------------------
        # Run Fraud Module
        # ---------------------------

        fraud_output = predict_fraud(
            trigger_data,
            rider_data,
            impact_output
        )

        return jsonify({
            "impact_prediction": impact_output,
            "fraud_analysis": fraud_output
        })

    except Exception as e:
        return jsonify({
            "status": "error",
            "message": str(e)
        }), 400
    

if __name__ == '__main__':
    app.run(debug=True, port=5000)