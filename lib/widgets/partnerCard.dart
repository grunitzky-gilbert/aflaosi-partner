import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

// Assuming these are your local imports
import 'package:partners/performance/adPerformance.dart';
import 'package:partners/service/api_calls.dart';
import 'package:partners/service/handle_dynamic_link.dart';
import 'package:partners/widgets/images_widget.dart';

class PartnerCard extends StatefulWidget {
  final dynamic dealStream; // Changed to dynamic to safely handle List vs Map
  final Map<String, dynamic> partnerStream;
  final Map<String, dynamic> agent;

  const PartnerCard({
    super.key,
    required this.dealStream,
    required this.partnerStream,
    required this.agent,
  });

  @override
  State<PartnerCard> createState() => _PartnerCardState();
}

class _PartnerCardState extends State<PartnerCard> {
  bool _isLoading = true;
  final call_api _callCenter = call_api();
  final List<Map<String, dynamic>> _affiliateStat = [];
  List<Uint8List> _decodedImages = [];

  // Internal map to handle the data safely
  Map<String, dynamic> _data = {};

  int _vValue = 0;
  int _wValue = 0;
  int _oValue = 0;

  String? _dynamicLink;
  final DynamicLinkHandler _dLink = DynamicLinkHandler();

  @override
  void initState() {
    super.initState();
    _normalizeData(); // Step 1: Fix the List vs Map issue
    // _generateLink(widget.dealStream);
    _prepareImages();
    getPartners();
  }

  // FIX: This ensures that even if a List is passed, we take the first Map
  void _normalizeData() {
    print("Original dealStream: ${widget.dealStream}");
    if (widget.dealStream is List && (widget.dealStream as List).isNotEmpty) {
      _data = Map<String, dynamic>.from(widget.dealStream[0]);
    } else if (widget.dealStream is Map) {
      _data = Map<String, dynamic>.from(widget.dealStream);
    } else {
      _data = {};
    }
    print("Normalized data: $_data");
  }

  void _prepareImages() {
    if (_data.isEmpty) return;
    try {
      // Using .toString() and null-aware checks to prevent crashes
      _decodedImages = [
        base64Decode(_data['produc_front_images']?.toString() ?? ''),
        base64Decode(_data['produc_back_images']?.toString() ?? ''),
        base64Decode(_data['produc_side_images']?.toString() ?? ''),
      ];
    } catch (e) {
      debugPrint('Error decoding images: $e');
    }
  }

  void _generateLink(Map<String, dynamic> _data) async {
    if (_data.isEmpty) return;

    // NOTE: Check your keys! Log says 'itemName', code used 'productName'
    String titleName = _data['itemName'] ?? _data['productName'] ?? 'Product';
    String price = _data['pricePerUnit']?.toString() ?? '0';

    _dynamicLink = await _dLink
        .createProductLink2(
          product_code: '${_data['product_code'] ?? ''}',
          agentCode: widget.agent['agentId'] ?? '',
          title: '$titleName GHS$price',
          merchant_uid: _data['merchant_uid'] ?? _data['merchantUid'] ?? '',
        )
        .toString();
  }

  Future<void> getPartners() async {
    if (_data.isEmpty) return;
    try {
      final valueNx = await _callCenter.getaffilateSta(
        _data['product_code'],
        widget.agent['agentId'],
        widget.agent['agentAuthorization'],
      );

      if (valueNx is Map<String, dynamic> &&
          valueNx['message'] == 'Retrieved') {
        final dataList = List<Map<String, dynamic>>.from(valueNx['data'] ?? []);
        int v = 0, w = 0, o = 0;
        for (final element in dataList) {
          v += int.tryParse('${element['orders']}') ?? 0;
          w += int.tryParse('${element['quantityBought']}') ?? 0;
          o += int.tryParse('${element['commissionMade']}') ?? 0;
        }
        print("dataList: $dataList, v: $v, w: $w, o: $o");

        if (mounted) {
          setState(() {
            _affiliateStat.addAll(dataList);
            _vValue = v;
            _wValue = w;
            _oValue = o;
            _isLoading = false;
          });
        }
      } else {
        if (mounted) setState(() => _isLoading = false);
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_data.isEmpty) {
      return const Card(child: Center(child: Text('Invalid Data')));
    }

    return Card(
      margin: const EdgeInsets.all(12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 6,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              child: ImageAnimation(imageUrls: _decodedImages),
            ),
            const SizedBox(height: 12),
            Text(
              _data['itemName'] ?? 'Untitled product',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              'Commission per unit: GHS${_data['commissionPerUnit'] ?? '0'}',
              style: TextStyle(fontSize: 13, color: Colors.grey[800]),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildMetric(
                  'Orders',
                  '$_vValue',
                  Icons.shopping_bag,
                  Colors.deepPurple,
                ),
                _buildMetric(
                  'Quantity',
                  '$_wValue',
                  Icons.inventory_2,
                  Colors.teal,
                ),
                _buildMetric(
                  'Commission',
                  'GHS$_oValue',
                  Icons.payments,
                  Colors.orange,
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () async {
                      String titleName =
                          _data['itemName'] ??
                          _data['productName'] ??
                          'Product';
                      String price = _data['pricePerUnit']?.toString() ?? '0';
                      _dynamicLink = await _dLink.createProductLink2(
                        product_code: '${_data['product_code'] ?? ''}',
                        agentCode: widget.agent['agentId'] ?? '',
                        title: '$titleName GHS$price',
                        merchant_uid:
                            _data['merchant_uid'] ?? _data['merchantUid'] ?? '',
                      );
                      await Share.share(
                        "${titleName}\n\n Going for a cool GHS ${price} on Aflaosi! Download Aflaosi or visit our website to order now!🚀\n$_dynamicLink",
                        subject: "${titleName}",
                      );
                    },
                    icon: const Icon(Icons.share, color: Colors.deepPurple),
                  ),
                  IconButton(
                    onPressed: () {
                      Get.to(
                        () => adPerformance(
                          product_performance: _affiliateStat,
                          v_value: _vValue,
                          o_value: _oValue,
                          w_value: _wValue,
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.insert_chart,
                      color: Colors.deepPurple,
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.redAccent,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetric(String label, String value, IconData icon, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 6),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }
}
