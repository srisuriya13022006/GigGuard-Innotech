import 'package:flutter/material.dart';

class ClaimPage extends StatefulWidget {
  const ClaimPage({super.key});

  @override
  State<ClaimPage> createState() => _ClaimPageState();
}

class _ClaimPageState extends State<ClaimPage> {
  String _triggerType = "Rainfall";
  double _triggerDuration = 4.0;
  String _zone = "Koramangala";
  bool _isLoading = false;
  Map<String, dynamic>? _claimResult;

  final List<Map<String, dynamic>> _triggerOptions = [
    {"type": "Rainfall", "icon": Icons.water_drop, "color": Colors.blueAccent, "desc": "Heavy rain disrupting deliveries"},
    {"type": "Heatwave", "icon": Icons.local_fire_department, "color": Colors.deepOrange, "desc": "Extreme heat above 45°C"},
    {"type": "Pollution", "icon": Icons.air, "color": Colors.teal, "desc": "Hazardous AQI levels"},
  ];

  void _submitClaim() async {
    setState(() { _isLoading = true; _claimResult = null; });
    await Future.delayed(const Duration(seconds: 2)); // Simulate AI processing

    // Mock AI result logic
    final hourlyWage = 5500 / (6 * 8); // earnings / (days * hours)
    final severityMultiplier = _triggerType == "Rainfall" ? 1.2 : _triggerType == "Heatwave" ? 1.0 : 1.1;
    final loss = (hourlyWage * _triggerDuration * severityMultiplier).round();
    final payout = (loss * 0.8).round(); // 80% coverage

    // Mock fraud detection - flag if duration > 10 hours
    final isFraud = _triggerDuration > 10;

    setState(() {
      _claimResult = {
        "fraud_detected": isFraud,
        "reason": isFraud
            ? "Claim duration exceeds reasonable disruption window. Flagged for manual review."
            : "All checks passed. Auto-approved by AI engine.",
        "loss_amount": loss.toDouble(),
        "final_payout": payout.toDouble(),
        "trigger_type": _triggerType,
        "trigger_duration": _triggerDuration,
      };
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text("File a Claim", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: _claimResult != null ? _buildResultView() : _buildClaimForm(),
      ),
    );
  }

  Widget _buildClaimForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Colors.deepOrange, Colors.orangeAccent]),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Row(
            children: [
              Icon(Icons.auto_awesome, color: Colors.white),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("AI-Powered Claim Review", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                    Text("No paperwork. Auto-approved in seconds.", style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),
        const Text("Disruption Type", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),

        // Trigger Type Selection
        ..._triggerOptions.map((opt) {
          final selected = _triggerType == opt["type"];
          final color = opt["color"] as Color;
          return GestureDetector(
            onTap: () => setState(() => _triggerType = opt["type"]),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: selected ? color.withOpacity(0.1) : Colors.white,
                border: Border.all(color: selected ? color : Colors.grey.shade300, width: selected ? 2 : 1),
                borderRadius: BorderRadius.circular(14),
                boxShadow: selected ? [BoxShadow(color: color.withOpacity(0.15), blurRadius: 8)] : [],
              ),
              child: Row(
                children: [
                  Icon(opt["icon"] as IconData, color: selected ? color : Colors.grey, size: 28),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(opt["type"] as String, style: TextStyle(fontWeight: FontWeight.bold, color: selected ? color : Colors.black87)),
                        Text(opt["desc"] as String, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  ),
                  if (selected) Icon(Icons.check_circle_rounded, color: color),
                ],
              ),
            ),
          );
        }),

        const SizedBox(height: 20),
        const Text("Affected Zone", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: _zone,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.map_outlined),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
          ),
          items: ["Koramangala", "HSR Layout", "Indiranagar", "MG Road", "Whitefield"]
              .map((z) => DropdownMenuItem(value: z, child: Text(z)))
              .toList(),
          onChanged: (v) => setState(() => _zone = v!),
        ),

        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text("Disruption Duration", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(20)),
              child: Text("${_triggerDuration.toStringAsFixed(1)} hrs", style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        Slider(
          value: _triggerDuration,
          min: 1, max: 12, divisions: 22,
          activeColor: Colors.deepOrange,
          onChanged: (v) => setState(() => _triggerDuration = v),
        ),

        if (_triggerDuration > 10)
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.red.shade200)),
            child: const Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: Colors.red, size: 18),
                SizedBox(width: 8),
                Expanded(child: Text("Duration over 10hrs may trigger fraud review", style: TextStyle(color: Colors.red, fontSize: 12))),
              ],
            ),
          ),

        const SizedBox(height: 30),
        SizedBox(
          width: double.infinity,
          height: 55,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _submitClaim,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepOrange,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              elevation: 4,
            ),
            child: _isLoading
                ? const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)),
                      SizedBox(width: 12),
                      Text("AI Reviewing Claim...", style: TextStyle(color: Colors.white, fontSize: 15)),
                    ],
                  )
                : const Text("SUBMIT FOR AI REVIEW →",
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildResultView() {
    final isFraud = _claimResult!['fraud_detected'] == true;
    final loss = _claimResult!['loss_amount'] as double;
    final payout = _claimResult!['final_payout'] as double;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Result Banner
        Container(
          padding: const EdgeInsets.all(24),
          width: double.infinity,
          decoration: BoxDecoration(
            color: isFraud ? Colors.red.shade50 : Colors.green.shade50,
            border: Border.all(color: isFraud ? Colors.red.shade300 : Colors.green.shade300, width: 2),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              Icon(
                isFraud ? Icons.gpp_bad_rounded : Icons.verified_rounded,
                color: isFraud ? Colors.red : Colors.green,
                size: 60,
              ),
              const SizedBox(height: 12),
              Text(
                isFraud ? "Claim Flagged 🚨" : "Claim Approved ✅",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isFraud ? Colors.red : Colors.green),
              ),
              const SizedBox(height: 8),
              Text(
                _claimResult!['reason'],
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54, fontSize: 13),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        if (!isFraud) ...[
          const Text("Payout Breakdown", style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _buildPayoutRow("Disruption Type", _claimResult!['trigger_type'], Icons.cloud_outlined, Colors.blue),
          _buildPayoutRow("Disruption Duration", "${_claimResult!['trigger_duration'].toStringAsFixed(1)} hours", Icons.timer_outlined, Colors.orange),
          _buildPayoutRow("Estimated Income Loss", "₹${loss.round()}", Icons.trending_down, Colors.red),
          const Divider(height: 30),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Colors.green, Color(0xFF00C853)]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Final Payout", style: TextStyle(color: Colors.white70, fontSize: 13)),
                    Text("Sent to UPI", style: TextStyle(color: Colors.white70, fontSize: 11)),
                  ],
                ),
                Text(
                  "₹${payout.round()}",
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 28),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(12)),
            child: const Row(
              children: [
                Icon(Icons.account_balance_wallet_outlined, color: Colors.blue),
                SizedBox(width: 10),
                Text("Payment will arrive within 2 minutes", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],

        const SizedBox(height: 30),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: OutlinedButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back),
            label: const Text("BACK TO DASHBOARD"),
            style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildPayoutRow(String label, String value, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(color: Colors.black54)),
          const Spacer(),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
