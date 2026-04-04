import 'package:flutter/material.dart';
import 'claim_page.dart';

class HomePage extends StatefulWidget {
  final Map<String, dynamic> riderInfo;

  const HomePage({super.key, required this.riderInfo});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  bool _isLoading = true;
  int riskScore = 0;
  int premium = 0;
  String riskCategory = "";

  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeIn);
    _loadMockData();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _loadMockData() async {
    await Future.delayed(const Duration(seconds: 2)); // Simulate AI processing

    // Compute mock risk score from rider info
    final earnings = widget.riderInfo['weekly_earnings'] ?? 5500;
    final days = widget.riderInfo['working_days'] ?? 6;
    final hours = widget.riderInfo['working_hours_per_day'] ?? 8;
    final vehicle = widget.riderInfo['vehicle_type'] ?? 'Bike';

    int score = 50;
    if (hours > 10) score += 10;
    if (vehicle == 'Bike') score += 15;
    if (vehicle == 'Cycle') score += 20;
    if (vehicle == 'Scooter') score += 10;
    if (days >= 6) score += 5;
    if (earnings < 4000) score += 10;

    score = score.clamp(0, 100);

    final plan = widget.riderInfo['selected_plan'] ?? 'Standard';
    final basePremium = plan == 'Basic' ? 29 : plan == 'Premium' ? 250 : 99;
    final finalPremium = (basePremium * (1 + score / 200)).round();

    String cat = score <= 40 ? "Low" : score <= 70 ? "Moderate" : "High";

    setState(() {
      riskScore = score;
      premium = finalPremium;
      riskCategory = cat;
      _isLoading = false;
    });
    _animController.forward();
  }

  Color get riskColor {
    if (riskScore <= 40) return Colors.green;
    if (riskScore <= 70) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    final riderName = widget.riderInfo['name'] ?? 'Rider';
    final plan = widget.riderInfo['selected_plan'] ?? 'Standard';
    final city = widget.riderInfo['city'] ?? 'Your City';
    final zone = widget.riderInfo['primary_zone'] ?? 'Primary Zone';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 60,
                    height: 60,
                    child: CircularProgressIndicator(color: Colors.orangeAccent, strokeWidth: 3),
                  ),
                  const SizedBox(height: 24),
                  const Text("Analyzing your risk profile...", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 8),
                  const Text("AI engine running", style: TextStyle(color: Colors.grey, fontSize: 13)),
                ],
              ),
            )
          : FadeTransition(
              opacity: _fadeAnim,
              child: CustomScrollView(
                slivers: [
                  // Hero AppBar
                  SliverAppBar(
                    expandedHeight: 200,
                    floating: false,
                    pinned: true,
                    backgroundColor: Colors.orangeAccent,
                    automaticallyImplyLeading: false,
                    flexibleSpace: FlexibleSpaceBar(
                      background: Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.deepOrange, Colors.orangeAccent],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.shield_rounded, color: Colors.white, size: 28),
                                  const SizedBox(width: 8),
                                  const Text("GigGuard", style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500)),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text("● ACTIVE", style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text("Hello, $riderName 👋", style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                              Text("$city · $zone", style: const TextStyle(color: Colors.white70, fontSize: 13)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    actions: [
                      IconButton(
                        icon: const Icon(Icons.logout, color: Colors.white),
                        onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
                      ),
                    ],
                  ),

                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Stats Row
                          Row(
                            children: [
                              Expanded(child: _buildStatCard(
                                label: "Risk Score",
                                value: riskScore.toString(),
                                sub: riskCategory,
                                icon: Icons.speed_rounded,
                                color: riskColor,
                              )),
                              const SizedBox(width: 12),
                              Expanded(child: _buildStatCard(
                                label: "Weekly Premium",
                                value: "₹$premium",
                                sub: plan,
                                icon: Icons.shield_rounded,
                                color: Colors.blueAccent,
                              )),
                            ],
                          ),

                          const SizedBox(height: 20),

                          // Risk Gauge
                          _buildRiskGauge(),

                          const SizedBox(height: 20),

                          // Active Plan Card
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [Color(0xFF1A1F2E), Color(0xFF2D3561)]),
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 12, offset: const Offset(0, 4))],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.verified_user_rounded, color: Colors.greenAccent, size: 24),
                                    const SizedBox(width: 10),
                                    Text("$plan Plan · Active", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                                    const Spacer(),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(color: Colors.greenAccent.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
                                      child: const Text("PROTECTED", style: TextStyle(color: Colors.greenAccent, fontSize: 11, fontWeight: FontWeight.bold)),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                const Divider(color: Colors.white12),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  children: [
                                    _buildPolicyDetail("Rainfall", Icons.water_drop_outlined, Colors.blueAccent),
                                    _buildPolicyDetail("Heatwave", Icons.local_fire_department_outlined, Colors.orangeAccent),
                                    _buildPolicyDetail("Pollution", Icons.air_outlined, Colors.tealAccent),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Weather Alert Banner
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.blue.shade200),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.water_drop, color: Colors.blue, size: 28),
                                const SizedBox(width: 12),
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text("Heavy Rain Alert – Koramangala", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                                      Text("Disruption detected. File a claim if impacted.", style: TextStyle(color: Colors.blueGrey, fontSize: 12)),
                                    ],
                                  ),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ClaimPage())),
                                  child: const Text("Claim →", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Quick Action Buttons
                          Row(
                            children: [
                              Expanded(child: _buildActionButton(Icons.add_circle_outline, "File Claim", Colors.deepOrange, () {
                                Navigator.push(context, MaterialPageRoute(builder: (_) => const ClaimPage()));
                              })),
                              const SizedBox(width: 12),
                              Expanded(child: _buildActionButton(Icons.history_rounded, "Past Claims", Colors.blueGrey, () {
                                _showMockClaimsHistory(context);
                              })),
                              const SizedBox(width: 12),
                              Expanded(child: _buildActionButton(Icons.person_outline, "Profile", Colors.purple, () {
                                _showRiderProfile(context);
                              })),
                            ],
                          ),

                          const SizedBox(height: 20),

                          // Recent Activity
                          const Text("Recent Activity", style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 10),
                          _buildActivityTile("Rainfall Payout", "₹320 credited to UPI", "2 days ago", Icons.water_drop, Colors.blue),
                          _buildActivityTile("Premium Deducted", "₹$premium deducted for this week", "4 days ago", Icons.payment, Colors.orange),
                          _buildActivityTile("Policy Renewed", "$plan plan renewed for 7 days", "1 week ago", Icons.shield, Colors.green),

                          const SizedBox(height: 30),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

      // FAB
      floatingActionButton: _isLoading ? null : FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ClaimPage())),
        backgroundColor: Colors.deepOrange,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("File Claim", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildStatCard({required String label, required String value, required String sub, required IconData icon, required Color color}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 12),
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: color)),
          Text(sub, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildRiskGauge() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Risk Level", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: riskScore / 100,
              minHeight: 12,
              backgroundColor: Colors.grey.shade200,
              color: riskColor,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Low", style: TextStyle(color: Colors.green, fontSize: 12)),
              Text("$riskScore / 100", style: TextStyle(fontWeight: FontWeight.bold, color: riskColor)),
              const Text("High", style: TextStyle(color: Colors.red, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPolicyDetail(String label, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }

  Widget _buildActionButton(IconData icon, String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityTile(String title, String sub, String time, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(sub, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          Text(time, style: const TextStyle(color: Colors.grey, fontSize: 11)),
        ],
      ),
    );
  }

  void _showMockClaimsHistory(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Past Claims", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildClaimHistoryTile("Rainfall – Koramangala", "₹320 paid", "Approved", Colors.green),
            _buildClaimHistoryTile("Heatwave – MG Road", "₹0 paid", "Flagged (duplicate)", Colors.red),
            _buildClaimHistoryTile("Rainfall – HSR Layout", "₹410 paid", "Approved", Colors.green),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildClaimHistoryTile(String title, String amount, String status, Color statusColor) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(status, style: TextStyle(color: statusColor, fontSize: 12)),
      trailing: Text(amount, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }

  void _showRiderProfile(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Rider Profile", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.person_outline), title: Text(widget.riderInfo['name'] ?? '-')),
            ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.location_city_outlined), title: Text(widget.riderInfo['city'] ?? '-')),
            ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.two_wheeler_outlined), title: Text(widget.riderInfo['vehicle_type'] ?? '-')),
            ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.shield_outlined), title: Text("${widget.riderInfo['selected_plan'] ?? 'Standard'} Plan")),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
