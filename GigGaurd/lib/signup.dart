import 'package:flutter/material.dart';
import 'package:frontend/otp_verify_page.dart';
import 'models/rider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _formKey = GlobalKey<FormState>();
  final String baseUrl = "http://localhost:3000/api";
  bool _isLoading = false;

  // Form Fields based on Rider Schema
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController(); // Now entered here first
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


  Future<void> _initiateSignup() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_consents.values.every((element) => element)) {
      _showError("Please accept all consents to proceed.");
      return;
    }

    setState(() => _isLoading = true);

    try {
      final rider = Rider(
        name: _nameController.text,
        mobile: _mobileController.text,
        city: _cityController.text,
        primaryZone: _zoneController.text,
        vehicleType: _vehicleType,
        workType: _workType,
        intent: _intents,
        workingDays: _workingDays,
        workingHours: _workingHours,
        weeklyEarnings: int.parse(_earningsController.text),
        selectedPlan: _selectedPlan,
        upiId: _upiController.text,
        consents: _consents,
      );

      final response = await http.post(
        Uri.parse("http://localhost:8080/api/signup"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(rider.toJson()),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Signup Successful")),
        );

        // 👉 Navigate to next screen (optional)
        // Navigator.pushReplacement(...);

      } else {
        final error = jsonDecode(response.body);
        throw Exception(error["message"] ?? "Signup failed");
      }

    } catch (e) {
      _showError(e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }
  // Future<void> _initiateSignup() async {
  //   if (!_formKey.currentState!.validate()) return;
  //
  //   if (!_consents.values.every((element) => element)) {
  //     _showError("Please accept all consents to proceed.");
  //     return;
  //   }
  //
  //   // Create Rider object
  //   final rider = Rider(
  //     name: _nameController.text,
  //     mobile: _mobileController.text,
  //     city: _cityController.text,
  //     primaryZone: _zoneController.text,
  //     vehicleType: _vehicleType,
  //     workType: _workType,
  //     intent: _intents,
  //     workingDays: _workingDays,
  //     workingHours: _workingHours,
  //     weeklyEarnings: int.parse(_earningsController.text),
  //     selectedPlan: _selectedPlan,
  //     upiId: _upiController.text,
  //     consents: _consents,
  //   );
  //
  //   ScaffoldMessenger.of(context).showSnackBar(
  //     const SnackBar(content: Text("Proceeding to OTP verification")),
  //   );
  //
  //   // 🔥 Navigate to OTP page
  //   Navigator.push(
  //     context,
  //     MaterialPageRoute(
  //       builder: (context) => OtpVerifyPage(rider: rider),
  //     ),
  //   );
  // }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(title: const Text("Create GigGuard Account")),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Identity", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: "Full Name", border: OutlineInputBorder()),
                  validator: (v) => (v == null || v.length < 3) ? "Enter valid name" : null,
                ),
                const SizedBox(height: 15),
                TextFormField(
                  controller: _mobileController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: "Mobile Number", prefixText: "+91 ", border: OutlineInputBorder()),
                  validator: (v) => (v == null || v.length != 10) ? "Enter 10-digit number" : null,
                ),

                const Divider(height: 40),
                const Text("Location & Work", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _cityController,
                  decoration: const InputDecoration(labelText: "City", border: OutlineInputBorder()),
                  validator: (v) => v!.isEmpty ? "Required" : null,
                ),
                const SizedBox(height: 15),
                TextFormField(
                  controller: _zoneController,
                  decoration: const InputDecoration(labelText: "Primary Delivery Zone", border: OutlineInputBorder()),
                  validator: (v) => v!.isEmpty ? "Required" : null,
                ),

                const SizedBox(height: 15),
                DropdownButtonFormField(
                  value: _vehicleType,
                  items: ["Bike", "Scooter", "Cycle"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (v) => setState(() => _vehicleType = v.toString()),
                  decoration: const InputDecoration(labelText: "Vehicle Type", border: OutlineInputBorder()),
                ),

                const SizedBox(height: 15),
                TextFormField(
                  controller: _earningsController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Avg. Weekly Earnings (₹)", border: OutlineInputBorder()),
                  validator: (v) => v!.isEmpty ? "Required for risk profiling" : null,
                ),

                const Divider(height: 40),
                const Text("Protection Intent", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                CheckboxListTile(
                  title: const Text("Rain Protection"),
                  subtitle: const Text("Payouts during heavy monsoon"),
                  value: _intents["rain"],
                  onChanged: (v) => setState(() => _intents["rain"] = v!),
                ),
                CheckboxListTile(
                  title: const Text("Heatwave Protection"),
                  subtitle: const Text("Payouts during 45°C+ days"),
                  value: _intents["heat"],
                  onChanged: (v) => setState(() => _intents["heat"] = v!),
                ),

                const Divider(height: 40),
                const Text("Payout Details", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                TextFormField(
                  controller: _upiController,
                  decoration: const InputDecoration(labelText: "UPI ID (e.g., rider@oksbi)", border: OutlineInputBorder()),
                  validator: (v) => v!.isEmpty ? "Required for payouts" : null,
                ),

                const SizedBox(height: 20),
                ..._consents.keys.map((key) => CheckboxListTile(
                  title: Text("I agree to $key terms"),
                  value: _consents[key],
                  onChanged: (v) => setState(() => _consents[key] = v!),
                )).toList(),

                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _initiateSignup,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orangeAccent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text("VERIFY MOBILE & JOIN", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      );
  }
}