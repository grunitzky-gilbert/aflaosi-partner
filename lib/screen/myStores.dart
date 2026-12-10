import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:partners/service/api_calls.dart';
import 'package:partners/service/handle_dynamic_link.dart';
import 'package:partners/widgets/loading_view.dart';
import 'package:partners/widgets/storeCard.dart';
import 'package:share_plus/share_plus.dart'; // Ensure share_plus is imported

class StoreManagement extends StatefulWidget {
  final Map<String, dynamic> agent;
  StoreManagement({required this.agent});
  @override
  State<StoreManagement> createState() =>
      _StoreManagementState(agent: this.agent);
}

class _StoreManagementState extends State<StoreManagement> {
  final Map<String, dynamic> agent;
  _StoreManagementState({required this.agent});

  List<Map<String, dynamic>> business = [];

  TextEditingController searchBarTec = TextEditingController();
  String _textSearch = "";
  int _currentProductPage = 1;
  final int _productsPerPage = 10;
  bool _isFetchingMoreProducts = false;
  bool _hasMoreProducts = true;
  String product_key = "phone";
  call_api callCenter = new call_api();
  final _scrollController = ScrollController();
  bool _isLoading = true;

   String? _dynamicLink;
  final DynamicLinkHandler _dLink = DynamicLinkHandler();

  @override
  void initState() {
    super.initState();
    _loadInitial();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadInitial() async {
    setState(() => _isLoading = true);
    await loadAllData2();
    setState(() => _isLoading = false);
  }

  Future<void> loadAllData2() async {
    await Future.wait<void>([
      getBusiness(),
    ]);
  }

  Future<void> getBusiness() async {
    Map<String, dynamic> value = await callCenter.getRefBusiness(
      agent['agentId'],
      agent['agentAuthorization'],
    );

    if (value['message'] == 'Businesses Retrieved') {
      List data = value['data'];
      if (data.isNotEmpty) {
        final newItems = data.cast<Map<String, dynamic>>();
        if (mounted) {
          setState(() {
            business.addAll(newItems);
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    return Scaffold(
       backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: Text("MY STORES", style: TextStyle(color: Colors.black)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ),  
      body: _isLoading
          ? LoadingView()
          : Center(
              child: Container(
                width: size.width > 1200 ? size.width * 0.8 : size.width,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    
                    // 🔥 1. THE REDESIGNED DEEP PURPLE REFERRAL BANNER (Always on top)
                    _buildReferralBanner(),
                    
                    const SizedBox(height: 16),

                    // 2. DYNAMIC CONTENT SPLIT
                    Expanded(
                      child: business.isEmpty
                          ? _buildEmptyState()
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                                  child: Text(
                                    "Referred Businesses",
                                    style: TextStyle(
                                      fontSize: 16, 
                                      fontWeight: FontWeight.bold, 
                                      color: Colors.black87
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: GridView.builder(
                                    shrinkWrap: true,
                                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: size.width > 1500
                                          ? 4
                                          : size.width <= 1500 && size.width > 1000
                                              ? 3
                                              : 2,
                                      mainAxisSpacing: 8,
                                      crossAxisSpacing: 8,
                                      mainAxisExtent: size.width > 1500
                                          ? 580
                                          : size.width <= 1500 && size.width > 1000
                                              ? 580
                                              : 480,
                                    ),
                                    itemCount: business.length,
                                    itemBuilder: (context, index) {
                                      return storeCard(
                                        vender: business[index],
                                        agent: agent,
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  // Helper Widget: Beautiful Referral Banner Action Card
  Widget _buildReferralBanner() {
    return InkWell(
      onTap: () async {
        Get.showOverlay(
          asyncFunction: () async {
            // Generates link using agent context state variables
            String? dynamicLink = await _dLink.createBusinessRefer(
              agentCode: agent['agentId'] ?? '',
              title: 'Join Aflaosi Business and Connect with verified buyers across the continent. No upfront fees. No monthly bills. We only make money when you do.',
            );

            if (dynamicLink != null) {
              await Share.share(
                "$dynamicLink",
                subject: "Join Aflaosi Business and Connect with verified buyers across the continent.",
              );
            }
          },
          loadingWidget: const Center(
            child: CircularProgressIndicator(color: Colors.white),
          ),
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.deepPurple, Colors.deepPurple.shade800],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.deepPurple.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.monetization_on_rounded, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      "Onboard Businesses. Earn Revenue.",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _buildCommissionRow(
                    icon: Icons.flash_on_rounded,
                    iconColor: Colors.amber,
                    title: "Direct Sales Platform",
                    badgeText: "90 DAYS",
                    badgeColor: Colors.blue,
                    desc: "Earn 20% commission on our 6% service fee charged on each successful transaction.",
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Divider(height: 1, color: Colors.black12),
                  ),
                  _buildCommissionRow(
                    icon: Icons.stars_rounded,
                    iconColor: Colors.deepPurple.shade400,
                    title: "Big-Ticket Assets (Cars, Land, Rentals)",
                    badgeText: "LIFETIME",
                    badgeColor: Colors.green,
                    desc: "Earn upfront booking fees + 30% commission on our 6% platform fee for offline closings.",
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Container(
                width: double.infinity,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.share_rounded, color: Colors.deepPurple.shade700, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      "REFER A BUSINESS NOW",
                      style: TextStyle(
                        color: Colors.deepPurple.shade700,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCommissionRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String badgeText,
    required MaterialColor badgeColor,
    required String desc,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: iconColor, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black87),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                    decoration: BoxDecoration(color: badgeColor.shade50, borderRadius: BorderRadius.circular(4)),
                    child: Text(badgeText, style: TextStyle(color: badgeColor.shade700, fontSize: 9, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                desc,
                style: const TextStyle(color: Colors.black54, fontSize: 11, height: 1.3),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Helper Widget: Professional Clean Empty State
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.storefront_rounded, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            const Text(
              "No Stores Registered Yet",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            const SizedBox(height: 6),
            Text(
              "You haven't referred any businesses yet. Use the invite banner above to invite your first merchant and start scaling your commissions!",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}