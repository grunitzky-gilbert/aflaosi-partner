import 'package:badges/badges.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:badges/badges.dart' as thBadge;
import 'package:partners/chat/chat_screen.dart';
import 'package:partners/model/categories.dart';
import 'package:partners/service/api_calls.dart';
import 'package:partners/service/handle_dynamic_link.dart';
import 'package:partners/theme/debouncer.dart';
import 'package:partners/widgets/StatisticsBar_widget.dart';
import 'package:partners/widgets/cartAnnes.dart';
import 'package:partners/widgets/custom_button.dart';
import 'package:partners/widgets/images_widget.dart';
import 'package:partners/widgets/loading_view.dart';
import 'package:partners/widgets/statisticsBar2.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:partners/model/shop_performance_model.dart';

class storesHomePage extends StatefulWidget {
  final Map<String, dynamic> user;
  final Map<String, dynamic> storeModel;
  storesHomePage({super.key, required this.storeModel, required this.user});
  @override
  State<storesHomePage> createState() =>
      _storesHomePageState(storeModel: storeModel, user: user);
}

class _storesHomePageState extends State<storesHomePage> {
  final Map<String, dynamic> user;
  final Map<String, dynamic> storeModel;
  _storesHomePageState({required this.storeModel, required this.user});
  int counter_size = 0;
  final TextEditingController _searchController = TextEditingController();
  final _minPriceController = TextEditingController();
  final _maxPriceController = TextEditingController();
  String search_word = "";
  List<Map<String, dynamic>> product_2 = [];
  call_api callCenter = call_api();
  TextEditingController searchBarTec = TextEditingController();
  Debouncer searchDebouncer = Debouncer(milliseconds: 300);
  String _textSearch = "";
  List<product_performance_model>? shop_performance_model_a = [];
  int total_visitor = 0;
  int total_orders = 0;
  int total_whatsapp = 0;
  int total_chat = 0;
  bool _isLoading = true;
  final _scrollController = ScrollController();
  int _currentProductPage = 1;
  final int _productsPerPage = 5;
  bool _isFetchingMoreProducts = false;
  bool _hasMoreProducts = true;
  categories_model mCategories = new categories_model();
  String product_key = "fashion";
  bool initialLoadDone = false;
  String? _dynamicLink;
  final DynamicLinkHandler _dLink = DynamicLinkHandler();

  @override
  void initState() {
    // TODO: implement initState
    //loadAllData2();
    loadAllData02();
    loadAllData();

    super.initState();
  }

  Future<void> loadAllData() async {
    setState(() => _isLoading = true);
    try {
      await Future.wait<void>([
        getProductPerformance(
          storeModel['merchant_uid'],
          storeModel['authorization'],
        ),
      ]);
      // Only called AFTER all data is loaded
    } catch (e) {
      print("Error loading data: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void switchCategory(String key) async {
    setState(() {
      _isLoading = true;
      product_2 = [];
      product_key = key;
      _currentProductPage = 1;
      _hasMoreProducts = true;
      _isFetchingMoreProducts = false;
    });

    await loadAllData02();
  }

  Future<void> loadAllData02() async {
    if (_isFetchingMoreProducts || !_hasMoreProducts) return;
    setState(() => _isFetchingMoreProducts = true);
    try {
      await Future.wait<void>([
        product_key == "fashion"
            ? getFashion()
            : product_key == "food"
            ? getFood()
            : product_key == "beauty"
            ? getbeauty()
            : product_key == "home"
            ? getHome()
            : product_key == "phone"
            ? getPhone()
            : product_key == "electronic"
            ? getElectronic()
            : product_key == "land"
            ? getLand()
            : product_key == "room"
            ? getRoom()
            : product_key == "Vehicle"
            ? getVehicle()
            : product_key == "outdoor"
            ? getOutdoor()
            : product_key == "instruments"
            ? getinstruments()
            : product_key == "art"
            ? getArt()
            : getPhone(),
      ]);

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

  getProductPerformance(String merchantUid, String authorization) async {
    bool? check;
    bool finalCheck = false;
    Map<String, dynamic> value = await callCenter.getStorePerformance(
      merchantUid,
      authorization,
    );
    if (value['message'] == 'Product performance retrieved') {
      value['data'].forEach((element) {
        DateTime dDay = DateTime.parse(element['date']);
        setState(() {
          total_visitor = total_visitor + int.parse("${element['visitor']}");
          total_orders = total_orders + int.parse("${element['phone_number']}");
          total_whatsapp = total_whatsapp + int.parse("${element['whatsapp']}");
          total_chat = total_chat + int.parse("${element['chat']}");
        });
      });
    }
  }

  Future<void> filter(BuildContext context) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: true, // user must tap button!
      builder: (BuildContext context) {
        int selectedQuantity = 1;
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              icon: GestureDetector(
                onTap: () {
                  Get.back();
                },
                child: const Icon(Icons.cancel_outlined),
              ),
              content: SizedBox(
                height: 400,
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _minPriceController,
                            decoration: const InputDecoration(
                              labelText: 'Min Price',
                              prefixText: 'GHS',
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _maxPriceController,
                            decoration: const InputDecoration(
                              labelText: 'Max Price',
                              prefixText: 'GHS',
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    CartButtonAnn(
                      title: 'APPLY FILTER',
                      press: () async {
                        // Add to cart logic here
                        setState(() {
                          product_2 = product_2
                              .where(
                                (element) =>
                                    element['SproductCategory'] == "land"
                                    ? double.parse(
                                        _maxPriceController.text,
                                      ).isLowerThan(element['landPrice'])
                                    : element['SproductCategory'] == "room"
                                    ? double.parse(
                                        _maxPriceController.text,
                                      ).isLowerThan(element['roomPrice'])
                                    : double.parse(
                                        _maxPriceController.text,
                                      ).isLowerThan(element['product_price']),
                              )
                              .toList();
                        });
                        setState(() {
                          product_2 = product_2
                              .where(
                                (element) =>
                                    element['SproductCategory'] == "land"
                                    ? double.parse(
                                        _maxPriceController.text,
                                      ).isGreaterThan(element['landPrice'])
                                    : element['SproductCategory'] == "room"
                                    ? double.parse(
                                        _maxPriceController.text,
                                      ).isGreaterThan(element['roomPrice'])
                                    : double.parse(
                                        _maxPriceController.text,
                                      ).isGreaterThan(element['product_price']),
                              )
                              .toList();
                          //search_word=_searchController.text;
                        });
                        Get.back();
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
  }

  Future<void> getOutdoor() async {
    Map<String, dynamic> value = await callCenter.getProductxx(
      storeModel['merchant_uid'],
      storeModel['authorization'],
      _currentProductPage,
      _productsPerPage,
      mCategories.sub_list_of_Sports_Outdoors,
    );

    if (value['message'] == "Data retrieved") {
      List data = value['data'];
      if (data.isNotEmpty) {
        final newItems = data.cast<Map<String, dynamic>>();
        if (mounted) {
          setState(() {
            product_2.addAll(newItems);
            if (value['pagination']['totalPages'] <= _productsPerPage)
              _hasMoreProducts = false;
          });
        }
      }
    } else {}
  }

  //get instrument
  Future<void> getinstruments() async {
    Map<String, dynamic> value = await callCenter.getProductxx(
      storeModel['merchant_uid'],
      storeModel['authorization'],
      _currentProductPage,
      _productsPerPage,
      mCategories.sub_list_of_Musical_Instruments,
    );

    if (value['message'] == "Data retrieved") {
      List data = value['data'];
      if (data.isNotEmpty) {
        final newItems = data.cast<Map<String, dynamic>>();
        if (mounted) {
          setState(() {
            product_2.addAll(newItems);
            if (value['pagination']['totalPages'] <= _productsPerPage)
              _hasMoreProducts = false;
          });
        }
      }
    } else {}
  }

  // electronic
  Future<void> getElectronic() async {
    Map<String, dynamic> value = await callCenter.getProductxx(
      storeModel['merchant_uid'],
      storeModel['authorization'],
      _currentProductPage,
      _productsPerPage,
      mCategories.sub_list_of_electronics,
    );

    if (value['message'] == "Data retrieved") {
      List data = value['data'];
      if (data.isNotEmpty) {
        final newItems = data.cast<Map<String, dynamic>>();
        if (mounted) {
          setState(() {
            product_2.addAll(newItems);
            if (value['pagination']['totalPages'] <= _productsPerPage)
              _hasMoreProducts = false;
          });
        }
      }
    } else {}
  }

  //home
  Future<void> getHome() async {
    Map<String, dynamic> value = await callCenter.getProductxx(
      storeModel['merchant_uid'],
      storeModel['authorization'],
      _currentProductPage,
      _productsPerPage,
      mCategories.sub_list_of_Home_Garden,
    );

    if (value['message'] == "Data retrieved") {
      List data = value['data'];
      if (data.isNotEmpty) {
        final newItems = data.cast<Map<String, dynamic>>();
        if (mounted) {
          setState(() {
            product_2.addAll(newItems);
            if (value['pagination']['totalPages'] <= _productsPerPage)
              _hasMoreProducts = false;
          });
        }
      }
    } else {}
  }

  //beauty
  Future<void> getbeauty() async {
    Map<String, dynamic> value = await callCenter.getProductxx(
      storeModel['merchant_uid'],
      storeModel['authorization'],
      _currentProductPage,
      _productsPerPage,
      mCategories.sub_list_of_Beauty_Health,
    );

    if (value['message'] == "Data retrieved") {
      List data = value['data'];
      if (data.isNotEmpty) {
        final newItems = data.cast<Map<String, dynamic>>();
        if (mounted) {
          setState(() {
            product_2.addAll(newItems);
            if (value['pagination']['totalPages'] <= _productsPerPage)
              _hasMoreProducts = false;
          });
        }
      }
    } else {}
  }

  //arts
  Future<void> getArt() async {
    Map<String, dynamic> value = await callCenter.getProductxx(
      storeModel['merchant_uid'],
      storeModel['authorization'],
      _currentProductPage,
      _productsPerPage,
      mCategories.sub_list_of_Art_Handmade,
    );

    if (value['message'] == "Data retrieved") {
      List data = value['data'];
      if (data.isNotEmpty) {
        final newItems = data.cast<Map<String, dynamic>>();
        if (mounted) {
          setState(() {
            product_2.addAll(newItems);
            if (value['pagination']['totalPages'] <= _productsPerPage)
              _hasMoreProducts = false;
          });
        }
      }
    } else {}
  }

  //fashion
  Future<void> getFashion() async {
    Map<String, dynamic> value = await callCenter.getProductxx(
      storeModel['merchant_uid'],
      storeModel['authorization'],
      _currentProductPage,
      _productsPerPage,
      mCategories.sub_list_of_fashion,
    );

    if (value['message'] == "Data retrieved") {
      List data = value['data'];
      if (data.isNotEmpty) {
        final newItems = data.cast<Map<String, dynamic>>();
        if (mounted) {
          setState(() {
            product_2.addAll(newItems);
            if (value['pagination']['totalPages'] <= _productsPerPage)
              _hasMoreProducts = false;
          });
        }
      }
    } else {}
  }

  //get food
  Future<void> getFood() async {
    Map<String, dynamic> value = await callCenter.getFoodxxx(
      storeModel['merchant_uid'],
      storeModel['authorization'],
      _currentProductPage,
      _productsPerPage,
    );

    if (value['message'] == "Data retrieved") {
      List data = value['data'];
      if (data.isNotEmpty) {
        final newItems = data.cast<Map<String, dynamic>>();
        if (mounted) {
          setState(() {
            product_2.addAll(newItems);
            if (value['pagination']['totalPages'] <= _productsPerPage)
              _hasMoreProducts = false;
          });
        }
      }
    } else {}
  }

  //get Vehicle
  Future<void> getVehicle() async {
    Map<String, dynamic> value = await callCenter.getVehiclexxxx(
      storeModel['merchant_uid'],
      storeModel['authorization'],
      _currentProductPage,
      _productsPerPage,
    );

    if (value['message'] == "Data retrieved") {
      List data = value['data'];
      if (data.isNotEmpty) {
        final newItems = data.cast<Map<String, dynamic>>();
        if (mounted) {
          setState(() {
            product_2.addAll(newItems);
            if (value['pagination']['totalPages'] <= _productsPerPage)
              _hasMoreProducts = false;
          });
        }
      }
    } else {}
  }

  //get phone
  Future<void> getPhone() async {
    Map<String, dynamic> value = await callCenter.getPhonexxxxx(
      storeModel['merchant_uid'],
      storeModel['authorization'],
      _currentProductPage,
      _productsPerPage,
    );

    if (value['message'] == "Data retrieved") {
      List data = value['data'];
      if (data.isNotEmpty) {
        final newItems = data.cast<Map<String, dynamic>>();
        if (mounted) {
          setState(() {
            product_2.addAll(newItems);
            if (value['pagination']['totalPages'] <= _productsPerPage)
              _hasMoreProducts = false;
          });
        }
      }
    } else {}
  }

  //get land
  Future<void> getLand() async {
    Map<String, dynamic> value = await callCenter.getLandxsxxx(
      storeModel['merchant_uid'],
      storeModel['authorization'],
      _currentProductPage,
      _productsPerPage,
    );

    if (value['message'] == "Data retrieved") {
      List data = value['data'];
      if (data.isNotEmpty) {
        final newItems = data.cast<Map<String, dynamic>>();
        if (mounted) {
          setState(() {
            product_2.addAll(newItems);
            if (value['pagination']['totalPages'] <= _productsPerPage)
              _hasMoreProducts = false;
          });
        }
      }
    } else {}
  }

  //get room
  Future<void> getRoom() async {
    Map<String, dynamic> value = await callCenter.getRoomxxxxxx(
      storeModel['merchant_uid'],
      storeModel['authorization'],
      _currentProductPage,
      _productsPerPage,
    );

    if (value['message'] == "Data retrieved") {
      List data = value['data'];
      if (data.isNotEmpty) {
        final newItems = data.cast<Map<String, dynamic>>();
        if (mounted) {
          setState(() {
            product_2.addAll(newItems);
            if (value['pagination']['totalPages'] <= _productsPerPage)
              _hasMoreProducts = false;
          });
        }
      }
    } else {}
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
         backgroundColor: const Color(0xFFF8F9FA),
      
      appBar: AppBar(
           elevation: 0,
        backgroundColor: Colors.transparent,
        title: Text(
          storeModel['business_name'],
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        iconTheme: const IconThemeData(color: Colors.black),

        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black),
            onPressed: () {
              // Show search bar
              showModalBottomSheet(
                context: context,
                builder: (context) => Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: _searchController,
                        decoration: const InputDecoration(
                          labelText: 'Search products or services',
                        ),
                        onSaved: (value) {
                          setState(() {
                            product_2 = product_2
                                .where(
                                  (element) =>
                                      element['productName']
                                          .toString()
                                          .contains(_searchController.text) ||
                                      element['brand'].toString().contains(
                                        _searchController.text,
                                      ) ||
                                      element['model'].toString().contains(
                                        _searchController.text,
                                      ) ||
                                      element['product_name']
                                          .toString()
                                          .contains(_searchController.text) ||
                                      element['land_location']
                                          .toString()
                                          .contains(_searchController.text) ||
                                      element['room_location']
                                          .toString()
                                          .contains(_searchController.text),
                                )
                                .toList();

                            //search_word=_searchController.text;
                          });
                          Get.back();
                        },
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _minPriceController,
                              decoration: const InputDecoration(
                                labelText: 'Min Price',
                                prefixText: 'GHS ',
                              ),
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _maxPriceController,
                              decoration: const InputDecoration(
                                labelText: 'Max Price',
                                prefixText: 'GHS ',
                              ),
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                      CustomButton(
                        text: 'Filter by Price',
                        onTap: () async {
                          setState(() {
                            product_2 = product_2
                                .where(
                                  (element) =>
                                      element['productName']
                                          .toString()
                                          .contains(_searchController.text) ||
                                      element['brand'].toString().contains(
                                        _searchController.text,
                                      ) ||
                                      element['model'].toString().contains(
                                        _searchController.text,
                                      ) ||
                                      element['product_name']
                                          .toString()
                                          .contains(_searchController.text) ||
                                      element['land_location']
                                          .toString()
                                          .contains(_searchController.text) ||
                                      element['room_location']
                                          .toString()
                                          .contains(_searchController.text),
                                )
                                .toList();
                            //search_word=_searchController.text;
                          });
                          setState(() {
                            product_2 = product_2
                                .where(
                                  (element) =>
                                      double.parse(
                                        element['product_price'].toString(),
                                      ).isLowerThan(
                                        double.parse(_maxPriceController.text),
                                      ) ||
                                      double.parse(
                                        element['roomPrice'].toString(),
                                      ).isLowerThan(
                                        double.parse(_maxPriceController.text),
                                      ) ||
                                      double.parse(
                                        element['landPrice'].toString(),
                                      ).isLowerThan(
                                        double.parse(_maxPriceController.text),
                                      ),
                                )
                                .toList();
                            //search_word=_searchController.text;
                          });
                          setState(() {
                            product_2 = product_2
                                .where(
                                  (element) =>
                                      double.parse(
                                        element['product_price'].toString(),
                                      ).isLowerThan(
                                        double.parse(_minPriceController.text),
                                      ) ||
                                      double.parse(
                                        element['roomPrice'].toString(),
                                      ).isLowerThan(
                                        double.parse(_minPriceController.text),
                                      ) ||
                                      double.parse(
                                        element['landPrice'].toString(),
                                      ).isLowerThan(
                                        double.parse(_minPriceController.text),
                                      ),
                                )
                                .toList();
                            //search_word=_searchController.text;
                          });
                          // Filter by price

                          Get.back();
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
       
      ),
      body: Padding(
        padding: EdgeInsets.only(
          left: kIsWeb ? size.width * 0.1 : 0,
          right: kIsWeb ? size.width * 0.1 : 0,
        ),
        child: SizedBox(
          width: size.width > 1200 ? size.width * 0.7 : size.width,
          child: Column(
            children: [
              /*Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Container(
                  width: size.width > 1200 ? size.width * 0.6 : size.width,
                  height: 150,
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12)),
                  child: Stack(children: [
                    SizedBox(
                      width: double.infinity,
                      child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.memory(
                            callCenter.convertBufferToUint8List(
                                storeModel.business_photo),
                            fit: BoxFit.cover,
                          )),
                    ),
                    Align(
                      alignment: Alignment.bottomLeft,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          storeModel.business_name.toUpperCase(),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.deepPurple,
                            shadows: [
                              Shadow(
                                offset: const Offset(1, 1),
                                blurRadius: 2,
                                color: Colors.black.withOpacity(0.5),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          storeModel.business_city.toUpperCase(),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.deepPurple,
                            shadows: [
                              Shadow(
                                offset: const Offset(1, 1),
                                blurRadius: 2,
                                color: Colors.black.withOpacity(0.5),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    Align(
                      alignment: Alignment.bottomRight,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          storeModel.business_country.toUpperCase(),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.deepPurple,
                            shadows: [
                              Shadow(
                                offset: const Offset(1, 1),
                                blurRadius: 2,
                                color: Colors.black.withOpacity(0.5),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
             
              const SizedBox(
                height: 20,
              ),
               */
              StatisticsBarvv(
                v_value: total_visitor,
                o_value: total_orders,
                c_value: total_chat,
                w_value: total_whatsapp,
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 8,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: CartButtonAnn(
                            press: () async {
                              Get.to(
                                () => PrivateChatPage(
                                  peerId: storeModel['merchant_uid'],
                                  peerAvatar: callCenter
                                      .convertBufferToUint8List(
                                        storeModel['business_photo'],
                                      ),
                                  peerNickname: storeModel['business_name'],
                                  agent: user!,
                                  token: storeModel['token'],
                                ),
                              );
                            },
                            title: "CHAT",
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: CartButtonAnn(
                            press: () async {
                              await launchUrl(
                                Uri.parse(storeModel['business_phone_number']),
                              );
                            },
                            title: "CALL US",
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: CartButtonAnn(
                            press: () async {
                              await launchUrl(
                                Uri.parse(
                                  'https://wa.me/${storeModel['business_phone_number']}?text=Hi%20i%20want%20ask%20question',
                                ),
                              );
                            },
                            title: "WHATSAPP US",
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              buildSearchBar(),
              const SizedBox(height: 5),
              Expanded(
                child: NotificationListener<ScrollNotification>(
                  onNotification: (ScrollNotification scrollInfo) {
                    if (!_isFetchingMoreProducts &&
                        _hasMoreProducts &&
                        scrollInfo.metrics.pixels ==
                            scrollInfo.metrics.maxScrollExtent) {
                      loadAllData02();
                    }
                    return false;
                  },
                  child: Scrollbar(
                    thumbVisibility: true,
                    controller: _scrollController,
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
                            ? 350
                            : size.width <= 1500 && size.width > 1000
                            ? 350
                            : 350,
                      ),
                      itemCount:
                          product_2.length + (_isFetchingMoreProducts ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index >= product_2.length) {
                          return Center(child: CircularProgressIndicator());
                        }
                        return _isFetchingMoreProducts
                            ? LoadingView()
                            : product_2.length < 1
                            ? Text(
                                "No record found in this category",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              )
                            : Card(
                                elevation: 2,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: GestureDetector(
                                    onTap: () async {
                                      String titleName =
                                          product_2[index]['product_name'] !=
                                              null
                                          ? product_2[index]['product_name']
                                          : product_2[index]['productName'] !=
                                                null
                                          ? product_2[index]['productName']
                                          : product_2[index]['brand'] != null &&
                                                product_2[index]['model'] !=
                                                    null
                                          ? "${product_2[index]['brand']} ${product_2[index]['model']}"
                                          : product_2[index]['brand'] != null
                                          ? product_2[index]['brand']
                                          : product_2[index]['land_location'] !=
                                                null
                                          ? "${product_2[index]['land_location']} ${product_2[index]['land_size']}"
                                          : "${product_2[index]['room_location']} ${product_2[index]['room_type']}";
                                      String price =
                                          product_2[index]['product_price'] >
                                                  0 &&
                                              product_2[index]['product_price'] !=
                                                  null
                                          ? product_2[index]['product_price']
                                          : product_2[index]['roomPrice'] > 0 &&
                                                product_2[index]['roomPrice'] !=
                                                    null
                                          ? product_2[index]['roomPrice']
                                          : product_2[index]['landPrice'];

                                      _dynamicLink = await _dLink
                                          .createProductLink(
                                            id: '${product_2[index]['product_code'] ?? ''}',
                                            product_key: product_key,
                                            title: '$titleName GHS$price',
                                          )
                                          .toString();
                                      await Share.share(
                                        "${titleName}\n\n Going for a cool GHS ${price} on Aflaosi! Download Aflaosi or visit our website to order now!🚀\n$_dynamicLink",
                                        subject: "${titleName}",
                                      );
                                    },
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        ImageAnimation(
                                          imageUrls: [
                                            callCenter.convertBufferToUint8List(
                                              product_2[index]['produc_front_images'],
                                            ),
                                            callCenter.convertBufferToUint8List(
                                              product_2[index]['produc_back_images'],
                                            ),
                                            callCenter.convertBufferToUint8List(
                                              product_2[index]['produc_side_images'],
                                            ),
                                          ],
                                        ),
                                        product_2[index]['product_name'] != null
                                            ? Center(
                                                child: Text(
                                                  product_2[index]['product_name'],
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.deepPurple,
                                                  ),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              )
                                            : product_2[index]['productName'] !=
                                                  null
                                            ? Center(
                                                child: Text(
                                                  product_2[index]['productName'],
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.deepPurple,
                                                  ),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              )
                                            : product_2[index]['brand'] !=
                                                      null &&
                                                  product_2[index]['model'] !=
                                                      null
                                            ? Center(
                                                child: Text(
                                                  "${product_2[index]['brand']} ${product_2[index]['model']}",
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.deepPurple,
                                                  ),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              )
                                            : product_2[index]['brand'] != null
                                            ? Center(
                                                child: Text(
                                                  "${product_2[index]['brand']}",
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.deepPurple,
                                                  ),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              )
                                            : product_2[index]['land_location'] !=
                                                  null
                                            ? Center(
                                                child: Text(
                                                  "${product_2[index]['land_location']}",
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.deepPurple,
                                                  ),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              )
                                            : Center(
                                                child: Text(
                                                  "${product_2[index]['room_location']}",
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.deepPurple,
                                                  ),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                        product_2[index]['product_price'] > 0 &&
                                                product_2[index]['product_price'] !=
                                                    null
                                            ? Center(
                                                child: Text(
                                                  "GHS${product_2[index]['product_price'].toStringAsFixed(2)}",
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.deepPurple,
                                                  ),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              )
                                            : product_2[index]['roomPrice'] >
                                                      0 &&
                                                  product_2[index]['roomPrice'] !=
                                                      null
                                            ? Center(
                                                child: Text(
                                                  "GHS${product_2[index]['roomPrice'].toStringAsFixed(2)}",
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.deepPurple,
                                                  ),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              )
                                            : Text(
                                                "GHS${product_2[index]['landPrice'].toStringAsFixed(2)}",
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.deepPurple,
                                                ),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                        Container(
                                          child: CartButtonAnn(
                                            title: 'SHARE',
                                            press: () async {
                                              //await _generateLink(product_2[index]) ;
                                              String titleName =
                                                  product_2[index]['product_name'] !=
                                                      null
                                                  ? product_2[index]['product_name']
                                                  : product_2[index]['productName'] !=
                                                        null
                                                  ? product_2[index]['productName']
                                                  : product_2[index]['brand'] !=
                                                            null &&
                                                        product_2[index]['model'] !=
                                                            null
                                                  ? "${product_2[index]['brand']} ${product_2[index]['model']}"
                                                  : product_2[index]['brand'] !=
                                                        null
                                                  ? product_2[index]['brand']
                                                  : product_2[index]['land_location'] !=
                                                        null
                                                  ? "${product_2[index]['land_location']} ${product_2[index]['land_size']}"
                                                  : "${product_2[index]['room_location']} ${product_2[index]['room_type']}";
                                              String price =
                                                  product_2[index]['product_price'] >
                                                          0 &&
                                                      product_2[index]['product_price'] !=
                                                          null
                                                  ? product_2[index]['product_price']
                                                  : product_2[index]['roomPrice'] >
                                                            0 &&
                                                        product_2[index]['roomPrice'] !=
                                                            null
                                                  ? product_2[index]['roomPrice']
                                                  : product_2[index]['landPrice'];

                                              _dynamicLink = await _dLink
                                                  .createProductLink(
                                                    id: '${product_2[index]['product_code'] ?? ''}',
                                                    product_key: product_key,
                                                    title:
                                                        '$titleName GHS$price',
                                                  )
                                                  .toString();
                                              await Share.share(
                                                "${titleName}\n\n Going for a cool GHS ${price} on Aflaosi! Download Aflaosi or visit our website to order now!🚀\n$_dynamicLink",
                                                subject: "${titleName}",
                                              );
                                            },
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
              ),
            ],
          ),
        ),
      ),
      drawer: Drawer(
        backgroundColor: Colors.white,
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  switchCategory("fashion");

                  Navigator.pop(context);
                },
                child: Container(
                  child: Column(
                    children: [
                      Icon(
                        Icons.baby_changing_station_rounded,
                        size: 40,
                        color: Colors.deepPurple,
                      ),
                      Text("Fashion"),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  switchCategory("food");

                  Navigator.pop(context);
                },
                child: Container(
                  child: Column(
                    children: [
                      Icon(Icons.food_bank, size: 40, color: Colors.deepPurple),
                      Text("Food & Beverages"),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  switchCategory("beauty");
                  Navigator.pop(context);
                },
                child: Container(
                  child: Column(
                    children: [
                      Icon(
                        Icons.health_and_safety,
                        size: 40,
                        color: Colors.deepPurple,
                      ),
                      Text("Beauty & Health"),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  switchCategory("home");
                  Navigator.pop(context);
                },
                child: Container(
                  child: Column(
                    children: [
                      Icon(Icons.chair, size: 40, color: Colors.deepPurple),
                      Text("Home & Garden"),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  switchCategory("phone");
                  Navigator.pop(context);
                },
                child: Container(
                  child: Column(
                    children: [
                      Icon(
                        Icons.mobile_friendly_sharp,
                        size: 40,
                        color: Colors.deepPurple,
                      ),
                      Text("Phone & Tablets"),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  switchCategory("electronic");
                  Navigator.pop(context);
                },
                child: Container(
                  child: Column(
                    children: [
                      Icon(
                        Icons.electrical_services,
                        size: 40,
                        color: Colors.deepPurple,
                      ),
                      Text("Electronics"),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  switchCategory("land");
                  Navigator.pop(context);
                },
                child: Container(
                  child: Column(
                    children: [
                      Icon(
                        Icons.real_estate_agent,
                        size: 40,
                        color: Colors.deepPurple,
                      ),
                      Text("Lands"),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  switchCategory("room");
                  Navigator.pop(context);
                },
                child: Container(
                  child: Column(
                    children: [
                      Icon(
                        Icons.room_preferences,
                        size: 40,
                        color: Colors.deepPurple,
                      ),
                      Text("Rooms"),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  switchCategory("vehicle");
                  Navigator.pop(context);
                },
                child: Container(
                  child: Column(
                    children: [
                      Icon(
                        Icons.emoji_transportation,
                        size: 40,
                        color: Colors.deepPurple,
                      ),
                      Text("Vehicles"),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  switchCategory("outdoor");

                  Navigator.pop(context);
                },
                child: Container(
                  child: Column(
                    children: [
                      Icon(
                        Icons.directions_run_sharp,
                        size: 40,
                        color: Colors.deepPurple,
                      ),
                      Text("Sport & Outdoor"),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  switchCategory("instruments");
                  Navigator.pop(context);
                },
                child: Container(
                  child: Column(
                    children: [
                      Icon(
                        Icons.music_note,
                        size: 40,
                        color: Colors.deepPurple,
                      ),
                      Text("Musical Instrument"),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  switchCategory("art");

                  Navigator.pop(context);
                },
                child: Container(
                  child: Column(
                    children: [
                      Icon(Icons.art_track, size: 40, color: Colors.deepPurple),
                      Text("Arts and Handmade"),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: TextFormField(
              autocorrect: true,
              textInputAction: TextInputAction.done,
              controller: searchBarTec,
              onFieldSubmitted: (value) {
                searchDebouncer.run(() {
                  if (value.isNotEmpty) {
                    setState(() {
                      _textSearch = value;
                    });
                    List<Map<String, dynamic>> product = [];
                    // Filter by price
                    setState(() {
                      product_2 = product_2
                          .where(
                            (element) =>
                                element['productName']
                                    .toString()
                                    .toUpperCase()
                                    .contains(value.toUpperCase()) ||
                                element['brand']
                                    .toString()
                                    .toUpperCase()
                                    .contains(value.toUpperCase()) ||
                                element['model']
                                    .toString()
                                    .toUpperCase()
                                    .contains(value.toUpperCase()) ||
                                element['product_name']
                                    .toString()
                                    .toUpperCase()
                                    .contains(value.toUpperCase()) ||
                                element['land_location']
                                    .toString()
                                    .toUpperCase()
                                    .contains(value.toUpperCase()) ||
                                element['room_location']
                                    .toString()
                                    .toUpperCase()
                                    .contains(value.toUpperCase()),
                          )
                          .toList();
                      // product_2=product.where((element) =>element['productName'].toString().contains(value)|| element['brand'].toString().contains(value)|| element['model'].toString().contains(value)|| element['product_name'].toString().contains(value)|| element['land_location'].toString().contains(value)|| element['room_location'].toString().contains(value)).toList();
                      //search_word=_searchController.text;
                    });
                  } else {
                    setState(() {
                      _textSearch = "";
                    });
                  }
                });
              },
              decoration: InputDecoration(
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: Colors.deepPurple,
                ),
                labelText: 'What are you looking for?',
                contentPadding: const EdgeInsets.fromLTRB(20, 15, 20, 15),
                hintText: "What are you looking for?",
                hintStyle: TextStyle(color: Colors.grey.shade500),
                filled: true,
                fillColor: Colors.grey.shade50,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: Colors.deepPurple,
                    width: 2,
                  ),
                ),
              ),
              style: const TextStyle(fontSize: 13),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.deepPurple.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: GestureDetector(
              onTap: () {
                filter(context);
              },
              child: const SizedBox(
                width: 48,
                height: 48,
                child: Icon(
                  Icons.filter_alt,
                  color: Colors.deepPurple,
                  size: 20,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(8),
            ),
            child: GestureDetector(
              onTap: () {
                searchBarTec.clear();
                setState(() {
                  _textSearch = "";
                });
              },
              child: const SizedBox(
                width: 48,
                height: 48,
                child: Icon(
                  Icons.clear_rounded,
                  color: Colors.deepPurple,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
