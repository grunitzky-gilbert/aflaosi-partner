import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:partners/chat/chat_screen.dart';
import 'package:partners/performance/storePerformance.dart';
import 'package:partners/screen/storeCatalog.dart';
import 'package:partners/service/api_calls.dart';
import 'package:partners/service/handle_dynamic_link.dart';
import 'package:partners/theme/palette.dart';
import 'package:partners/widgets/custom_snackbar.dart';
import 'package:partners/widgets/images_widget.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:typed_data' as ty;
import 'package:intl/intl.dart';

class storeCard extends StatefulWidget {
  final Map<String, dynamic> vender;
  final Map<String, dynamic> agent;
  storeCard({required this.vender, required this.agent});

  @override
  State<storeCard> createState() =>
      _storeCardState(vender: this.vender, agent: this.agent);
}

class _storeCardState extends State<storeCard> {
  final Map<String, dynamic> vender;
  final Map<String, dynamic> agent;
  _storeCardState({required this.vender, required this.agent});

  call_api callCenter = new call_api();
  List<Map<String, dynamic>> product_performance = [];
  bool _isLoading = true;
  String? dynamicLink;
  DynamicLinkHandler dLink = new DynamicLinkHandler();

  @override
  void initState() {
    super.initState();
    generateDynamicLink();
  }

  Future<void> generateDynamicLink() async {
    final link = await dLink.createBusiness(
      merchant_uid: "${vender['merchant_uid']}",
      title:
          "Need ${vender['businessCate']}, check out ${vender['business_name']}.We the best deals available for you. Click to Visit our website",
    );
    setState(() => dynamicLink = link);
  }

  List<ty.Uint8List> getImages(Map<String, dynamic> data) {
    return [callCenter.convertBufferToUint8List(data['business_photo'])];
  }

  Widget gradientButton({
    required String title,
    required IconData icon,
    required VoidCallback press,
    Color? startColor,
    Color? endColor,
  }) {
    return ElevatedButton.icon(
      onPressed: press,
      icon: Icon(icon, size: 18),
      label: Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
      style:
          ElevatedButton.styleFrom(
            padding: EdgeInsets.symmetric(vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            backgroundColor: startColor,
            shadowColor: Colors.deepPurple.withOpacity(0.3),
          ).copyWith(
            backgroundColor: MaterialStateProperty.resolveWith(
              (states) => null, // We'll apply gradient manually below
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.hardEdge,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            child: ImageAnimation(imageUrls: getImages(vender)),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  vender['business_name'],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.deepPurple,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  '${vender['business_city']} \n ${vender['business_country']}',
                  maxLines: 2,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  DateFormat(
                    'MMM dd, yyyy',
                  ).format(DateTime.parse(vender['date'].toString())),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.deepPurple,
                  ),
                ),
                SizedBox(height: 5),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.deepPurple, Colors.purpleAccent],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: IconButton(
                          onPressed: () {
                            Get.to(
                              () => storesHomePage(
                                storeModel: vender,
                                user: widget.agent,
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.inventory,
                            color: Colors.deepPurple,
                          ),
                        ),
                      ),
                    ),

                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.teal, Colors.greenAccent],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: IconButton(
                          onPressed: () async {
                            final value = await callCenter.getStorePerformance(
                              vender['merchant_uid'],
                              vender['authorization'],
                            );

                            if (value['message'] ==
                                'Product performance retrieved') {
                              Get.to(
                                () => PerformanceDashboard(
                                  vender: vender,
                                  product_performance: value['data'],
                                ),
                              );
                            } else {
                              customSnackBar(
                                "Error occur!",
                                value['message'],
                                Palette.error,
                              );
                            }
                          },
                          icon: Icon(Icons.bar_chart, color: Colors.deepPurple),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.orange, Colors.deepOrangeAccent],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: IconButton(
                          onPressed: () {
                            Get.to(
                              () => PrivateChatPage(
                                peerId: vender['merchant_uid'],
                                peerAvatar: callCenter.convertBufferToUint8List(
                                  vender['business_photo'],
                                ),
                                peerNickname: vender['business_name'],
                                agent: agent,
                                token: vender!['token'],
                              ),
                            );
                          },
                          icon: Icon(
                            Icons.chat_bubble,
                            color: Colors.deepPurple,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.blue, Colors.lightBlueAccent],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ElevatedButton.icon(
                          onPressed: () {
                            print("Dynamic Link: $dynamicLink");
                            Share.share(dynamicLink!);
                          },
                          icon: Icon(Icons.share, size: 18),
                          label: Text(
                            "SHARE",
                            style: TextStyle(color: Colors.white),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            padding: EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
