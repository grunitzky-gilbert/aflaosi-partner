import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:partners/Widgets/loading_view.dart';
import 'package:partners/service/api_calls.dart';
import 'package:partners/theme/debouncer.dart';
import 'package:partners/widgets/DealsCard.dart';

class dealScreen extends StatefulWidget {
  final Map<String, dynamic> agent;
  const dealScreen({super.key, required this.agent});

  @override
  State<dealScreen> createState() => _DealScreenState();
}

class _DealScreenState extends State<dealScreen> {
  final TextEditingController searchBarTec = TextEditingController();
  final Debouncer searchDebouncer = Debouncer(milliseconds: 300);
  final ScrollController _scrollController = ScrollController();
  final call_api callCenter = call_api();

  String _textSearch = "";
  bool _isLoading = true;
  bool _isFetchingMore = false;
  bool _hasMore = true;
  bool _isLoading22 = true;

  List<dynamic> adsStream = [];
  // Use a Set or Map for "Applied" status to make lookups O(1) instead of O(n)
  Set<String> appliedProductCodes = {};

  int _currentPage = 1;
  final int _perPage = 10;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    setState(() => _isLoading = true);
    await loadAllData();
    setState(() => _isLoading = false);
  }

  Future<void> loadAllData() async {
    if (_isFetchingMore || !_hasMore) return;

    setState(() => _isFetchingMore = true);

    try {
      // 1. Fetch Ads
      Map<String, dynamic> response = await callCenter.getAds(
        widget.agent['agentAuthorization'],
        _currentPage,
        _perPage,
      );

      if (response['message'] == "Retrieved") {
        List newAds = response['data'];
        // 2. Optimization: Fetch partner status for these specific new ads only
        // This prevents the "API Loop" in the builder
        for (var ad in newAds) {
          await _checkPartnerStatus(ad['product_code']);
        }
        setState(() {
          adsStream.addAll(newAds);
          _currentPage++;
          if (newAds.length < _perPage) _hasMore = false;
        });
      }
    } catch (e) {
      debugPrint("Error loading deals: $e");
    } finally {
      setState(() => _isFetchingMore = false);
    }
  }

  // Separate logic to check if the agent is already a partner for this deal
  Future<void> _checkPartnerStatus(String productCode) async {
    try {
      Map<String, dynamic> val = await callCenter.getPartners(
        widget.agent['agentAuthorization'],
        widget.agent['agentId'],
        productCode,
      );
      if (val['message'] == "Retrieved" && (val['data'] as List).isNotEmpty) {
        appliedProductCodes.add(productCode);
      }
    } catch (e) {
      debugPrint("Status check failed for $productCode");
    }
  }

  @override
  void dispose() {
    searchBarTec.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    // Filter list based on search text
    final filteredAds = adsStream.where((ad) {
      final title = ad['product_name']?.toString().toLowerCase() ?? "";
      return title.contains(_textSearch.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'ONGOING SELLING OFFERS',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.deepPurple,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.deepPurple),
            )
          : Padding(
              padding: EdgeInsets.symmetric(
                horizontal: kIsWeb ? size.width * 0.1 : 0,
              ),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  _buildSearchBar(),
                  const SizedBox(height: 10),
                  Expanded(
                    child: NotificationListener<ScrollNotification>(
                      onNotification: (scrollInfo) {
                        if (scrollInfo.metrics.pixels ==
                            scrollInfo.metrics.maxScrollExtent) {
                          loadAllData();
                        }
                        return false;
                      },
                      child: GridView.builder(
                        controller: _scrollController,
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
                              : 440,
                        ),
                        itemCount: filteredAds.length,
                        itemBuilder: (context, index) {
                          if (index == filteredAds.length) {
                            return Center(child: CircularProgressIndicator());
                          }
                          final ad = filteredAds[index];

                          final isApplied = appliedProductCodes.contains(
                            ad['product_code'],
                          );
                          //_fetchStoreData( ad['merchant_uid'], widget.agent['agentAuthorization']);
                          return dealCard(
                            dealStream: ad,
                            check: isApplied,
                            agent: widget.agent,
                          );
                        },
                      ),
                    ),
                  ),
                  if (_isFetchingMore)
                    const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: TextFormField(
        controller: searchBarTec,
        onChanged: (value) {
          searchDebouncer.run(() {
            setState(() => _textSearch = value);
          });
        },
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search, color: Colors.deepPurple),
          hintText: 'Search active deals...',
          hintStyle: const TextStyle(fontSize: 14),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
        ),
      ),
    );
  }
}
