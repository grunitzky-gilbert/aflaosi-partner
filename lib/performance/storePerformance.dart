import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:partners/widgets/PerformanceChart_widget.dart';

class PerformanceDashboard extends StatefulWidget {
  final List<dynamic> product_performance;
  final Map<String,dynamic> vender;
  PerformanceDashboard({
    required this.vender,
    required this.product_performance,
  });
  @override
  State<PerformanceDashboard> createState() => _PerformanceDashboardState(
    vender: this.vender,
    product_performance: this.product_performance,
  );
}

class _PerformanceDashboardState extends State<PerformanceDashboard> {
  final List<dynamic> product_performance;
  final Map<String,dynamic> vender;
  _PerformanceDashboardState({
    required this.vender,
    required this.product_performance,
  });

  int v_value = 0;
  int o_value = 0;
  int w_value = 0;
  int c_value = 0;

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    getCount();
    ();
  }





  void getCount() {
    product_performance.forEach((element) {
      setState(() {
        v_value += int.parse("${element['visitor']}");
        o_value += int.parse("${element['phone_number']}");
        w_value += int.parse("${element['whatsapp']}");
        c_value += int.parse("${element['chat']}");
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
          appBar: AppBar(
              elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Get.back();
          },
        ),
        title: Text(
          "${vender['business_name']}",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: size.width > 1200 ? size.width * 0.1 : 16,
            vertical: 16,
          ),
          child: Container(
            width: size.width > 1200 ? size.width * 0.8 : size.width,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Menu Items Card
                Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  margin: EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Gradient header
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(20),
                          ),
                          gradient: LinearGradient(
                            colors: [Colors.deepPurple, Colors.purpleAccent],
                          ),
                        ),
                        child: Text(
                          'Menu',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                   
                    ],
                  ),
                ),

                // Performance Chart Card
                Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  margin: EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(20),
                          ),
                          gradient: LinearGradient(
                            colors: [
                              Colors.deepPurple,
                              Colors.deepPurpleAccent,
                            ],
                          ),
                        ),
                        child: Text(
                          'Performance Chart',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      PerformanceChart(shop_model: product_performance),
                    ],
                  ),
                ),

                // Statistics Bar Card
                Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(20),
                          ),
                          gradient: LinearGradient(
                            colors: [Colors.deepPurple, Colors.purple],
                          ),
                        ),
                        child: Text(
                          'Statistics',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatIcon(
                            Icons.person,
                            'Visitors',
                            v_value,
                            Colors.orange,
                          ),
                          _buildStatIcon(
                            Icons.shopping_cart,
                            'Orders',
                            o_value,
                            Colors.green,
                          ),
                          _buildStatIcon(
                            Icons.chat,
                            'Chats',
                            c_value,
                            Colors.blue,
                          ),
                          _buildStatIcon(
                            Icons.message,
                            'WhatsApp',
                            w_value,
                            Colors.teal,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatIcon(IconData icon, String label, int value, Color color) {
    return Column(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: color.withOpacity(0.2),
          child: Icon(icon, color: color, size: 28),
        ),
        SizedBox(height: 8),
        Text(
          '$value',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 14, color: Colors.black54)),
      ],
    );
  }
}
