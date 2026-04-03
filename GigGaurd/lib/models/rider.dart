class Rider {
  String name;
  String mobile;
  String city;
  String primaryZone;
  String vehicleType;
  String workType;
  Map<String, bool> intent;
  int workingDays;
  int workingHours;
  int weeklyEarnings;
  String selectedPlan;
  String upiId;
  Map<String, bool> consents;

  Rider({
    required this.name,
    required this.mobile,
    required this.city,
    required this.primaryZone,
    required this.vehicleType,
    required this.workType,
    required this.intent,
    required this.workingDays,
    required this.workingHours,
    required this.weeklyEarnings,
    required this.selectedPlan,
    required this.upiId,
    required this.consents,
  });

  Map<String, dynamic> toJson() {
    return {
      "name": name,
      "mobile": mobile,
      "city": city,
      "primary_zone": primaryZone,
      "vehicle_type": vehicleType,
      "work_type": workType,
      "intent": intent,
      "working_days": workingDays,
      "working_hours_per_day": workingHours,
      "weekly_earnings": weeklyEarnings,
      "selected_plan": selectedPlan,
      "upi_id": upiId,
      "consents": consents,
    };
  }

  factory Rider.fromJson(Map<String, dynamic> json) {
    return Rider(
      name: json["name"],
      mobile: json["mobile"],
      city: json["city"],
      primaryZone: json["primary_zone"],
      vehicleType: json["vehicle_type"],
      workType: json["work_type"],
      intent: Map<String, bool>.from(json["intent"]),
      workingDays: json["working_days"],
      workingHours: json["working_hours_per_day"],
      weeklyEarnings: json["weekly_earnings"],
      selectedPlan: json["selected_plan"],
      upiId: json["upi_id"],
      consents: Map<String, bool>.from(json["consents"]),
    );
  }
}