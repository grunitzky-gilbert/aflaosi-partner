import 'package:partners/service/api_calls.dart';
import 'package:partners/widgets/loading_view.dart';
import 'package:partners/widgets/partnerCard.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class myPartners extends StatefulWidget {
  final Map<String, dynamic> agent;
  myPartners({super.key, required this.agent});
  @override
  State<myPartners> createState() => _myPartnersState(agent: this.agent);
}

class _myPartnersState extends State<myPartners> {
  final Map<String, dynamic> agent;
  _myPartnersState({required this.agent});

  List<Map<String, dynamic>> partner_stream = [];
  List<Map<String, dynamic>> partner_deal_stream = [];
  bool _isLoading = false;
  call_api callCenter = new call_api();
  List<Map<String, dynamic>>? deals;
  int _currentProductPage = 1;
  int _productsPerPage = 10;
  bool _isFetchingMoreProducts = false;
  bool _hasMoreProducts = true;
  final _scrollController = ScrollController();

  @override
  void initState() {
    // TODO: implement initState
    loadAllData();
    super.initState();
  }

  Future<void> loadAllData() async {
    if (_isFetchingMoreProducts || !_hasMoreProducts) return;
    setState(() => _isFetchingMoreProducts = true);
    try {
      await Future.wait<void>([getPartners()]);
      // Only called AFTER all data is loaded
      setState(() {
        _currentProductPage++;
        _hasMoreProducts = true; // <-- allow pagination
        _isFetchingMoreProducts = false;
      });
    } catch (e) {
      print("Error loading data: $e");
    } finally {
      setState(() => _isFetchingMoreProducts = false);
    }
  }

  getAds(String product_code) async {
    var valueNx = await callCenter.getPatAds(
      agent['agentAuthorization'],
      product_code,
    );

    // print("getAds response for product_code $product_code: $valueNx");
    if (valueNx['message'] == "Retrieved") {
      if (mounted) {
        setState(() {
          partner_deal_stream.add(
            valueNx['data'].firstWhere(
              (element) => element['product_code'] == product_code,
              orElse: () => {},
            ),
          );
        });
      }
    } else {
      return {};
    }
  }

  getPartners() async {
    var valueNx = await callCenter.getMyPartners(
      agent['agentAuthorization'],
      agent['agentId'],
    );
    if (valueNx['message'] == "Retrieved") {
      partner_stream.addAll(
        List<Map<String, dynamic>>.from(valueNx['data'] ?? []),
      );
      for (var element in valueNx['data']) {
        getAds(element['product_code']);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'APPLIED DEALS',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.deepPurple,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(2)),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.only(
          left: kIsWeb ? size.width * 0.1 : 0,
          right: kIsWeb ? size.width * 0.1 : 0,
        ),
        child: _isFetchingMoreProducts
            ? LoadingView()
            : SingleChildScrollView(
                child: Container(
                  width: size.width > 1200 ? size.width * 0.8 : size.width,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                   partner_stream.length<1 ? LoadingView():  GridView.builder(
                        shrinkWrap: true,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: size.width > 1500
                              ? 4
                              : size.width <= 1500 && size.width > 1000
                              ? 3
                              : 2,
                          childAspectRatio: 0.2, // Adjust this magic number
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          mainAxisExtent: size.width > 1500
                              ? 480
                              : size.width <= 1500 && size.width > 1000
                              ? 480
                              : 420,
                        ),
                        itemCount: partner_stream.length,
                        itemBuilder: (context, index) {
                          //getAds(partner_stream[index]['product_code']);
                          //var check =partner_stream.where((element) => element['product_code']==ads_stream[index]['product_code']).first;
                          return partner_deal_stream.length >= 1
                              ? PartnerCard(
                                  dealStream: partner_deal_stream[index],
                                  partnerStream: partner_stream[index],
                                  agent: agent,
                                )
                              : Center(
                                  child: Text(
                                    'No accepted deals available',
                                    style: TextStyle(color: Colors.black),
                                  ),
                                );
                        },
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
