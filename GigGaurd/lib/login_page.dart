import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  bool _isOtpSent = false;
  bool _isLoading = false;

  // Change this to your local server IP for physical device testing
  final String baseUrl = "http://localhost:3000/api";

  Future<void> _sendOtp() async {
    setState(() => _isLoading = true);
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/request-otp'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"mobile": _phoneController.text}),
      );

      if (response.statusCode == 200) {
        setState(() => _isOtpSent = true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("OTP sent! Use 1234")),
        );
      } else {
        throw Exception("Failed to send OTP");
      }
    } catch (e) {
      _showError(e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _verifyOtp() async {
    setState(() => _isLoading = true);
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/verify-otp'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "mobile": _phoneController.text,
          "otp": _otpController.text,
        }),
      );

      final data = jsonDecode(response.body);

      if (data['status'] == 'EXISTING_USER') {
        // Go to Dashboard
        print("Token: ${data['token']}");
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Welcome back!")));
      } else if (data['status'] == 'NEW_USER') {
        // Navigate to Onboarding Form (Your Schema Fields)
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("New user! Redirecting to setup...")));
        // Navigator.push(context, MaterialPageRoute(builder: (context) => OnboardingForm(mobile: _phoneController.text)));
      }
    } catch (e) {
      _showError("Verification failed");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  @override
  Widget build(BuildContext context) {
    // Wrapping with MaterialApp provides the necessary Directionality and Theme context
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "GigGuard",
                  style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.orangeAccent),
                ),
                const Text(
                  "AI Parametric Insurance for Riders",
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
                const SizedBox(height: 50),

                TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  enabled: !_isOtpSent,
                  decoration: InputDecoration(
                    labelText: "Mobile Number",
                    prefixText: "+91 ",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),

                if (_isOtpSent) ...[
                  const SizedBox(height: 20),
                  TextField(
                    controller: _otpController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: "Enter 4-digit OTP",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],

                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : (_isOtpSent ? _verifyOtp : _sendOtp),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orangeAccent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(_isOtpSent ? "VERIFY & PROCEED" : "GET OTP",
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}