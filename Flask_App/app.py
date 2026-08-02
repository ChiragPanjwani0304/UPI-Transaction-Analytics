from flask import Flask, request, render_template, jsonify
import joblib
import json
import numpy as np

app = Flask(__name__)

# Load model and features
model = joblib.load('churn_model.pkl')
with open('features.json', 'r') as f:
    features = json.load(f)

def get_risk_level(probability):
    if probability >= 0.7:
        return "High Risk", "#e74c3c", "🔴"
    elif probability >= 0.4:
        return "Medium Risk", "#f39c12", "🟠"
    else:
        return "Low Risk", "#27ae60", "🟢"

def get_recommendations(risk_level):
    recommendations = {
        "High Risk": [
            "Offer cashback of 10% on next 3 transactions",
            "Send personalized push notification immediately",
            "Provide zero transaction fee for 30 days",
            "Assign a customer success manager"
        ],
        "Medium Risk": [
            "Send re-engagement email with offers",
            "Offer 5% cashback on UPI transactions",
            "Show personalized merchant recommendations"
        ],
        "Low Risk": [
            "Enroll in loyalty rewards program",
            "Offer referral bonus for bringing new users",
            "Upgrade to premium account benefits"
        ]
    }
    return recommendations[risk_level]

@app.route('/')
def home():
    return render_template('index.html')

@app.route('/predict', methods=['POST'])
def predict():
    try:
        data = request.form
        input_features = np.array([[
            float(data['frequency']),
            float(data['monetary']),
            float(data['avg_transaction_value']),
            float(data['failure_rate']),
            float(data['upi_usage_pct']),
            float(data['active_months'])
        ]])
        
        probability = model.predict_proba(input_features)[0][1]
        risk_level, color, emoji = get_risk_level(probability)
        recommendations = get_recommendations(risk_level)
        
        return render_template('result.html',
            probability=round(probability * 100, 2),
            risk_level=risk_level,
            color=color,
            emoji=emoji,
            recommendations=recommendations
        )
    except Exception as e:
        return f"Error: {str(e)}"

if __name__ == '__main__':
    app.run(debug=True)