import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:partners/screen/merchant_settings.dart';
import 'package:partners/screen/myStores.dart';
import 'package:partners/screen/walletScreen.dart';
import 'package:partners/service/api_calls.dart';
import 'package:partners/service/handle_dynamic_link.dart';
import '../Widgets/homeCards.dart';
import 'follower_list.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';

class HomeScreen extends StatefulWidget {
  final Map<String, dynamic> agent;
  const HomeScreen({super.key, required this.agent});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Logic Variables
  List<Map<String, dynamic>> transactions = [];
  bool _isLoading = false;
  bool _isFetchingMore = false;
  bool _hasMore = true;
  int _currentPage = 1;
  final int _perPage = 6;

  final call_api callCenter = call_api();
  final ScrollController _scrollController = ScrollController();

  // Date Variables
  DateTime? previousPaymentDate;
  DateTime? nextPaymentDate;
  final DynamicLinkHandler _dLink = DynamicLinkHandler();

  @override
  void initState() {
    super.initState();
    _calculatePaymentDates();
    loadAllData();

    // Listen to parent SingleChildScrollView scroll position for infinite scroll
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        _hasMore &&
        !_isFetchingMore) {
      loadAllData();
    }
  }

  Future<void> loadAllData() async {
    if (_isFetchingMore || !_hasMore) return;
    try {
      await getCommissions();
    } catch (e) {
      debugPrint("Error loading data: $e");
    } finally {
      if (mounted) {
        setState(() => _isFetchingMore = false);
      }
    }
  }

  Future<void> getCommissions() async {
    setState(() => _isFetchingMore = true);

    try {
      Map<String, dynamic> valueNx = await callCenter.getAgentCommission(
        widget.agent['agentId'],
        widget.agent['agentAuthorization'],
        _perPage,
        _currentPage,
      ) as Map<String, dynamic>;

      if (valueNx['message'] == "Retrieved") {
        List<Map<String, dynamic>> newItems =
            List<Map<String, dynamic>>.from(valueNx['data'] ?? []);

        setState(() {
          transactions.addAll(newItems);
          int totalPages = valueNx['pagination']?['totalPages'] ?? 1;
          if (totalPages <= _currentPage || newItems.isEmpty) {
            _hasMore = false;
          } else {
            _currentPage++;
          }
        });
      }
    } catch (e) {
      debugPrint("Error fetching commissions: $e");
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

  void _calculatePaymentDates() {
    DateTime now = DateTime.now();
    if (now.day == 1) {
      previousPaymentDate = DateTime(now.year, now.month - 1, 1);
    } else {
      previousPaymentDate = DateTime(now.year, now.month, 1);
    }
    nextPaymentDate = DateTime(now.year, now.month + 1, 1);
  }

  String _formatDate(DateTime date) {
    const months = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return "${date.day} ${months[date.month]} ${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    return Scaffold(
     
         backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: Text("DASHBOARD", style: TextStyle(color: Colors.black)),
     
      ),  
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.deepPurple),
            )
          : SingleChildScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: kIsWeb ? size.width * 0.1 : 15,
                  vertical: 10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HomeWidget(
                      textL: (widget.agent['agentWallet'] ?? '0.00').toString(),
                      iconData: const Icon(
                        Icons.account_balance_wallet,
                        color: Colors.white,
                      ),
                      previousDate: previousPaymentDate != null
                          ? _formatDate(previousPaymentDate!)
                          : '',
                      nextDate: nextPaymentDate != null
                          ? _formatDate(nextPaymentDate!)
                          : '',
                    ),
                    const SizedBox(height: 25),
                    
                    // Banner to instruct agents to refer a business
                    InkWell(
                      onTap: () async {
                        Get.showOverlay(
                          asyncFunction: () async {
                            String? dynamicLink =
                                await _dLink.createBusinessRefer(
                              agentCode: widget.agent['agentId'] ?? '',
                              title:
                                  'Join Aflaosi Business and Connect with verified buyers across the continent. No upfront fees. No monthly bills. We only make money when you do.',
                            );

                            if (dynamicLink != null) {
                              await Share.share(
                                dynamicLink,
                                subject:
                                    "Join Aflaosi Business and Connect with verified buyers across the continent.",
                              );
                            }
                          },
                          loadingWidget: const Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.deepPurple,
                              Colors.deepPurple.shade800,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.deepPurple.withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                20,
                                20,
                                20,
                                12,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.15),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.business_center_rounded,
                                      color: Colors.white,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: const [
                                        Text(
                                          "Onboard Businesses. Earn Revenue.",
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 0.3,
                                          ),
                                        ),
                                        SizedBox(height: 2),
                                        Text(
                                          "Invite businesses to Aflaosi and secure your commissions.",
                                          style: TextStyle(
                                            color: Colors.white70,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            Container(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Icon(
                                        Icons.flash_on_rounded,
                                        color: Colors.amber,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                const Text(
                                                  "Direct Sales Platform",
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 13,
                                                    color: Colors.black87,
                                                  ),
                                                ),
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 6,
                                                        vertical: 2,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: Colors.blue.shade50,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          4,
                                                        ),
                                                  ),
                                                  child: Text(
                                                    "90 DAYS",
                                                    style: TextStyle(
                                                      color:
                                                          Colors.blue.shade700,
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            const Text(
                                              "Earn 20% commission on our 6% service fee charged on each successful transaction.",
                                              style: TextStyle(
                                                color: Colors.black54,
                                                fontSize: 12,
                                                height: 1.3,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 12),
                                    child: Divider(
                                      height: 1,
                                      color: Colors.black12,
                                    ),
                                  ),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        Icons.stars_rounded,
                                        color: Colors.deepPurple.shade400,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                const Text(
                                                  "Big-Ticket Assets (Cars, Land, Rentals)",
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 13,
                                                    color: Colors.black87,
                                                  ),
                                                ),
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 6,
                                                        vertical: 2,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: Colors.green.shade50,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          4,
                                                        ),
                                                  ),
                                                  child: Text(
                                                    "LIFETIME",
                                                    style: TextStyle(
                                                      color:
                                                          Colors.green.shade700,
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            const Text(
                                              "Earn upfront booking fees + 30% commission on our 6% platform fee for offline closings.",
                                              style: TextStyle(
                                                color: Colors.black54,
                                                fontSize: 12,
                                                height: 1.3,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Container(
                                width: double.infinity,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.share_rounded,
                                      color: Colors.deepPurple.shade700,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      "REFER A BUSINESS NOW",
                                      style: TextStyle(
                                        color: Colors.deepPurple.shade700,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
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
                    ),
                    const SizedBox(height: 25),
                    const Text(
                      "TRANSACTIONS",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const Divider(thickness: 1),

                    // LISTVIEW FIX: Removed Expanded, added shrinkWrap & NeverScrollableScrollPhysics
                    transactions.isEmpty && !_isFetchingMore
                        ? _buildEmptyState()
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount:
                                transactions.length + (_hasMore ? 1 : 0),
                            itemBuilder: (context, index) {
                              if (index == transactions.length) {
                                return const Padding(
                                  padding: EdgeInsets.all(16.0),
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: Colors.deepPurple,
                                    ),
                                  ),
                                );
                              }

                              final tx = transactions[index];
                              final String txType =
                                  tx['product_sold']?.toString() ?? '';
                              final String txTypeLower = txType.toLowerCase();
                              final bool isCredit = txTypeLower == "order" ||
                                  txTypeLower == "booking";
                              final String status =
                                  tx['status']?.toString() ?? 'pending';

                              return MouseRegion(
                                cursor: SystemMouseCursors.click,
                                child: Container(
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isCredit
                                        ? Colors.green.shade50
                                        : Colors.red.shade50,
                                    borderRadius: BorderRadius.circular(14),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.grey.withOpacity(0.15),
                                        blurRadius: 6,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 4,
                                    ),
                                    leading: CircleAvatar(
                                      backgroundColor: isCredit
                                          ? Colors.green.shade100
                                          : Colors.red.shade100,
                                      child: Icon(
                                        isCredit
                                            ? Icons.arrow_upward
                                            : Icons.arrow_downward,
                                        color: isCredit
                                            ? Colors.green.shade800
                                            : Colors.red.shade800,
                                      ),
                                    ),
                                    title: Text(
                                      txType.toUpperCase(),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                    subtitle: Text(
                                      status.toUpperCase(),
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: status.toLowerCase() == 'paid'
                                            ? Colors.green.shade700
                                            : Colors.grey.shade600,
                                      ),
                                    ),
                                    trailing: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          "GHS${tx['commission']}",
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                            color: isCredit
                                                ? Colors.green.shade700
                                                : Colors.red.shade700,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          DateFormat('MMM dd, yyyy').format(
                                            DateTime.parse(
                                              tx['date'].toString(),
                                            ),
                                          ),
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey.shade600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.deepPurple,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white70,
        type: BottomNavigationBarType.fixed,
        currentIndex: 0,
        onTap: (index) {
          if (index == 1) Get.to(() => StoreManagement(agent: widget.agent));
          if (index == 2) Get.to(() => walletScreen(agent: widget.agent));
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "HOME"),
          BottomNavigationBarItem(icon: Icon(Icons.store), label: "STORES"),
          BottomNavigationBarItem(icon: Icon(Icons.wallet), label: "WALLET"),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _launchWhatsApp(context),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        tooltip: 'Chat with customer support on WhatsApp',
        child: const Icon(Icons.chat),
      ),
      drawer: _buildDrawer(),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: Colors.deepPurple),
            accountName: Text(
              widget.agent['fName'] ?? 'Aflaosi Partner',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            accountEmail: Text(
              "Agent Code: ${widget.agent['agentId'] ?? 'N/A'}",
            ),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              backgroundImage: widget.agent['agentPicture'] != null
                  ? MemoryImage(
                      callCenter.convertBufferToUint8List(
                        widget.agent['agentPicture'],
                      ),
                    )
                  : null,
              child: widget.agent['agentPicture'] == null
                  ? const Icon(
                      Icons.person,
                      color: Color(0xFF673AB7),
                    )
                  : null,
            ),
          ),
          _drawerItem(
            Icons.book,
            "Bookings",
            () => Get.to(() => followers(agent: widget.agent)),
          ),
          _drawerItem(
            Icons.store,
            "Stores",
            () => Get.to(() => StoreManagement(agent: widget.agent)),
          ),
          _drawerItem(
            Icons.wallet,
            "Wallet",
            () => Get.to(() => walletScreen(agent: widget.agent)),
          ),
          const Spacer(),
          const Divider(),
          _drawerItem(
            Icons.settings,
            "Settings",
            () => Get.to(() => ProfileSettingsScreen(agent: widget.agent)),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.deepPurple),
      title: Text(title, style: const TextStyle(fontSize: 14)),
      onTap: onTap,
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            Icon(Icons.history, size: 50, color: Colors.grey[400]),
            const SizedBox(height: 10),
            const Text(
              "No transactions recorded yet.",
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}