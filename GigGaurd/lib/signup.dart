import 'package:flutter/material.dart';
import 'home_page.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  int _currentStep = 0;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _zoneController = TextEditingController();
  final TextEditingController _upiController = TextEditingController();
  final TextEditingController _earningsController = TextEditingController();

  String _vehicleType = "Bike";
  int _workingDays = 6;
  int _workingHours = 8;
  String _workType = "Full-time";
  String _selectedPlan = "Standard";

  Map<String, bool> _intents = {"rain": true, "heat": false, "pollution": false};
  Map<String, bool> _consents = {"location": false, "data": false, "pricing": false};

  void _submitMock() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_consents.values.every((v) => v)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please accept all consents to proceed.")),
      );
      return;
    }

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 2)); // Simulate API call
    setState(() => _isLoading = false);

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => HomePage(
          riderInfo: {
            "name": _nameController.text.isEmpty ? "Arjun Kumar" : _nameController.text,
            "mobile": _mobileController.text,
            "city": _cityController.text,
            "primary_zone": _zoneController.text,
            "selected_plan": _selectedPlan,
            "weekly_earnings": int.tryParse(_earningsController.text) ?? 5500,
            "working_days": _workingDays,
            "working_hours_per_day": _workingHours,
            "vehicle_type": _vehicleType,
            "work_type": _workType,
            "intent": _intents,
          },
        ),
      ),
    );
  }

  Widget _buildStepIndicator() {
    return Row(
      children: List.generate(3, (i) {
        return Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            height: 4,
            decoration: BoxDecoration(
              color: i <= _currentStep ? Colors.orangeAccent : Colors.grey.shade200,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text("Create GigGuard Account", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: Colors.orangeAccent),
                  const SizedBox(height: 20),
                  const Text("Setting up your profile...", style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 8),
                  const Text("Calculating risk score & premium", style: TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStepIndicator(),
                    const SizedBox(height: 25),

                    // Section 1: Identity
                    _buildSectionHeader(Icons.person_outline, "Identity", Colors.orange),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _nameController,
                      decoration: _inputDeco("Full Name", Icons.badge_outlined),
                      validator: (v) => (v == null || v.length < 3) ? "Enter valid name" : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _mobileController,
                      keyboardType: TextInputType.phone,
                      maxLength: 10,
                      decoration: _inputDeco("Mobile Number", Icons.phone_outlined, prefix: "+91 "),
                      validator: (v) => (v == null || v.length != 10) ? "Enter 10-digit number" : null,
                    ),

                    // Section 2: Work Details
                    _buildSectionHeader(Icons.work_outline, "Location & Work", Colors.blue),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _cityController,
                      decoration: _inputDeco("City", Icons.location_city_outlined),
                      validator: (v) => v!.isEmpty ? "Required" : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _zoneController,
                      decoration: _inputDeco("Primary Delivery Zone", Icons.map_outlined),
                      validator: (v) => v!.isEmpty ? "Required" : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _vehicleType,
                      items: ["Bike", "Scooter", "Cycle"]
                          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                          .toList(),
                      onChanged: (v) => setState(() => _vehicleType = v!),
                      decoration: _inputDeco("Vehicle Type", Icons.two_wheeler_outlined),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _workType,
                      items: ["Full-time", "Part-time"]
                          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                          .toList(),
                      onChanged: (v) => setState(() => _workType = v!),
                      decoration: _inputDeco("Work Type", Icons.schedule_outlined),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Working Days: $_workingDays", style: const TextStyle(fontSize: 13, color: Colors.black87)),
                              Slider(
                                value: _workingDays.toDouble(),
                                min: 1, max: 7, divisions: 6,
                                activeColor: Colors.orangeAccent,
                                onChanged: (v) => setState(() => _workingDays = v.round()),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Hours/Day: $_workingHours", style: const TextStyle(fontSize: 13, color: Colors.black87)),
                              Slider(
                                value: _workingHours.toDouble(),
                                min: 4, max: 12, divisions: 4,
                                activeColor: Colors.orangeAccent,
                                onChanged: (v) => setState(() => _workingHours = v.round()),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _earningsController,
                      keyboardType: TextInputType.number,
                      decoration: _inputDeco("Avg. Weekly Earnings (₹)", Icons.currency_rupee_outlined),
                      validator: (v) => v!.isEmpty ? "Required for risk profiling" : null,
                    ),

                    // Section 3: Plan & Protection
                    _buildSectionHeader(Icons.shield_outlined, "Protection Plan", Colors.green),
                    const SizedBox(height: 12),
                    Row(
                      children: ["Basic", "Standard", "Premium"].map((plan) {
                        final selected = _selectedPlan == plan;
                        final colors = {"Basic": Colors.blue, "Standard": Colors.orange, "Premium": Colors.purple};
                        final prices = {"Basic": "₹29", "Standard": "₹99", "Premium": "₹250"};
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedPlan = plan),
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: selected ? colors[plan]!.withOpacity(0.1) : Colors.white,
                                border: Border.all(color: selected ? colors[plan]! : Colors.grey.shade300, width: selected ? 2 : 1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                children: [
                                  Text(plan, style: TextStyle(fontWeight: FontWeight.bold, color: selected ? colors[plan]! : Colors.black54, fontSize: 13)),
                                  const SizedBox(height: 4),
                                  Text("${prices[plan]}/wk", style: TextStyle(color: selected ? colors[plan]! : Colors.grey, fontSize: 12)),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 20),
                    _buildSectionHeader(Icons.umbrella_outlined, "Protection Intent", Colors.teal),
                    const SizedBox(height: 8),
                    ..._intents.keys.map((key) {
                      final icons = {"rain": Icons.water_drop_outlined, "heat": Icons.local_fire_department_outlined, "pollution": Icons.air_outlined};
                      final labels = {"rain": "Rain Protection", "heat": "Heatwave Protection", "pollution": "Pollution Protection"};
                      return CheckboxListTile(
                        title: Row(children: [Icon(icons[key], size: 18, color: Colors.teal), const SizedBox(width: 8), Text(labels[key]!)]),
                        value: _intents[key],
                        activeColor: Colors.teal,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        onChanged: (v) => setState(() => _intents[key] = v!),
                      );
                    }),

                    // Section 4: Payout
                    _buildSectionHeader(Icons.account_balance_wallet_outlined, "Payout Details", Colors.indigo),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _upiController,
                      decoration: _inputDeco("UPI ID (e.g., rider@oksbi)", Icons.payments_outlined),
                      validator: (v) => v!.isEmpty ? "Required for payouts" : null,
                    ),
                    const SizedBox(height: 20),
                    ..._consents.keys.map((key) {
                      final desc = {
                        "location": "I consent to location data usage for zone validation",
                        "data": "I consent to data processing for risk profiling",
                        "pricing": "I consent to AI-based dynamic pricing"
                      };
                      return CheckboxListTile(
                        title: Text(desc[key]!, style: const TextStyle(fontSize: 13)),
                        value: _consents[key],
                        activeColor: Colors.orangeAccent,
                        onChanged: (v) => setState(() => _consents[key] = v!),
                      );
                    }),

                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: _submitMock,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orangeAccent,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: 4,
                        ),
                        child: const Text("JOIN GIGGUARD →",
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17)),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSectionHeader(IconData icon, String title, Color color) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 4),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Text(title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  InputDecoration _inputDeco(String label, IconData icon, {String? prefix}) {
    return InputDecoration(
      labelText: label,
      prefixText: prefix,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Colors.white,
      counterText: "",
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
    );
  }
}