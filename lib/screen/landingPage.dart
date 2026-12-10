import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:partners/screen/home.dart';
import 'package:partners/service/api_calls.dart';
import 'package:partners/theme/palette.dart';
import 'package:partners/widgets/MenuItems_widget.dart';
import 'package:partners/widgets/custom_snackbar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../authenticationFiles/login.dart';
import '../authenticationFiles/register.dart';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

class CommissionStructure extends StatefulWidget {
  static const String routeName = '/';
  static Route route() {
    return MaterialPageRoute(
      settings: const RouteSettings(name: routeName),
      builder: (_) => const CommissionStructure(),
    );
  }

  const CommissionStructure({super.key});

  @override
  State<CommissionStructure> createState() => _CommissionStructureState();
}

class _CommissionStructureState extends State<CommissionStructure> {
  // Calculator States
  int _roomsInspected = 3;
  int _vehiclesInspected = 1;
  int _landsInspected = 1;
  bool _offlineSalesClosed = true;

  // Static Pricing Models
  final double _roomInspectFee = 150.0;
  final double _vehicleInspectFee = 350.0;
  final double _landInspectFee = 550.0;
  final double _agentCutPercent = 0.45;

  // Estimated average asset sales values to compute the 30% of the 6% service fee
  // (Avg Room Rent: GHS 2,000 | Avg Vehicle: GHS 60,000 | Avg Land: GHS 80,000)
  final double _avgRoomOfflineBonus = (2000 * 0.06) * 0.30; // GHS 36.00
  final double _avgVehicleOfflineBonus = (60000 * 0.06) * 0.30; // GHS 1,080.00
  final double _avgLandOfflineBonus = (80000 * 0.06) * 0.30; // GHS 1,440.00

  double _calculatorItemPrice = 500.0;

  double get _totalInspectionEarnings {
    double rooms = _roomsInspected * (_roomInspectFee * _agentCutPercent);
    double vehicles =
        _vehiclesInspected * (_vehicleInspectFee * _agentCutPercent);
    double lands = _landsInspected * (_landInspectFee * _agentCutPercent);
    return rooms + vehicles + lands;
  }

  double get _totalOfflineBonus {
    if (!_offlineSalesClosed) return 0.0;
    double roomsBonus = _roomsInspected * _avgRoomOfflineBonus;
    double vehiclesBonus = _vehiclesInspected * _avgVehicleOfflineBonus;
    double landsBonus = _landsInspected * _avgLandOfflineBonus;
    return roomsBonus + vehiclesBonus + landsBonus;
  }

  double get _grandTotalEstimatedEarnings =>
      _totalInspectionEarnings + _totalOfflineBonus;

  getUser() async {
    final prefs = await SharedPreferences.getInstance();
    call_api api = call_api();
    final jsonString = prefs.getString('agent');

    if (jsonString != null) {
      Map<String, dynamic> agent = jsonDecode(jsonString);
      if (agent != null) {
        final dData = await api.getAgent(
          agent['agentId'],
          agent['agentAuthorization'],
        );

        if (dData['message'] == 'Agent Retrieved') {
          Map<String, dynamic> busines = dData['data'];
          final usr_str_data = jsonEncode(busines);
          prefs.setString("agent", usr_str_data);
          Get.offAll(() => HomeScreen(agent: busines));
        } else {
          Get.offAll(() => HomeScreen(agent: agent));
        }
        customSnackBar(
          "Hi ${agent['fName']},",
          "Welcome back",
          Palette.success,
        );
      }
    }
  }

  Future<void> _launchWhatsApp(BuildContext context) async {
    final Uri whatsappUri = Uri.parse(
      'https://wa.me/233546343566?text=Hello%20Aflaosi%20Partners%20Support,%20I%20need%20some%20help.',
    );

    try {
      if (await canLaunchUrl(whatsappUri)) {
        await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
      } else {
        throw 'Could not launch WhatsApp';
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Unable to open WhatsApp. Please ensure the app is installed.',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void initState() {
    getUser();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    const Color primaryPurple = Colors.deepPurple;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _launchWhatsApp(context),
        backgroundColor: primaryPurple,
        foregroundColor: Colors.white,
        tooltip: 'Chat on WhatsApp',
        child: const Icon(Icons.chat),
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Container(
            width: size.width > 1200 ? size.width * 0.8 : size.width,
            padding: EdgeInsets.symmetric(
              horizontal: kIsWeb ? 0 : 16,
              vertical: 40,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _buildHeader(context, primaryPurple),
                const SizedBox(height: 50),

                // 📊 PARTNER TIERS
                Wrap(
                  spacing: 24,
                  runSpacing: 24,
                  alignment: WrapAlignment.center,
                  children: [
                    _buildPartnerCard(
                      title: "Direct Sales Onboarding",
                      subtitle: "MERCHANT REFERRAL SYSTEM",
                      description:
                          "Refer businesses selling direct consumer items. Earn a massive 20% recurring commission out of our 6% platform service fee generated on every order.",
                      badgeText: "90 DAYS PER SHOP",
                      badgeColor: Colors.blue,
                      icon: Icons.storefront_rounded,
                      accentColor: primaryPurple,
                    ),
                    _buildPartnerCard(
                      title: "Big-Ticket Asset Pools",
                      subtitle: "OFFLINE ACQUISITIONS",
                      description:
                          "Onboard premium businesses dealing in land, vehicles, or rentals. Secure 30% of our 6% platform fee when deals close offline, in addition to your inspection earnings!",
                      badgeText: "LIFETIME ROYALTY",
                      badgeColor: Colors.green,
                      icon: Icons.stars_rounded,
                      accentColor: const Color(0xFF673AB7),
                    ),
                    _buildPartnerCard(
                      title: "On-Ground Inspection",
                      subtitle: "FIELD ASSURANCE AGENTS",
                      description:
                          "Help buyers verify items physically. Secure successful turnouts and instantly keep 45% of the inspection booking fee paid by the buyer:",
                      badgeText: "45% PAYOUT",
                      badgeColor: Colors.amber,
                      icon: Icons.gpp_good_rounded,
                      accentColor: const Color(0xFF9C27B0),
                      extraContent: Column(
                        children: [
                          const SizedBox(height: 12),
                          _buildAssetBookingRow(
                            Icons.bed_rounded,
                            "Room Rent",
                            "GHS 150",
                            "You get: GHS 67.50",
                          ),
                          const SizedBox(height: 6),
                          _buildAssetBookingRow(
                            Icons.directions_car_rounded,
                            "Vehicle Purchase",
                            "GHS 350",
                            "You get: GHS 157.50",
                          ),
                          const SizedBox(height: 6),
                          _buildAssetBookingRow(
                            Icons.landscape_rounded,
                            "Land Acquisition",
                            "GHS 550",
                            "You get: GHS 247.50",
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 50),
                // 🧮 INTERACTIVE ESTIMATION TOOL
                _buildLiveEarningsCalculator(primaryPurple),
                const SizedBox(height: 50),
                _buildInteractiveCalculator(),

                const SizedBox(height: 50),

                // 🤝 DUAL-INSTRUCTION OFFLINE PROTOCOL
                _buildOfflineDutyProtocol(primaryPurple),

                const SizedBox(height: 50),

                // ⚠️ CRITICAL NOTICE BANNER: EARNING CLARITY
                _buildStrictRuleBanner(primaryPurple),

                const SizedBox(height: 50),

                // 🛠️ HOW IT IS DONE SECTION
                _buildHowItWorksSection(primaryPurple),

                const SizedBox(height: 50),

                // 🔥 BOTTOM CLOSING CTA HUB
                _buildBottomActionHub(context, primaryPurple),

                const SizedBox(height: 40),
                MenuItems(),
                const SizedBox(height: 40),
                const Divider(color: Colors.black12),
                const SizedBox(height: 20),

                // 🏢 FOOTER
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Aflaosi Headquarters',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Torgbui Sedro Avenue,',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.black54,
                            ),
                          ),
                          Text(
                            'Viepe, Volta Region',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: const [
                          Text(
                            'Contact Us',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Email: support@aflaosi.com',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.black54,
                            ),
                          ),
                          Text(
                            'Phone: +233 20 134 6402',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                const Center(
                  child: Text(
                    '© 2026 Aflaosi Partners. All rights reserved.',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, Color themeColor) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: themeColor.withOpacity(0.08),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            "AFLAOSI AGENT NETWORK",
            style: TextStyle(
              color: themeColor,
              fontWeight: FontWeight.bold,
              fontSize: 11,
              letterSpacing: 2,
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          "Turn Connections into Revenue",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F172A),
            letterSpacing: -1,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          "Partner with Aflaosi to build an independent, scalable commission stream.",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: Color(0xFF64748B), height: 1.4),
        ),
        const SizedBox(height: 28),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          alignment: WrapAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () {
                Get.to(() => RegisterScreen());
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: themeColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 18,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 3,
                shadowColor: themeColor.withOpacity(0.3),
              ),
              child: const Text(
                "Become a Partner",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
            OutlinedButton(
              onPressed: () {
                Get.to(() => LoginScreen());
              },
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                  color: themeColor.withOpacity(0.4),
                  width: 1.5,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 18,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                foregroundColor: themeColor,
              ),
              child: const Text(
                "Agent Login",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPartnerCard({
    required String title,
    required String subtitle,
    required String description,
    required String badgeText,
    required MaterialColor badgeColor,
    required IconData icon,
    required Color accentColor,
    Widget? extraContent,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 320,
        constraints: const BoxConstraints(minHeight: 440),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.black.withOpacity(0.06)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: accentColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: accentColor, size: 24),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: badgeColor.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      badgeText,
                      style: TextStyle(
                        color: badgeColor.shade700,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                subtitle,
                style: TextStyle(
                  color: accentColor,
                  fontWeight: FontWeight.w900,
                  fontSize: 10,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                description,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF475569),
                  height: 1.5,
                ),
              ),
              if (extraContent != null) extraContent,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAssetBookingRow(
    IconData icon,
    String assetLabel,
    String buyerFee,
    String agentEarning,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.black.withOpacity(0.03)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: const Color(0xFF9C27B0)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "$assetLabel ($buyerFee)",
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  agentEarning,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  //Direct Earning
  Widget _buildInteractiveCalculator() {
    double deliveryAllowance = _calculatorItemPrice * 0.08;
    double total = deliveryAllowance + _calculatorItemPrice;
    double platformFee = total * 0.06;
    double xtotal = total - platformFee;

    double netPayout = platformFee * 0.2;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 30),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.deepPurple.shade900, Colors.indigo.shade900],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          const Text(
            "Interactive Direct Sale Payout Calculator",
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "Drag the slider to calculate exactly how much you take home on a sale.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Colors.white70),
          ),
          const SizedBox(height: 30),

          // Sliding Controller
          Text(
            "Your Listing Price: GHS ${_calculatorItemPrice.toStringAsFixed(2)}",
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Slider(
            value: _calculatorItemPrice,
            min: 50.0,
            max: 8000.0,
            divisions: 99,
            activeColor: Colors.greenAccent,
            inactiveColor: Colors.white24,
            label: "GHS ${_calculatorItemPrice.toStringAsFixed(0)}",
            onChanged: (double val) {
              setState(() {
                _calculatorItemPrice = val;
              });
            },
          ),
          const SizedBox(height: 20),

          // Math Breakdown
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                _calculatorRow(
                  "Item Subtotal",
                  "GHS ${_calculatorItemPrice.toStringAsFixed(2)}",
                  Colors.white,
                ),
                const Divider(color: Colors.white12),
                _calculatorRow(
                  "Delivery Fee Allowance (+8%)",
                  "+ GHS ${deliveryAllowance.toStringAsFixed(2)}",
                  Colors.greenAccent,
                ),
                const Divider(color: Colors.white12),
                _calculatorRow(
                  "Platform Service Fee (6%)",
                  "- GHS ${platformFee.toStringAsFixed(2)}",
                  Colors.redAccent,
                ),

                const Divider(color: Colors.white12),
                _calculatorRow(
                  "Your Net Payout (20%)",
                  "GHS ${netPayout.toStringAsFixed(2)}",
                  Colors.greenAccent,
                  isBold: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.info_outline, color: Colors.greenAccent, size: 14),
              SizedBox(width: 6),
              Flexible(
                child: Text(
                  "Notice: The 20% payout is directly calculated on the 6% platform fee and paid to your wallet!",
                  style: TextStyle(
                    color: Colors.greenAccent,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _calculatorRow(
    String title,
    String value,
    Color valueColor, {
    bool isBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: isBold ? 15 : 13,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  // 🧮 INTERACTIVE PORTFOLIO ENGINE: Earning Simulator Panel
  Widget _buildLiveEarningsCalculator(Color themeColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: themeColor.withOpacity(0.15),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.calculate_rounded,
                  color: Colors.greenAccent,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Booking and Offline Sale Payout Calculator",
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    "Estimate your custom payout dynamically",
                    style: TextStyle(fontSize: 13, color: Colors.white60),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Divider(color: Colors.white12),
          const SizedBox(height: 16),

          LayoutBuilder(
            builder: (context, constraints) {
              bool isWide = constraints.maxWidth > 700;
              Widget controlsBlock = Column(
                children: [
                  _buildCalculatorCounterRow(
                    "Rooms Inspected",
                    _roomsInspected,
                    (val) {
                      setState(() => _roomsInspected = val);
                    },
                  ),
                  _buildCalculatorCounterRow(
                    "Vehicles Inspected",
                    _vehiclesInspected,
                    (val) {
                      setState(() => _vehiclesInspected = val);
                    },
                  ),
                  _buildCalculatorCounterRow(
                    "Lands Inspected",
                    _landsInspected,
                    (val) {
                      setState(() => _landsInspected = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    title: const Text(
                      "Estimate Offline Buy Bonus Enabled?",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: const Text(
                      "Calculates an extra 30% bonus cut on standard 6% transaction fees closed successfully.",
                      style: TextStyle(color: Colors.white60, fontSize: 11),
                    ),
                    activeColor: Colors.greenAccent,
                    inactiveThumbColor: Colors.grey,
                    contentPadding: EdgeInsets.zero,
                    value: _offlineSalesClosed,
                    onChanged: (bool value) {
                      setState(() {
                        _offlineSalesClosed = value;
                      });
                    },
                  ),
                ],
              );

              Widget displayBlock = Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "MONTHLY COMMISSION OVERVIEW",
                      style: TextStyle(
                        color: Colors.white38,
                        fontSize: 10,
                        letterSpacing: 1,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildEarningLineItem(
                      "Base Inspections Cut (45%)",
                      "GHS ${_totalInspectionEarnings.toStringAsFixed(2)}",
                      Colors.white,
                    ),
                    if (_offlineSalesClosed) ...[
                      const SizedBox(height: 8),
                      _buildEarningLineItem(
                        "Offline Closing Bonus (30%)",
                        "GHS ${_totalOfflineBonus.toStringAsFixed(2)}",
                        Colors.greenAccent,
                      ),
                    ],
                    const SizedBox(height: 16),
                    const Divider(color: Colors.white10),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Estimated Payout",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          "GHS ${_grandTotalEstimatedEarnings.toStringAsFixed(2)}",
                          style: const TextStyle(
                            color: Colors.greenAccent,
                            fontWeight: FontWeight.bold,
                            fontSize: 24,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );

              return isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 6, child: controlsBlock),
                        const SizedBox(width: 32),
                        Expanded(flex: 5, child: displayBlock),
                      ],
                    )
                  : Column(
                      children: [
                        controlsBlock,
                        const SizedBox(height: 24),
                        displayBlock,
                      ],
                    );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCalculatorCounterRow(
    String label,
    int value,
    ValueChanged<int> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          Row(
            children: [
              IconButton(
                onPressed: value > 0 ? () => onChanged(value - 1) : null,
                icon: const Icon(
                  Icons.remove_circle_outline,
                  color: Colors.greenAccent,
                ),
              ),
              Container(
                alignment: Alignment.center,
                width: 36,
                child: Text(
                  "$value",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => onChanged(value + 1),
                icon: const Icon(
                  Icons.add_circle_outline,
                  color: Colors.greenAccent,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEarningLineItem(String label, String value, Color textCol) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        Text(
          value,
          style: TextStyle(
            color: textCol,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  // 🤝 DUAL-INSTRUCTION OFFLINE CLOSING PROTOCOL (Explains their exact job)
  Widget _buildOfflineDutyProtocol(Color themeColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: themeColor.withOpacity(0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: themeColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.handshake_rounded,
                  color: themeColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Closing Offline Purchases: Your Dual Duty",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      "How on-ground agents actively secure their double-cut payout",
                      style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Divider(color: Colors.black12),
          const SizedBox(height: 20),

          LayoutBuilder(
            builder: (context, constraints) {
              bool isWide = constraints.maxWidth > 650;
              Widget column1 = _buildInstructionTimelineCard(
                index: "01",
                title: "Instruct the Buyer (Buyer App)",
                content:
                    "Direct the buyer to select 'Bought Offline' inside their transaction records in the Aflaosi app.",
                icon: Icons.phone_android_rounded,
                themeColor: themeColor,
              );
              Widget column2 = _buildInstructionTimelineCard(
                index: "02",
                title: "Instruct the Seller (Business App)",
                content:
                    "Instruct the vendor or developer to clear the 6% transaction service fee directly within the Aflaosi Business App.",
                icon: Icons.store_rounded,
                themeColor: themeColor,
              );

              return isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: column1),
                        const SizedBox(width: 20),
                        Expanded(child: column2),
                      ],
                    )
                  : Column(
                      children: [column1, const SizedBox(height: 16), column2],
                    );
            },
          ),

          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green.shade200),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  color: Colors.green.shade700,
                  size: 22,
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    "RESULT: You unlock a 30% payout bonus of that 6% platform service fee on top of your 45% booking cut!",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructionTimelineCard({
    required String index,
    required String title,
    required String content,
    required IconData icon,
    required Color themeColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black.withOpacity(0.04)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            alignment: Alignment.center,
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: themeColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              index,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: themeColor,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  content,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF475569),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStrictRuleBanner(Color themeColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.amber.shade300, width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.warning_amber_rounded,
            color: Colors.amber.shade900,
            size: 28,
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "STRICT ACTIVE PARTNERSHIP POLICY",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                    letterSpacing: 0.5,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  "Commissions are exclusively earned from active businesses that you personally register. If you do not actively onboard merchants onto the Aflaosi network, your partner profile will generate zero passive income. Earnings are purely effort-based.",
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHowItWorksSection(Color themeColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Text(
          "How to Start Earning",
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          "Onboard merchants correctly in four simple steps to secure your payout routing.",
          style: TextStyle(fontSize: 15, color: Color(0xFF64748B)),
        ),
        const SizedBox(height: 32),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          alignment: WrapAlignment.center,
          children: [
            _buildStepCard(
              stepNumber: "1",
              title: "Copy Referral Link",
              desc:
                  "Sign into your Partner Portal, open your Store Management tab, and copy your unique business referral link.",
              icon: Icons.copy_rounded,
              themeColor: themeColor,
            ),
            _buildStepCard(
              stepNumber: "2",
              title: "Share with Merchants",
              desc:
                  "Send your invite link to business owners, vehicle suppliers, real estate developers, or rental agencies.",
              icon: Icons.share_rounded,
              themeColor: themeColor,
            ),
            _buildStepCard(
              stepNumber: "3",
              title: "Secure Registration",
              desc:
                  "Ensure the business signs up on Aflaosi using your link or explicitly puts your Agent Code in during registration.",
              icon: Icons.how_to_reg_rounded,
              themeColor: themeColor,
            ),
            _buildStepCard(
              stepNumber: "4",
              title: "Earn Dynamic Payouts",
              desc:
                  "Track their completed sales on your screen. The Aflaosi Engine routes your percentage shares instantly into your wallet.",
              icon: Icons.account_balance_wallet_rounded,
              themeColor: themeColor,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStepCard({
    required String stepNumber,
    required String title,
    required String desc,
    required IconData icon,
    required Color themeColor,
  }) {
    return Container(
      width: 230,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black.withOpacity(0.04)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: themeColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: themeColor, size: 20),
              ),
              Text(
                "STEP $stepNumber",
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: themeColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            desc,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF64748B),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActionHub(BuildContext context, Color themeColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
      decoration: BoxDecoration(
        color: themeColor.withOpacity(0.04),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: themeColor.withOpacity(0.1), width: 1),
      ),
      child: Column(
        children: [
          const Text(
            "Ready to Build Your Merchant Network?",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "Secure your agent panel today. Remember, your income matches your active effort!",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            alignment: WrapAlignment.center,
            children: [
              ElevatedButton(
                onPressed: () {
                  Get.to(() => RegisterScreen());
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: themeColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 18,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                  shadowColor: themeColor.withOpacity(0.2),
                ),
                child: const Text(
                  "Create Partner Account",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
              OutlinedButton(
                onPressed: () {
                  Get.to(() => LoginScreen());
                },
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: themeColor, width: 1.5),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 18,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  foregroundColor: themeColor,
                ),
                child: const Text(
                  "Sign In to Dashboard",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
