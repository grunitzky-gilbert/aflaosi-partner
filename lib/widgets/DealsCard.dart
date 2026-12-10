import 'dart:convert';

import 'package:partners/screen/home.dart';
import 'package:partners/service/api_calls.dart';
import 'package:partners/service/handle_dynamic_link.dart';
import 'package:partners/theme/palette.dart';
import 'package:partners/widgets/cartAnnes.dart';
import 'package:partners/widgets/custom_snackbar.dart';
import 'package:partners/widgets/images_widget.dart';
import 'package:flutter/material.dart';
import 'dart:typed_data' as ty;

import 'package:get/get.dart';

class dealCard extends StatefulWidget {
  final Map<String, dynamic> agent;
  final Map<String, dynamic> dealStream;
  final bool check;
  dealCard({
    required this.dealStream,
    required this.check,
    required this.agent,
  });
  @override
  State<dealCard> createState() => _dealCardState(
    dealStream: this.dealStream,
    check: this.check,
    agent: this.agent,
  );
}

class _dealCardState extends State<dealCard> {
  final Map<String, dynamic> agent;
  final Map<String, dynamic> dealStream;
  final bool check;

  _dealCardState({
    required this.dealStream,
    required this.check,
    required this.agent,
  });
  bool _isLoading = true;
  List<Map<String, dynamic>> _stores = [];
  String? _dynamicLink;
  final DynamicLinkHandler _dLink = DynamicLinkHandler();
  // var business= _stores.where((element) => element['merchant_uid']==dealStream['merchant_uid']).first;

  @override
  void initState() {
    super.initState();
    _fetchStoreData(dealStream['merchant_uid'], agent['agentAuthorization']);
  }

  Map<String, dynamic> busines = {};
  Future<void> _fetchStoreData(
    String merchant_uid,
    String agentAuthorization,
  ) async {
    call_api callCenter = call_api();
    try {
      var response = await callCenter.getBusinessC(
        merchant_uid,
        agentAuthorization,
      );
      if (response != null && response['data'] != null) {
        setState(() {
          busines = Map<String, dynamic>.from(response['data'][0]);
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      print("Error: $e");
    }
  }

  List<ty.Uint8List> getImages(Map<String, dynamic> data) {
    List<ty.Uint8List> returnImage = [
      base64Decode(data['produc_front_images']),
      base64Decode(data['produc_back_images']),
      base64Decode(data['produc_side_images']),
    ];
    return returnImage;
  }

  Widget moreInfo(Map<String, dynamic> business) {
    //print(dealStream);
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Business Header Section
          Container(
            padding: EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.deepPurple.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Colors.deepPurple.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            business['business_name'] ?? 'Business',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.deepPurple,
                            ),
                          ),
                          SizedBox(height: 6),
                          _buildInfoRow(
                            Icons.person,
                            'Contact',
                            business['business_phone_number'] ?? 'N/A',
                          ),
                          SizedBox(height: 4),
                          _buildInfoRow(
                            Icons.email,
                            'Email',
                            business['merchant_email'] ?? 'N/A',
                          ),
                          SizedBox(height: 4),
                          _buildInfoRow(
                            Icons.location_on,
                            'Country',
                            business['business_country'] ?? 'N/A',
                          ),
                          SizedBox(height: 4),
                          _buildInfoRow(
                            Icons.location_on,
                            'City',
                            business['business_city'] ?? 'N/A',
                          ),
                        ],
                      ),
                    ),
                    // Category Badge
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.deepPurple,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        business['businessCate'] ?? 'Category',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                _buildInfoRow(
                  Icons.verified,
                  'Registered',
                  business['registered'] ?? 'Pending',
                ),
                SizedBox(height: 4),
                _buildInfoRow(
                  Icons.calendar_today,
                  'Joined',
                  business['date'] != null ? business['date'] : 'N/A',
                ),
              ],
            ),
          ),
          SizedBox(height: 16),
          // Program Description
          _buildSectionHeader('About This Program'),
          SizedBox(height: 8),
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[200]!, width: 1),
            ),
            child: Text(
              "Join the ${business['business_name'] ?? 'our'} affiliate program and start earning revenue. This company specializes in ${business['businessCate']} and is expanding services to new locations. Affiliates enjoy competitive commissions and dedicated support.",
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[800],
                height: 1.5,
              ),
            ),
          ),
          SizedBox(height: 16),
          // Key Instructions
          _buildSectionHeader('How It Works'),
          SizedBox(height: 8),
          _buildInstructionItem(
            '1',
            'Get Your Link',
            'Receive a unique tracking link with your affiliate code.',
            Colors.blue,
          ),
          SizedBox(height: 10),
          _buildInstructionItem(
            '2',
            'Share & Promote',
            'Promote the link through your channels to interested buyers.',
            Colors.green,
          ),
          SizedBox(height: 10),
          _buildInstructionItem(
            '3',
            'Earn Commission',
            'Receive commission for every verified sale through your link.',
            Colors.orange,
          ),
          SizedBox(height: 16),
          // Important Notes
          _buildSectionHeader('Important Notes'),
          SizedBox(height: 8),
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Colors.amber.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.info, size: 16, color: Colors.amber[700]),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Tracking Code Required',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.amber[800],
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 6),
                Text(
                  'All referral traffic must include your unique tracking code. Orders without the code will not generate commission.',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.amber[800],
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 12),
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Colors.green.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      size: 16,
                      color: Colors.green[700],
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Dashboard Access',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.green[800],
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 6),
                Text(
                  'Access your dashboard anytime to pull links with updated parameters and track real-time performance metrics.',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.green[800],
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

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.deepPurple),
        SizedBox(width: 6),
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: Colors.grey[700],
          ),
        ),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: Colors.deepPurple,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildInstructionItem(
    String number,
    String title,
    String description,
    Color color,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2),
          ),
          child: Center(
            child: Text(
              number,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: 2),
              Text(
                description,
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey[700],
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget commissionStructure() {
    final totalCommission =
        dealStream['total_quantity_to_be_sold'] *
        dealStream['commissionPerUnit'];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Deal Overview Header
          Container(
            padding: EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue.withOpacity(0.2), width: 1),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDetailRow(
                        Icons.category,
                        'Deal Type',
                        dealStream['advertisementType'] ?? 'Standard',
                        Colors.blue,
                      ),
                      SizedBox(height: 8),
                      _buildDetailRow(
                        Icons.shopping_bag,
                        'Item Name',
                        dealStream['itemName'] ?? 'Product',
                        Colors.blue,
                      ),
                      SizedBox(height: 8),
                      _buildDetailRow(
                        Icons.price_check,
                        'Unit Price',
                        'GHS${dealStream['pricePerUnit'] ?? '0'}',
                        Colors.blue,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16),
          // Commission Breakdown
          _buildSectionHeader('Commission Breakdown'),
          SizedBox(height: 10),
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Colors.green.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Column(
              children: [
                _buildCommissionRow(
                  'Commission per Unit',
                  'GHS${dealStream['commissionPerUnit'] ?? '0'}',
                  Colors.green,
                  isBold: false,
                ),
                Divider(height: 12, color: Colors.green[200]),
                _buildCommissionRow(
                  'Total Units Available',
                  '${dealStream['total_quantity_to_be_sold'] ?? '0'}',
                  Colors.green,
                  isBold: false,
                ),
                Divider(height: 12, color: Colors.green[200]),
                _buildCommissionRow(
                  'Total Commission Pool',
                  'GHS${totalCommission.toStringAsFixed(2)}',
                  Colors.green,
                  isBold: true,
                  isHighlight: true,
                ),
              ],
            ),
          ),
          SizedBox(height: 16),
          // How Earnings Work
          _buildSectionHeader('How You Earn'),
          SizedBox(height: 10),
          _buildEarningStep(
            '1',
            'Refer via Your Link',
            'Share your unique tracking link with potential buyers.',
            Colors.purple,
          ),
          SizedBox(height: 12),
          _buildEarningStep(
            '2',
            'Buyer Completes Purchase',
            'When a buyer purchases using your link, it\'s recorded with your code.',
            Colors.indigo,
          ),
          SizedBox(height: 12),
          _buildEarningStep(
            '3',
            'Commission Credited',
            'Commission is instantly calculated and added to your wallet.',
            Colors.blue,
          ),
          SizedBox(height: 16),
          // Program Details
          _buildSectionHeader('Program Details'),
          SizedBox(height: 10),
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[200]!, width: 1),
            ),
            child: Text(
              'Commission is awarded only for verified sales made through your unique referral link. The total commission pool for this deal is distributed among all available units. Each successful referral earns you the designated commission per unit.',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[800],
                height: 1.5,
              ),
            ),
          ),
          SizedBox(height: 16),
          // Important Requirements
          _buildSectionHeader('Requirements'),
          SizedBox(height: 10),
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Colors.orange.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.warning_rounded,
                      size: 16,
                      color: Colors.orange[700],
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Valid Tracking Code Required',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange[800],
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Text(
                  '✓ All referral links must include your unique tracking code\n✓ Code is auto-appended to links from your dashboard\n✓ Sales without valid codes will not earn commission\n✓ Check parameters before sharing links',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.orange[800],
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    IconData icon,
    String label,
    String value,
    Color color,
  ) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Colors.grey[700],
          ),
        ),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCommissionRow(
    String label,
    String value,
    Color color, {
    bool isBold = false,
    bool isHighlight = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isHighlight ? 12 : 11,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: Colors.grey[700],
          ),
        ),
        Container(
          padding: isHighlight
              ? EdgeInsets.symmetric(horizontal: 8, vertical: 4)
              : null,
          decoration: isHighlight
              ? BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(4),
                )
              : null,
          child: Text(
            value,
            style: TextStyle(
              fontSize: isHighlight ? 13 : 11,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              color: isHighlight ? color : Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEarningStep(
    String number,
    String title,
    String description,
    Color color,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2),
          ),
          child: Center(
            child: Text(
              number,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey[700],
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _showQuantityDialog(BuildContext context) async {
    int currentTab = 0;
    bool dialogLoading = false;

    if (_isLoading) {
      await _fetchStoreData(
        dealStream['merchant_uid'],
        agent['agentAuthorization'],
      );
    }

    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              icon: GestureDetector(
                onTap: dialogLoading ? null : () => Get.back(),
                child: Icon(
                  Icons.cancel_outlined,
                  color: dialogLoading ? Colors.grey : Colors.black,
                ),
              ),
              content: SizedBox(
                height: 600,
                child: dialogLoading
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(color: Colors.deepPurple),
                            SizedBox(height: 16),
                            Text(
                              "Joining Deal...",
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    : Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildTabItem(
                                "More Info",
                                currentTab == 0,
                                () => setDialogState(() => currentTab = 0),
                              ),
                              _buildTabItem(
                                "Commission Structure",
                                currentTab == 1,
                                () => setDialogState(() => currentTab = 1),
                              ),
                            ],
                          ),
                          Expanded(
                            child: currentTab == 0
                                ? moreInfo(busines)
                                : commissionStructure(),
                          ),
                          if (!check)
                            CartButtonAnn(
                              title: 'JOIN',
                              press: () async {
                                setDialogState(() => dialogLoading = true);

                                call_api callCenter = call_api();

                                var value = await callCenter.addParner(
                                  dealStream['itemName'],
                                  dealStream['product_code'],
                                  agent['agentId'],
                                  dealStream['merchant_uid'],
                                  agent['agentAuthorization'],
                                  busines['business_name'],
                                );

                                if (value["message"] == "added") {
                                  await callCenter.addStat(
                                    dealStream['itemName'],
                                    dealStream['product_code'],
                                    agent['agentId'],
                                    dealStream['merchant_uid'],
                                    0,
                                    0,
                                    0,
                                    DateTime.now(),
                                    0.0,
                                    agent['agentAuthorization'],
                                  );
                                  String titleName =
                                      dealStream['itemName'] ??
                                      dealStream['productName'] ??
                                      'Product';
                                  String price =
                                      dealStream['product_price']?.toString() ??
                                      '0';
                                  _dynamicLink = await _dLink.createProductLink2(
                                    product_code:
                                        '${dealStream['product_code'] ?? ''}',
                                    agentCode: widget.agent['agentId'] ?? '',
                                    title: '$titleName GHS$price',
                                    merchant_uid:
                                        dealStream['merchant_uid'] ??
                                        dealStream['merchantUid'] ??
                                        '',
                                  );

                                  await callCenter.sendPartnertNotification(
                                    agent['agentEmail'] ?? '',
                                    agent['fName'] ?? 'Agent',
                                    dealStream['advertisementType'] ?? '',
                                    "GHS ${dealStream['commissionPerUnit']}" ??
                                        '',
                                    "GHS ${dealStream['total_quantity_to_be_sold'] * dealStream['commissionPerUnit']}" ??
                                        '',
                                    "${dealStream['total_quantity_to_be_sold']}" ??
                                        '',
                                    "${_dynamicLink}" ?? '',
                                    agent['agentAuthorization'] ?? '',
                                  );
                                  setDialogState(() => dialogLoading = false);

                                  customSnackBar(
                                    "Congratulation!!",
                                    "You have successfully subscribed to this deal",
                                    Palette.success,
                                  );

                                  Get.offAll(() => HomeScreen(agent: agent));
                                } else {
                                  setDialogState(() => dialogLoading = false);

                                  customSnackBar(
                                    "Error!",
                                    value["message"],
                                    Palette.error,
                                  );
                                }
                              },
                            ),
                        ],
                      ),
              ),
            );
          },
        );
      },
    );
  } // Helper to keep the Tab UI clean

  Widget _buildTabItem(String text, bool isActive, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isActive ? Colors.deepPurple : Colors.grey,
            ),
          ),
          SizedBox(height: 4),
          AnimatedContainer(
            duration: Duration(milliseconds: 250),
            height: 2,
            width: 80,
            color: isActive ? Colors.deepPurple : Colors.transparent,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalCommission =
        dealStream['commissionPerUnit'] *
        dealStream['total_quantity_to_be_sold'];

    return dealStream.isEmpty
        ? Center(
            child: Text(
              "No Deal Found!",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.15),
                      spreadRadius: 1,
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Product Image
                        Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(12),
                              ),
                              child: ImageAnimation(
                                imageUrls: [
                                  base64Decode(
                                    dealStream['produc_front_images'],
                                  ),
                                  base64Decode(
                                    dealStream['produc_back_images'],
                                  ),
                                  base64Decode(
                                    dealStream['produc_side_images'],
                                  ),
                                ],
                              ),
                            ),

                            // Status Badge
                            Positioned(
                              top: 8,
                              right: 8,
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: check
                                      ? Colors.green
                                      : Colors.deepPurple,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.2),
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                                child: Text(
                                  check ? "PARTNER" : "AVAILABLE",
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        // Content Section
                        Padding(
                          padding: EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Product Name
                              Text(
                                dealStream['itemName'] ?? 'Product',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                  height: 1.3,
                                ),
                              ),
                              SizedBox(height: 10),
                              // Key Metrics Grid
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  _buildMetricColumn(
                                    'Price',
                                    'GHS${dealStream['pricePerUnit'] ?? '0'}',
                                    Colors.blue,
                                  ),
                                  _buildMetricColumn(
                                    'Commission',
                                    'GHS${totalCommission.toStringAsFixed(0)}',
                                    Colors.green,
                                  ),
                                  _buildMetricColumn(
                                    'Qty',
                                    '${dealStream['total_quantity_to_be_sold'] ?? '0'}',
                                    Colors.orange,
                                  ),
                                ],
                              ),
                              SizedBox(height: 12),
                              // CTA Button
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: check
                                      ? null
                                      : () async {
                                          await _showQuantityDialog(context);
                                        },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: check
                                        ? Colors.grey[400]
                                        : Colors.deepPurple,
                                    disabledBackgroundColor: Colors.grey[400],
                                    padding: EdgeInsets.symmetric(vertical: 11),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    elevation: 2,
                                  ),
                                  child: Text(
                                    check ? "Already a Partner" : "Join Deal",
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 8),
                              // Learn More Link
                              Center(
                                child: InkWell(
                                  onTap: () {
                                    _showQuantityDialog(context);
                                  },
                                  child: Text(
                                    "View Details",
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.deepPurple,
                                      fontWeight: FontWeight.w600,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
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
            ],
          );
  }

  Widget _buildMetricColumn(String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
              letterSpacing: 0.3,
            ),
          ),
          SizedBox(height: 4),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
