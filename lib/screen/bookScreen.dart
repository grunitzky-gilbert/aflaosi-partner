import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:partners/screen/home.dart';
import 'package:url_launcher/url_launcher.dart';
import '../Widgets/custom_snackbar.dart';
import '../Widgets/loading_view.dart';
import '../service/api_calls.dart';
import '../service/remider.dart';
import '../theme/palette.dart';
import '../widgets/images_widget.dart';

class BookScreen extends StatefulWidget {
  final Map<String, dynamic> agent;
  BookScreen({super.key, required this.agent});

  @override
  State<BookScreen> createState() => _BookScreenState(agent: this.agent);
}

class _BookScreenState extends State<BookScreen> {
  final Map<String, dynamic> agent;
  _BookScreenState({required this.agent});

  bool loading = false;
  List<dynamic> bookings = [];
  int _currentProductPage = 1;
  int _productsPerPage = 10;
  bool _isFetchingMoreProducts = false;
  bool _hasMoreProducts = true;
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    loadAllData();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> loadAllData() async {
    if (_isFetchingMoreProducts || !_hasMoreProducts) return;
    setState(() => _isFetchingMoreProducts = true);
    try {
      await Future.wait<void>([getAllBooking()]);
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

  Future<void> getAllBooking() async {
    call_api CallCenter = call_api();
    Map<String, dynamic> value = await CallCenter.getAllBooking(
      agent['agentAuthorization'],
      _currentProductPage,
      _productsPerPage,
    );
    if (value['message'] == 'Booking Retrieved') {
      setState(() {
        bookings.addAll(value['data']);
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
        title: Text("ONGOING BOOKINGS", style: TextStyle(color: Colors.black)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.only(
          left: kIsWeb ? size.width * 0.1 : 0.1,
          right: kIsWeb ? size.width * 0.1 : 0.1,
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
                            scrollInfo.metrics.maxScrollExtent - 200) {
                      loadAllData();
                    }
                    return false;
                  },
                  child: Scrollbar(
                    thumbVisibility: true,
                    controller: _scrollController,
                    child: bookings.length < 1
                        ? Center(
                            child: Text(
                              "No bookings available at this moment! Please try later!",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                          )
                        : GridView.builder(
                            shrinkWrap: true,
                            controller: _scrollController,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: size.width > 1500
                                      ? 4
                                      : size.width <= 1500 && size.width > 1000
                                      ? 3
                                      : 2,
                                  childAspectRatio:
                                      0.2, // Adjust this magic number
                                  mainAxisSpacing: 8,
                                  crossAxisSpacing: 8,
                                  mainAxisExtent: size.width > 1500
                                      ? 580
                                      : size.width <= 1500 && size.width > 1000
                                      ? 580
                                      : 580,
                                ),
                            itemCount: bookings.length,
                            itemBuilder: (context, index) {
                              final booking = bookings[index];
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    margin: EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.grey.withOpacity(0.12),
                                          spreadRadius: 1,
                                          blurRadius: 8,
                                          offset: Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Stack(
                                      children: [
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            // Product Image
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.vertical(
                                                    top: Radius.circular(12),
                                                  ),
                                              child: ImageAnimation(
                                                imageUrls: [
                                                  base64Decode(
                                                    booking['produc_front_images'],
                                                  ),
                                                  base64Decode(
                                                    booking['produc_back_images'],
                                                  ),
                                                  base64Decode(
                                                    booking['produc_side_images'],
                                                  ),
                                                ],
                                              ),
                                            ),
                                            // Content Section
                                            Padding(
                                              padding: EdgeInsets.all(12),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  // Product Name and Price Row
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Expanded(
                                                        child: Text(
                                                          booking['item_name'] ??
                                                              'Product',
                                                          maxLines: 2,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style: TextStyle(
                                                            fontSize: 13,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            color:
                                                                Colors.black87,
                                                          ),
                                                        ),
                                                      ),
                                                      SizedBox(width: 8),
                                                      Container(
                                                        padding:
                                                            EdgeInsets.symmetric(
                                                              horizontal: 8,
                                                              vertical: 4,
                                                            ),
                                                        decoration: BoxDecoration(
                                                          color: Colors.blue
                                                              .withOpacity(0.1),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                4,
                                                              ),
                                                        ),
                                                        child: Text(
                                                          'GHS${booking['item_price'] ?? '0'}',
                                                          style: TextStyle(
                                                            fontSize: 12,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            color: Colors.blue,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  SizedBox(height: 10),
                                                  // Inspection Date
                                                  Row(
                                                    children: [
                                                      Icon(
                                                        Icons.calendar_today,
                                                        size: 16,
                                                        color:
                                                            Colors.deepPurple,
                                                      ),
                                                      SizedBox(width: 6),
                                                      Expanded(
                                                        child: Text(
                                                          'Inspection: ${booking['bookedDate'] ?? 'TBD'}',
                                                          style: TextStyle(
                                                            fontSize: 11,
                                                            color: Colors
                                                                .grey[700],
                                                            fontWeight:
                                                                FontWeight.w600,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  SizedBox(height: 8),
                                                  // Reward Badge
                                                  Container(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                          horizontal: 8,
                                                          vertical: 6,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: Colors.green
                                                          .withOpacity(0.15),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            6,
                                                          ),
                                                    ),
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        Icon(
                                                          Icons.star,
                                                          size: 14,
                                                          color:
                                                              Colors.green[700],
                                                        ),
                                                        SizedBox(width: 4),
                                                        Text(
                                                          'Meet the buyer and scan the QR code from his or her device to get your booking fee release. You also earn 30% when the buyer buys the item and you ensure the seller pays their service fee',
                                                          maxLines: 4,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style: TextStyle(
                                                            fontSize: 11,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            color: Colors
                                                                .green[700],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  SizedBox(height: 10),
                                                  // Task Description
                                                  Container(
                                                    padding: EdgeInsets.all(8),
                                                    decoration: BoxDecoration(
                                                      color: Colors.grey[50],
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            6,
                                                          ),
                                                      border: Border.all(
                                                        color:
                                                            Colors.grey[200]!,
                                                        width: 1,
                                                      ),
                                                    ),
                                                    child: Text(
                                                      'Mission: Take the buyer to inspect this item at the business location using track button; which you with google map to complete the mission.',
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        fontSize: 10,
                                                        color: Colors.grey[700],
                                                        height: 1.4,
                                                      ),
                                                    ),
                                                  ),
                                                  SizedBox(height: 12),
                                                  // Apply Button
                                                  SizedBox(
                                                    width: double.infinity,
                                                    child: ElevatedButton(
                                                      onPressed: () {
                                                        showDialog(
                                                          context: context,
                                                          barrierDismissible:
                                                              false,
                                                          builder:
                                                              (
                                                                BuildContext
                                                                context,
                                                              ) {
                                                                return LoadingView();
                                                              },
                                                        );
                                                        AlarmManager
                                                        reminder = AlarmManager(
                                                          FlutterLocalNotificationsPlugin(),
                                                        );
                                                        call_api CallCenter =
                                                            call_api();
                                                        CallCenter.bookingUpdate(
                                                          booking['id'],
                                                          booking['agentCode'],
                                                          booking['agent_engaged_name'],
                                                          booking['agent_engaged_phone'],
                                                          agent['agentAuthorization'],
                                                          "ENGAGED",
                                                        ).then((value) {
                                                          if (value['message'] ==
                                                              'Update successful') {
                                                            reminder.scheduleAlarm(
                                                              "Reminder",
                                                              "Today is the day set for the inspection. Our Buyer is waiting for your call",
                                                              booking['bookedDate']
                                                                  .toIso8601String(),
                                                            );
                                                            setState(() {
                                                              bookings.removeAt(
                                                                index,
                                                              );
                                                            });
                                                            customSnackBar(
                                                              "Success!",
                                                              "You've subscribed to this appointment",
                                                              Palette.success,
                                                            );
                                                            if (Navigator.canPop(
                                                              context,
                                                            ))
                                                              Navigator.of(
                                                                context,
                                                              ).pop();

                                                            Get.offAll(
                                                              () => HomeScreen(
                                                                agent: widget
                                                                    .agent,
                                                              ),
                                                            );
                                                          } else {
                                                            customSnackBar(
                                                              "Error!",
                                                              value['message'] ??
                                                                  "Failed to apply",
                                                              Palette.error,
                                                            );
                                                            if (Navigator.canPop(
                                                              context,
                                                            ))
                                                              Navigator.of(
                                                                context,
                                                              ).pop();
                                                          }
                                                        });
                                                      },
                                                      style: ElevatedButton.styleFrom(
                                                        backgroundColor:
                                                            Colors.deepPurple,
                                                        padding:
                                                            EdgeInsets.symmetric(
                                                              vertical: 11,
                                                            ),
                                                        shape: RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                8,
                                                              ),
                                                        ),
                                                        elevation: 2,
                                                      ),
                                                      child: Text(
                                                        'Subscribed Appointment',
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color: Colors.white,
                                                          letterSpacing: 0.3,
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
                            },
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

  Future<void> _showAlertDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return LoadingView();
      },
    );
  }

  void loader(BuildContext context) async {
    setState(() {
      loading = true;
    });

    await _showAlertDialog(context);

    // Simulate authentication
    await Future.delayed(Duration(seconds: 20));

    setState(() {
      loading = false;
    });
  }
}
