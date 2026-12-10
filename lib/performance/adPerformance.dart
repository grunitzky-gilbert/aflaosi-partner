import 'package:partners/widgets/MenuItems_widget.dart';
import 'package:partners/widgets/PerformanceChart_widget.dart';
import 'package:partners/widgets/StatisticsBar_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class adPerformance extends StatefulWidget {
  final int v_value;
  final int w_value;
  final int o_value;
  final List<Map<String, dynamic>> product_performance;
  adPerformance({
    super.key,
    required this.product_performance,
    required this.v_value,
    required this.o_value,
    required this.w_value,
  });

  @override
  State<adPerformance> createState() => _adPerformanceState(
    product_performance: this.product_performance,
    v_value: this.v_value,
    w_value: this.w_value,
    o_value: this.o_value,
  );
}

class _adPerformanceState extends State<adPerformance> {
  final int v_value;
  final int w_value;
  final int o_value;
  final List<Map<String, dynamic>> product_performance;
  _adPerformanceState({
    required this.product_performance,
    required this.w_value,
    required this.o_value,
    required this.v_value,
  });

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    return Scaffold(
     
           backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: Text("PERFORMANCE", style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(
            left: kIsWeb ? size.width * 0.1 : 0,
            right: kIsWeb ? size.width * 0.1 : 0,
          ),
          child: Container(
            width: kIsWeb ? size.width * 0.8 : size.width,
            child: Column(
              children: [
                 MenuItems(),
                PerformanceChart(shop_model: product_performance),
                SizedBox(height: 20),
                // Statistics Bar
                StatisticsBar(
                  v_value: v_value,
                  o_value: o_value,
                  w_value: w_value,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
