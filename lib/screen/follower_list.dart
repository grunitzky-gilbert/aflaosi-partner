import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:partners/chat/chat_screen.dart';
import 'package:partners/screen/trackBooking.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'dart:convert' as convert;
import '../Widgets/cartAnnes.dart';
import '../Widgets/loading_view.dart';
import '../model/user_model.dart';
import '../service/api_calls.dart';
import '../theme/debouncer.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class followers extends StatefulWidget {
  Map<String, dynamic> agent;
  followers({Key? key, required this.agent});
  @override
  State createState() => followersState(agent: this.agent);
}

class followersState extends State<followers> {
  Map<String, dynamic> agent;
  followersState({Key? key, required this.agent});

  final FirebaseMessaging firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  final ScrollController listScrollController = ScrollController();
  FirebaseAuth auth = FirebaseAuth.instance;

  String _textSearch = "";
  bool isLoading = false;
  String currentUserId = "";
  // String user_tryp="";
  Debouncer searchDebouncer = Debouncer(milliseconds: 300);
  StreamController<bool> btnClearController = StreamController<bool>();
  TextEditingController searchBarTec = TextEditingController();
  int position = 0;
  late user_model buyers;
  List<dynamic> myBookings = [];
  bool _isLoading = true;
  call_api callCenter = call_api();
  int _currentProductPage = 1;
  int _productsPerPage = 10;
  bool _isFetchingMoreProducts = false;
  bool _hasMoreProducts = true;
  final _scrollController = ScrollController();
  Map<String, dynamic> business = {};

  @override
  void initState() {
    super.initState();
    loadAllData();
    // listScrollController.addListener(scrollListener);
  }

  @override
  void dispose() {
    super.dispose();
    btnClearController.close();
  }

  Future<bool> onBackPress() {
    return Future.value(true);
  }

  Future<void> loadAllData() async {
    if (_isFetchingMoreProducts || !_hasMoreProducts) return;
    setState(() => _isFetchingMoreProducts = true);
    try {
      await Future.wait<void>([getMyBookings()]);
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

  getMyBookings() async {
    Map<String, dynamic> value = await callCenter.getBookingByAgent(
      agent['agentId'],
      agent['agentAuthorization'],
      _productsPerPage,
      _currentProductPage,
    );
    if (value['message'] == 'Agent Retrieved') {
      if (mounted) {
        setState(() {
          myBookings.addAll(value['data']);
        });
      }
    }
  }

  Future<void> getUser(String user_id) async {
    call_api CallCenter = call_api();
    Map<String, dynamic> value = await CallCenter.getBuyer(
      user_id,
      agent['agentAuthorization'],
    );
    if (value['message'] == "Retrieved") {
      if (mounted) {
        setState(() {
          buyers = user_model.fromJson(value['data']);
        });
      }
    }
  }

  Future<void> getBusiness(String merchant_uid) async {
    call_api CallCenter = call_api();
    Map<String, dynamic> value = await CallCenter.getBusinessC(
      merchant_uid,
      agent['agentAuthorization'],
    );
    if (value['data'] != null) {
      if (mounted) {
        setState(() {
          business = value['data'];
        });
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
        title: Text("YOUR BOOKINGS", style: TextStyle(color: Colors.black)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ),  
      body: Padding(
        padding: EdgeInsets.only(
          left: kIsWeb ? size.width * 0.1 : 0,
          right: kIsWeb ? size.width * 0.1 : 0,
        ),
        child: Container(
          width: kIsWeb ? size.width * 0.8 : size.width,
          child: Column(
            children: [
              Expanded(
                child: NotificationListener<ScrollNotification>(
                  onNotification: (ScrollNotification scrollInfo) {
                    if (!_isFetchingMoreProducts &&
                        _hasMoreProducts &&
                        scrollInfo.metrics.pixels ==
                            scrollInfo.metrics.maxScrollExtent) {
                      loadAllData();
                    }
                    return false;
                  },
                  child: Scrollbar(
                    thumbVisibility: true,
                    controller: _scrollController,
                    child: myBookings.length < 1
                        ? Center(
                            child: Text(
                              "You no bookings yet! Register Businesses that rent room, sale a car, land or house to get booked for inspection",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                          )
                        : ListView.builder(
                            padding: EdgeInsets.all(10),
                            controller: _scrollController,
                            itemCount: myBookings.length,
                            itemBuilder: (context, index) =>
                                buildItem(context, myBookings[index]),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildItem(BuildContext context, Map<String, dynamic> booked) {
    getBusiness(booked['merchant_uid']);
    return Container(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.memory(
                    base64Decode(booked['produc_front_images']),
                    height: 100,
                    width: 100,
                    fit: BoxFit.cover,
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        'Item Name: ${booked['item_name']}',
                        maxLines: 1,
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                      Text(
                        'Item Price: GHS${booked['item_price']}',
                        maxLines: 1,
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                      Text(
                        'Inspection Date: ${booked['bookedDate']}',
                        maxLines: 1,
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            children: [
                              Text(
                                'Buyer\'s Information',
                                maxLines: 1,
                                style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10,
                                ),
                              ),
                              Flexible(
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.person,
                                      color: Colors.deepPurple,
                                    ),
                                    Wrap(
                                      children: [
                                        Text(
                                          'Buyer Name: ${booked['contact_person_name']}',
                                          maxLines: 1,
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Flexible(
                                child: Row(
                                  children: [
                                    Icon(Icons.phone, color: Colors.deepPurple),
                                    Text(
                                      'Buyer Contact: ${booked['contact_person_phoneNumber']}',
                                      maxLines: 1,
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              CartButtonAnn(
                                press: () async {
                                  await getUser(booked['user_id']);
                                  Get.to(
                                    () => PrivateChatPage(
                                      peerId: booked['user_id'],
                                      peerAvatar: callCenter
                                          .convertBufferToUint8List(
                                            buyers.user_photo,
                                          ),
                                      peerNickname: buyers.user_name,
                                      agent: agent,
                                      token: buyers.token,
                                    ),
                                  );
                                },
                                title: "CHAT WITH BUYER",
                              ),

                              //call the buyer
                              CartButtonAnn(
                                press: () async {
                                  await launchUrl(
                                    Uri.parse(
                                      '${booked['contact_person_phoneNumber']}',
                                    ),
                                  );
                                },
                                title: "CALL THE BUYER",
                              ),
                            ],
                          ),
                          Column(
                            children: [
                              Text(
                                'Seller\'s Information',
                                maxLines: 1,
                                style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10,
                                ),
                              ),
                              Flexible(
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.person,
                                      color: Colors.deepPurple,
                                    ),
                                    Wrap(
                                      children: [
                                        Text(
                                          'Business Name: ${business!['business_name']}',
                                          maxLines: 1,
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Flexible(
                                child: Row(
                                  children: [
                                    Icon(Icons.phone, color: Colors.deepPurple),
                                    Text(
                                      'Business Phone: ${business!['business_phone_number']}',
                                      maxLines: 1,
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Flexible(
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.location_city,
                                      color: Colors.deepPurple,
                                    ),
                                    Text(
                                      'Business Location: ${business!['business_city']}  ${business!['business_country']}',
                                      maxLines: 1,
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              CartButtonAnn(
                                press: () async {
                                  String latString = booked['latitude'];
                                  String lngString = booked['longitude'];
                                  LatLng agentLocation = LatLng(
                                    double.parse(latString),
                                    double.parse(lngString),
                                  );
                                  Get.to(
                                    () => InspectionTrackingPage(
                                      role: "agent",
                                      bookingId: booked['bookId'],
                                      agentCode: booked['agentCode'],
                                      business: business,
                                      meetupLocation: agentLocation,
                                    ),
                                  );
                                },
                                title: "MEET WITH BUYER",
                              ),
                              CartButtonAnn(
                                press: () async {
                                  Get.to(
                                    () => PrivateChatPage(
                                      peerId: business!['merchant_uid'],
                                      peerAvatar: callCenter
                                          .convertBufferToUint8List(
                                            business!['ownerPhotoBuffer'],
                                          ),
                                      peerNickname: business!['business_name'],
                                      agent: agent,
                                      token: business!['token'],
                                    ),
                                  );
                                },
                                title: "CHAT WITH SELLER",
                              ),
                              //call the buyer
                              CartButtonAnn(
                                press: () async {
                                  await launchUrl(
                                    Uri.parse(
                                      '${business!['business_phone_number']}',
                                    ),
                                  );
                                },
                                title: "CALL THE SELLER",
                              ),
                            ],
                          ),
                        ],
                      ),
                      Flexible(
                        child: Text(
                          'Your are to meet up with buyer and take him or her to the business location using the track button which provide you with google map to inspect the above item. Your booking fee will be awarded to your wallet once the inspection is completed and when the buyer order the item offline and You stand to earn 30% of our service fee once you instruct the seller to pay the 6% service fee ',
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            margin: EdgeInsets.only(bottom: 10, left: 5, right: 5),
          );
  }
}
