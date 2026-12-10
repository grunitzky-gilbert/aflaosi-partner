import 'package:flutter/material.dart';
import 'package:partners/widgets/video_preview_widget.dart';

class AflaosiPartnerPage extends StatefulWidget {
  static const String routeName = '/AflaosiPartnerPage';
  static Route route() {
    return MaterialPageRoute(
      settings: const RouteSettings(name: routeName),
      builder: (_) => const AflaosiPartnerPage(),
    );
  }

  const AflaosiPartnerPage({super.key});

  @override
  State<AflaosiPartnerPage> createState() => _AflaosiPartnerPageState();
}

class _AflaosiPartnerPageState extends State<AflaosiPartnerPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // State variables for the Interactive Estimator
  int _roomInspections = 3;
  int _vehicleInspections = 1;
  int _landInspections = 0;
  double _directSalesVolume = 5000.0; // In GHS
  double _offlineSalesVolume = 25000.0; // In GHS

  // Constants
  final double _roomFee = 150.0;
  final double _vehicleFee = 350.0;
  final double _landFee = 550.0;
  final double _serviceFeePercent = 0.06; // 6%

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // Calculations
  double _getAgentShare(double bookingFee) => bookingFee * 0.45;

  double get _totalRoomEarnings => _roomInspections * _getAgentShare(_roomFee);
  double get _totalVehicleEarnings =>
      _vehicleInspections * _getAgentShare(_vehicleFee);
  double get _totalLandEarnings => _landInspections * _getAgentShare(_landFee);

  // 20% commission on the 6% service fee for direct sales
  double get _totalDirectSalesEarnings =>
      _directSalesVolume * _serviceFeePercent * 0.20;

  // 30% commission on the 6% service fee for offline closed sales
  double get _totalOfflineSalesEarnings =>
      _offlineSalesVolume * _serviceFeePercent * 0.30;

  double get _grandTotalEarnings {
    return _totalRoomEarnings +
        _totalVehicleEarnings +
        _totalLandEarnings +
        _totalDirectSalesEarnings +
        _totalOfflineSalesEarnings;
  }

  @override
  Widget build(BuildContext context) {
    const Color aflaosiPurple = Colors.deepPurple;
    const Color aflaosiGreen = Color(0xFF00E676);

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F12),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              expandedHeight: 200.0,
              floating: false,
              pinned: true,
              iconTheme: const IconThemeData(color: Colors.white),
              backgroundColor: aflaosiPurple,
              flexibleSpace: FlexibleSpaceBar(
                title: const Text(
                  "AFLAOSI PARTNERS",
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                    letterSpacing: 1.5,
                    color: Colors.white,
                  ),
                ),
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF311B92), aflaosiPurple],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.auto_graph_rounded,
                      size: 90,
                      color: Colors.white12,
                    ),
                  ),
                ),
              ),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _SliverAppBarDelegate(
                TabBar(
                  controller: _tabController,
                  labelColor: aflaosiGreen,
                  unselectedLabelColor: Colors.white54,
                  indicatorColor: aflaosiGreen,
                  indicatorWeight: 3.0,
                  dividerColor: Colors.white10,
                  tabs: const [
                    Tab(
                      icon: Icon(Icons.menu_book_rounded),
                      text: "Rules & Protocol",
                    ),
                    Tab(
                      icon: Icon(Icons.calculate_rounded),
                      text: "Earnings Calculator",
                    ),
                  ],
                ),
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildRulesTab(aflaosiPurple, aflaosiGreen),
            _buildCalculatorTab(aflaosiPurple, aflaosiGreen),
            //video
            VideoPreviewWidget(
              url: "https://youtu.be/94xdsrgCetQ?si=Nf-INGmdyfYTg7if",
            ),
          ],
        ),
      ),
    );
  }

  // --- TAB 1: RULES & PROTOCOL ---
  Widget _buildRulesTab(Color primary, Color accent) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDirectSalesCard(primary, accent),
          const SizedBox(height: 32),
          const Text(
            "High-Value Inspections",
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            "Earn an upfront 45% base cut from every physical inspection booking fee",
            style: TextStyle(color: Colors.white54, fontSize: 13),
          ),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            childAspectRatio: 1.15,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            children: [
              _buildAssetGridCard(
                "ROOM RENTAL",
                _roomFee,
                _getAgentShare(_roomFee),
                Icons.bed_rounded,
                Colors.blueAccent,
              ),
              _buildAssetGridCard(
                "VEHICLE PURCHASE",
                _vehicleFee,
                _getAgentShare(_vehicleFee),
                Icons.directions_car_rounded,
                Colors.orangeAccent,
              ),
              _buildAssetGridCard(
                "LAND ACQUISITION",
                _landFee,
                _getAgentShare(_landFee),
                Icons.landscape_rounded,
                Colors.redAccent,
              ),
              _buildBonusGridCard(
                "OFFLINE BONUS",
                "+30%",
                "Of 6% Service Fee",
                "Stacks on Inspection Cut",
                Icons.add_task_rounded,
                accent,
              ),
            ],
          ),
          const SizedBox(height: 32),
          const Text(
            "Closing High-Value Items",
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            "Follow this protocol for high-value assets (Rooms, Vehicles, Land) closed offline",
            style: TextStyle(color: Colors.white54, fontSize: 13),
          ),
          const SizedBox(height: 16),
          _buildOfflineProtocolCard(primary, accent),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  // --- TAB 2: INTERACTIVE CALCULATOR ---
  Widget _buildCalculatorTab(Color primary, Color accent) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Project Display Panel
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [primary.withOpacity(0.2), const Color(0xFF15151A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: accent.withOpacity(0.3), width: 1.5),
            ),
            child: Column(
              children: [
                const Text(
                  "PROJECTED PAYOUT",
                  style: TextStyle(
                    color: Colors.white60,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "GHS ${_grandTotalEarnings.toStringAsFixed(2)}",
                  style: TextStyle(
                    color: accent,
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  "Based on your custom active and passive pipelines",
                  style: TextStyle(color: Colors.white38, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          const Text(
            "1. High-Value Inspection Completed",
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _buildCounterRow(
            "Room Inspections (45% of GHS 150)",
            _roomInspections,
            (val) {
              setState(() => _roomInspections = val);
            },
          ),
          const SizedBox(height: 12),
          _buildCounterRow(
            "Vehicle Inspections (45% of GHS 350)",
            _vehicleInspections,
            (val) {
              setState(() => _vehicleInspections = val);
            },
          ),
          const SizedBox(height: 12),
          _buildCounterRow(
            "Land Inspections (45% of GHS 550)",
            _landInspections,
            (val) {
              setState(() => _landInspections = val);
            },
          ),

          const SizedBox(height: 32),

          const Text(
            "2. Direct Sales Volume (Online)",
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            "Drag to set the transactional volume generated from direct sales.",
            style: TextStyle(color: Colors.white38, fontSize: 11),
          ),
          _buildSliderCard(
            _directSalesVolume,
            50000.0,
            "Total Sales: GHS ${_directSalesVolume.toStringAsFixed(0)}",
            "Passive Payout (20% of 6% Fee): GHS ${_totalDirectSalesEarnings.toStringAsFixed(2)}",
            accent,
            (val) => setState(() => _directSalesVolume = val),
          ),

          const SizedBox(height: 32),

          const Text(
            "3. High-Value Offline Closed Sales Volume",
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            "Drag to set the transactional volume of land, rooms, and vehicles closed offline.",
            style: TextStyle(color: Colors.white38, fontSize: 11),
          ),
          _buildSliderCard(
            _offlineSalesVolume,
            150000.0,
            "Total Closed: GHS ${_offlineSalesVolume.toStringAsFixed(0)}",
            "Active Protocol Bonus (30% of 6% Fee): GHS ${_totalOfflineSalesEarnings.toStringAsFixed(2)}",
            accent,
            (val) => setState(() => _offlineSalesVolume = val),
          ),

          const SizedBox(height: 32),

          // Final Estimate Receipt
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.02),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "EARNINGS BREAKDOWN RECEIPT",
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 16),
                _buildReceiptRow(
                  "Room Inspection Cuts:",
                  "GHS ${_totalRoomEarnings.toStringAsFixed(2)}",
                ),
                const SizedBox(height: 8),
                _buildReceiptRow(
                  "Vehicle Inspection Cuts:",
                  "GHS ${_totalVehicleEarnings.toStringAsFixed(2)}",
                ),
                const SizedBox(height: 8),
                _buildReceiptRow(
                  "Land Inspection Cuts:",
                  "GHS ${_totalLandEarnings.toStringAsFixed(2)}",
                ),
                const SizedBox(height: 8),
                _buildReceiptRow(
                  "Direct Sales Commission (20% of 6%):",
                  "GHS ${_totalDirectSalesEarnings.toStringAsFixed(2)}",
                ),
                const SizedBox(height: 8),
                _buildReceiptRow(
                  "Offline Closed High-Value (30% of 6%):",
                  "GHS ${_totalOfflineSalesEarnings.toStringAsFixed(2)}",
                ),
                const Divider(color: Colors.white10, height: 24),
                _buildReceiptRow(
                  "Grand Estimated Payout:",
                  "GHS ${_grandTotalEarnings.toStringAsFixed(2)}",
                  isTotal: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  // --- CUSTOM COMPONENT BUILDERS ---

  Widget _buildDirectSalesCard(Color primary, Color accent) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.02),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          const Text(
            "DIRECT PLATFORM SALES",
            style: TextStyle(
              color: Colors.white70,
              letterSpacing: 2.0,
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "20%",
            style: TextStyle(
              color: accent,
              fontSize: 64,
              fontWeight: FontWeight.w900,
              height: 1,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: accent.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              "OF THE 6% SERVICE FEE",
              style: TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            "When users purchase regular marketplace products directly online through the platform, you passively earn a 20% commission from our 6% service fee generated from that sale.",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white60, fontSize: 13, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildAssetGridCard(
    String title,
    double buyerFee,
    double agentEarning,
    IconData icon,
    Color accentColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.02),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: accentColor,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(icon, color: accentColor.withOpacity(0.8), size: 16),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Inspection: GHS ${buyerFee.toStringAsFixed(0)}",
                style: const TextStyle(
                  color: Colors.white38,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "GHS",
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 3),
                  Text(
                    agentEarning.toStringAsFixed(2),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      height: 1,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              const Text(
                "Your Share (45%)",
                style: TextStyle(
                  color: Colors.green,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBonusGridCard(
    String title,
    String bonusPercentage,
    String subtitle,
    String stackNotice,
    IconData icon,
    Color accentColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accentColor.withOpacity(0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accentColor.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: accentColor,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              Icon(icon, color: accentColor, size: 16),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                bonusPercentage,
                style: TextStyle(
                  color: accentColor,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  height: 1,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                stackNotice,
                style: TextStyle(
                  color: accentColor.withOpacity(0.8),
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOfflineProtocolCard(Color primary, Color accent) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.02),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: primary.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.handshake_rounded, color: accent, size: 20),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "High-Value Duty Instructions",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      "Secure transactions for rooms, vehicles, and land",
                      style: TextStyle(color: Colors.white54, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.white10, height: 1),
          const SizedBox(height: 16),
          _buildInstructionRow(
            "1",
            "Instruct the Buyer",
            "After physically inspecting the room, vehicle, or land, ensure the buyer opens their Aflaosi Buyer App and flags the listing as 'Bought Offline'.",
          ),
          const SizedBox(height: 12),
          _buildInstructionRow(
            "2",
            "Instruct the Seller",
            "Guide the seller to pay the required 6% service fee within their Aflaosi Business App to close out the transaction.",
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: accent.withOpacity(0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: accent.withOpacity(0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.stars_rounded, color: accent, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      "YOUR COMBINED OFFLINE PAYOUT",
                      style: TextStyle(
                        color: accent,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  "Closing high-value deals offline fully stacks your performance benefits:",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                _buildBenefitStackRow(
                  "45% Inspection Cut",
                  "Guaranteed and earned upfront from the buyer's initial inspection fee.",
                ),
                const SizedBox(height: 8),
                _buildBenefitStackRow(
                  "30% Offline Transaction Bonus",
                  "Earned from the 6% platform service fee paid by the seller upon closing.",
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructionRow(String step, String heading, String body) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 20,
          height: 20,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Colors.white10,
            shape: BoxShape.circle,
          ),
          child: Text(
            step,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                heading,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                body,
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 11,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBenefitStackRow(String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.check_circle_outline_rounded,
          color: Color(0xFF00E676),
          size: 14,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 10,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Estimator Tab Core Widgets

  Widget _buildCounterRow(
    String title,
    int value,
    ValueChanged<int> onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.02),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Row(
            children: [
              IconButton(
                onPressed: value > 0 ? () => onChanged(value - 1) : null,
                icon: const Icon(
                  Icons.remove_circle_outline,
                  color: Colors.white54,
                ),
              ),
              Text(
                "$value",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                onPressed: () => onChanged(value + 1),
                icon: const Icon(
                  Icons.add_circle_outline,
                  color: Color(0xFF00E676),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSliderCard(
    double value,
    double max,
    String label,
    String earningLabel,
    Color themeAccent,
    ValueChanged<double> onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(top: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.02),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                earningLabel,
                style: TextStyle(
                  color: themeAccent,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: themeAccent,
              inactiveTrackColor: Colors.white10,
              thumbColor: themeAccent,
              overlayColor: themeAccent.withOpacity(0.12),
              valueIndicatorColor: themeAccent,
            ),
            child: Slider(
              value: value,
              min: 0.0,
              max: max,
              divisions: 100,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReceiptRow(String item, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          item,
          style: TextStyle(
            color: isTotal ? Colors.white : Colors.white60,
            fontSize: isTotal ? 14 : 12,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: isTotal ? const Color(0xFF00E676) : Colors.white,
            fontSize: isTotal ? 16 : 12,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

// Delegate helper for pinning the persistent TabBar
class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate(this._tabBar);

  final TabBar _tabBar;

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(color: const Color(0xFF0F0F12), child: _tabBar);
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}
