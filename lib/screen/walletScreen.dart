import 'package:partners/screen/home.dart';
import 'package:partners/service/api_calls.dart';
import 'package:partners/widgets/transaction_item.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../Widgets/custom_snackbar.dart';
import '../theme/palette.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// import '../Widgets/loading_view.dart';

class walletScreen extends StatefulWidget {
  final Map<String, dynamic> agent;
  walletScreen({required this.agent});

  @override
  State<walletScreen> createState() => walletScreenState(agent: this.agent);
}

class walletScreenState extends State<walletScreen> {
  Map<String, dynamic> agent;
  walletScreenState({required this.agent});

  TextEditingController codeController = new TextEditingController();
  call_api callCenter = new call_api();
  List<Map<String, dynamic>> transactions = [];
  // initial loading handled by fetch flags
  int _currentProductPage = 1;
  int _productsPerPage = 6;
  bool _isFetchingMoreProducts = false;
  bool _hasMoreProducts = true;
  final _scrollController = ScrollController();

  DateTime? previousPaymentDate;
  DateTime? nextPaymentDate;

  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'en_US',
    symbol: 'GHS',
  );

  String _formatCurrency(dynamic value) {
    if (value == null) return _currencyFormat.format(0);
    if (value is num) return _currencyFormat.format(value);
    final parsed = num.tryParse(value.toString());
    return _currencyFormat.format(parsed ?? 0);
  }

  @override
  void initState() {
    super.initState();
    setDate();
    loadAllData();
  }

  setDate() {
    DateTime now = DateTime.now();
    // If today is before the 1st, previous payment is the 1st of last month
    if (now.day == 1) {
      // assign directly - avoid calling setState in initState
      previousPaymentDate = DateTime(now.year, now.month - 1, 1);
      nextPaymentDate = DateTime(now.year, now.month + 1, 1);
    } else {
      // today is after the 1st, so last payment was this month’s 1st
      previousPaymentDate = DateTime(now.year, now.month, 1);
      nextPaymentDate = DateTime(now.year, now.month + 1, 1);
    }
    if (mounted) setState(() {});
  }

  requestAgentWithdrawal(String agentCode, double amount) async {
    final Uri url = Uri.parse('https://aflaosi.com/api/agent/withdrawal');
    print('requesting withdrawal');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'authorization': "Bearer ${agent['agentAuthorization']}",
        },
        body: jsonEncode({
          'agent_code': agentCode,
          'amount': amount.toString(),
        }),
      );

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString('agent');
      if (jsonString != null) {
        Map<String, dynamic> agentw = jsonDecode(jsonString);
        if (responseData['success'] == true && agent != null) {
          agentw['agentWallet'] = 0.0;
          final usr_str_data = jsonEncode(agentw);
          prefs.setString("agent", usr_str_data);
          customSnackBar(
            "Response",
            responseData['message'],
            responseData['success'] == true ? Palette.success : Palette.error,
          );
          Get.offAll(() => HomeScreen(agent: agentw));
        } else {
          customSnackBar(
            "Response",
            responseData['message'],
            responseData['success'] == true ? Palette.success : Palette.error,
          );
        }
      }
    } catch (error) {
      customSnackBar(
        "Response",
        'Network connection failed: ${error.toString()}',
        Palette.error,
      );
    }
  }

  // Format dates nicely (e.g., "1 Nov 2025")
  String formatDate(DateTime date) {
    return "${date.day} ${_monthName(date.month)} ${date.year}";
  }

  String _monthName(int month) {
    const months = [
      '', // padding for 1-based index
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return months[month];
  }

  Future<void> loadAllData() async {
    if (_isFetchingMoreProducts || !_hasMoreProducts) return;
    setState(() => _isFetchingMoreProducts = true);
    try {
      await Future.wait<void>([getCommissions()]);
      // Only called AFTER all data is loaded
      setState(() {
        _currentProductPage++;
        _isFetchingMoreProducts = false;
      });
    } catch (e) {
      print("Error loading data: $e");
    } finally {
      setState(() => _isFetchingMoreProducts = false);
    }
  }

  //calculate pending transaction
  double calculatePendingTransaction(List<Map<String, dynamic>> trans) {
    return trans
        .where((tx) => tx['status'].toString().toLowerCase() == 'pending')
        .fold(0.0, (sum, tx) => sum + tx['commission']);
  }

  //calculate paid transaction
  double calculatePaidTransaction(List<Map<String, dynamic>> trans) {
    return trans
        .where((tx) => tx['status'].toString().toLowerCase() == 'paid')
        .fold(0.0, (sum, tx) => sum + tx['commission']);
  }

  //getAgentCommission
  getCommissions() async {
    Map<String, dynamic> valueNx =
        await callCenter.getAgentCommission(
              agent['agentId'],
              agent['agentAuthorization'],
              _productsPerPage,
              _currentProductPage,
            )
            as Map<String, dynamic>;
    if (valueNx['message'] == "Retrieved") {
      setState(() {
        transactions.addAll(
          List<Map<String, dynamic>>.from(valueNx['data'] ?? []),
        );
        if (valueNx['pagination']['totalPages'] <= _currentProductPage)
          _hasMoreProducts = false;
      });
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
        title: Text("WALLET", style: TextStyle(color: Colors.black)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ), 
      body: Padding(
        padding: EdgeInsets.only(
          left: size.width > 1200 ? size.width * 0.2 : 0,
          right: size.width > 1200 ? size.width * 0.2 : 0,
        ),
        child: Column(
          children: [
            // Top summary cards
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: Card(
                    elevation: 6,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.account_balance_wallet,
                                color: Colors.deepPurple,
                                size: 28,
                              ),
                              SizedBox(width: 12),
                              Text(
                                'Wallet',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12),
                          Text(
                            'Available balance',
                            style: TextStyle(color: Colors.grey[700]),
                          ),
                          SizedBox(height: 6),
                          Text(
                            _formatCurrency(agent['agentWallet']),
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.deepPurple,
                            ),
                          ),
                          SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Next payout',
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 12,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    nextPaymentDate != null ? " " : '-',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  if (widget.agent['agentWallet'] >= 50) {
                                    requestAgentWithdrawal(
                                      widget.agent['agentId'],
                                      widget.agent['agentWallet'],
                                    );
                                  } else {
                                    customSnackBar(
                                      "Error",
                                      "Your balance is less than GHS50. Minimum withdrawal is GHS0",
                                      Palette.error,
                                    );
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.deepPurple,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: Text(
                                  'Withdraw',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  flex: 1,
                  child: Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Summary',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Earnings'),
                              Text(
                                _formatCurrency(agent['agentWallet']),
                                style: TextStyle(
                                  fontSize: 10,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Pending'),
                              Text(
                                _formatCurrency(
                                  calculatePendingTransaction(
                                    transactions ?? [],
                                  ),
                                ),
                                style: TextStyle(
                                  fontSize: 10,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Paid'),
                              Text(
                                _formatCurrency(
                                  calculatePaidTransaction(transactions ?? []),
                                ),
                                style: TextStyle(
                                  fontSize: 10,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Text(
              "TRANSACTIONS",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const Divider(thickness: 1),

            Expanded(
              child: NotificationListener<ScrollNotification>(
                onNotification: (scrollInfo) {
                  if (scrollInfo.metrics.pixels ==
                          scrollInfo.metrics.maxScrollExtent &&
                      _hasMoreProducts) {
                    loadAllData();
                  }
                  return false;
                },
                child: ListView.builder(
                  controller: _scrollController,
                  itemCount: transactions.length,
                  itemBuilder: (context, index) {
                    if (index == transactions.length) {
                      return Center(child: CircularProgressIndicator());
                    }
                    final tx = transactions[index];
                    // 1. Extract state values early to maximize readability
                    final String txType = tx['product_sold']?.toString() ?? '';
                    final bool isCredit =
                        txType.toLowerCase() == "order" ||
                        txType.toLowerCase() == "booking" ||
                        txType.toLowerCase() == "order";
                    final String status = tx['status']?.toString() ?? 'pending';

                    return MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 6),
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
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisAlignment: MainAxisAlignment.center,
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
                                DateFormat(
                                  'MMM dd, yyyy',
                                ).format(DateTime.parse(tx['date'].toString())),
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
              ),
            ),
            if (_isFetchingMoreProducts)
              const Padding(
                padding: EdgeInsets.all(8.0),
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateAndType() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(
          "ITEM SOLD",
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          "COMMISSION GHS ",
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          "STATUS",
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          "DATE",
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
