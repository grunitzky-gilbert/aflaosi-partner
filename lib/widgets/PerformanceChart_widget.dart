import "package:flutter/material.dart";
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_charts/charts.dart' as chart;

class PerformanceChart extends StatefulWidget {
  final List<dynamic> shop_model;

  PerformanceChart({Key? key, required this.shop_model}) : super(key: key);

  @override
  State<PerformanceChart> createState() => _PerformanceChartState(shop_model:this.shop_model);
}

class _PerformanceChartState extends State<PerformanceChart> {
  final List<dynamic> shop_model;
  _PerformanceChartState({required this.shop_model}) ;

  DateTimeRange? selectedDateRange;
  bool visitor = true;
  bool orders = true;
  bool chat = true;
  bool whatsapp = true;
  chart.TooltipBehavior _tooltipBehavior=chart.TooltipBehavior(enable: true);
  final bool isDataLabelVisible = true, isMarkerVisible = true, isTooltipVisible = true;
  double? lineWidth, markerWidth, markerHeight;

  DateTime parseTimestamp(dynamic timestamp) {
    if (timestamp is int) {
      return DateTime.fromMillisecondsSinceEpoch(timestamp);
    } else if (timestamp is String) {
      // Handle both seconds and milliseconds
      final num = int.tryParse(timestamp) ?? 0;
      return num > 9999999999 // If timestamp is in milliseconds
          ? DateTime.fromMillisecondsSinceEpoch(num)
          : DateTime.fromMillisecondsSinceEpoch(num * 1000);
    }
    return DateTime.now(); // Fallback
  }

  List<dynamic> getFilteredData() {
    if (selectedDateRange == null) return shop_model;
    return shop_model.where((data) {
      return DateTime.parse(data['date']).isAfter(selectedDateRange!.start) &&
          DateTime.parse(data['date']).isBefore(selectedDateRange!.end);
    }).toList();
  }
  void _handleSwitchChange(String type, bool newValue) {
    setState(() {
      switch (type) {
        case 'visitor':
          visitor = newValue;
          break;
        case 'orders':
          orders = newValue;
          break;
        case 'whatsapp':
          whatsapp = newValue;
          break;
        case 'chat':
          chat = newValue;
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Container(
      child: Column(
        children: [
      Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Switches(
                visitor: visitor,
                orders: orders,
                chat: chat,
                whatsapp: whatsapp,
                onSwitchChanged: _handleSwitchChange,
              ),
      
            ] ,
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () async {
                  DateTimeRange? pickedDateRange = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(2025),
                    lastDate: DateTime.now(),
                    initialDateRange: selectedDateRange,
                  );
                  if (pickedDateRange != null) {
                    setState(() {
                      selectedDateRange = pickedDateRange;
                    });
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.deepPurple.shade400),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      Text(
                        selectedDateRange != null
                            ? "${selectedDateRange!.start.toString().substring(0, 10)} ~ ${selectedDateRange!.end.toString().substring(0, 10)}"
                            : "Select Date Range",
                        style: const TextStyle(fontSize: 14, color: Colors.black),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.calendar_today, size: 16, color: Colors.deepPurple),
                    ],
                  ),
                ),
              ),
              const Text(
                'All Time',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        const SizedBox(height: 10),
          Container(
            height: size.height*0.6,
            child: chart.SfCartesianChart(
              legend: chart.Legend(isVisible: true),
              tooltipBehavior: _tooltipBehavior,
              primaryYAxis: chart.NumericAxis(
                  title: chart.AxisTitle(text: "QUANTITY"), isVisible:true,
                  interval:1
                //numberFormat: NumberFormat("###")
              ),
              primaryXAxis: chart.DateTimeAxis(
                  title: chart.AxisTitle(text: "DATE"),
                  isInversed: false,
                  dateFormat: DateFormat.MMMd(),
                  intervalType: chart.DateTimeIntervalType.milliseconds,
                  maximum: DateTime.now()
              ),
      
              title: chart.ChartTitle(text: 'Business Performance'),
              series: <chart.CartesianSeries>[
                if (visitor)
                  chart.LineSeries<dynamic, DateTime>(
                      name: "visitor",
                      enableTooltip: true,
                      animationDuration: 2000,
                      dataSource: getFilteredData(),
                    xValueMapper: (data, _) =>DateTime.parse(data['date'].toString()) ,
                    yValueMapper: (data, _) => data['visitor'] as int,
                    color: Colors.deepPurple,
                      width: lineWidth ?? 2,
                      markerSettings: chart.MarkerSettings(
                          isVisible: isMarkerVisible,
                          height: markerWidth ?? 4,
                          width:   markerHeight ?? 4,
                          shape: chart.DataMarkerType.circle,
                          borderWidth: 3,
                          borderColor: Colors.deepPurple),
                          dataLabelSettings: chart.DataLabelSettings(
                          isVisible: isDataLabelVisible,
                          labelAlignment: chart.ChartDataLabelAlignment.auto)
                  ),
                if (orders)
                  chart.LineSeries<dynamic, DateTime>(
                      name: "Phone Call",
                      enableTooltip: true,
                      animationDuration: 2000,
                      dataSource: getFilteredData(),
                    xValueMapper: (data, _) =>DateTime.parse(data['date'].toString()) ,
                    yValueMapper: (data, _) =>data['phone_number'] as int,
                    color: Colors.orange,
                      width: lineWidth ?? 2,
                      markerSettings: chart.MarkerSettings(
                          isVisible: isMarkerVisible,
                          height: markerWidth ?? 4,
                          width:   markerHeight ?? 4,
                          shape: chart.DataMarkerType.circle,
                          borderWidth: 3,
                          borderColor: Colors.orange),
                      dataLabelSettings: chart.DataLabelSettings(
                          isVisible: isDataLabelVisible,
                          labelAlignment: chart.ChartDataLabelAlignment.auto)
                  ),
                if (whatsapp)
                  chart.LineSeries<dynamic, DateTime>(
                      name: "Whatsapp",
                      enableTooltip: true,
                      animationDuration: 2000,
                      dataSource: getFilteredData(),
                    xValueMapper: (data, _) =>  DateTime.parse(data['date'].toString()),
                    yValueMapper: (data, _) =>data['whatsapp'] as int,
                    color: Colors.yellow,
                      width: lineWidth ?? 2,
                      markerSettings: chart.MarkerSettings(
                          isVisible: isMarkerVisible,
                          height: markerWidth ?? 4,
                          width:   markerHeight ?? 4,
                          shape: chart.DataMarkerType.circle,
                          borderWidth: 3,
                          borderColor: Colors.yellow),
                      dataLabelSettings: chart.DataLabelSettings(
                          isVisible: isDataLabelVisible,
                          labelAlignment: chart.ChartDataLabelAlignment.auto)
                  ),
                if (chat)
                  chart.LineSeries<dynamic, DateTime>(
                      name: "chat",
                      enableTooltip: true,
                      animationDuration: 2000,
                      dataSource: getFilteredData(),
                    xValueMapper: (data, _) =>DateTime.parse(data['date'].toString()) ,
                    yValueMapper: (data, _) =>data['chat'] as int,
                    color: Colors.green,
                      width: lineWidth ?? 2,
                      markerSettings: chart.MarkerSettings(
                          isVisible: isMarkerVisible,
                          height: markerWidth ?? 4,
                          width:   markerHeight ?? 4,
                          shape: chart.DataMarkerType.circle,
                          borderWidth: 3,
                          borderColor: Colors.green),
                      dataLabelSettings: chart.DataLabelSettings(
                          isVisible: isDataLabelVisible,
                          labelAlignment: chart.ChartDataLabelAlignment.auto)
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }



}


class Switches extends StatelessWidget {
  final bool visitor;
  final bool orders;
  final bool chat;
  final bool whatsapp;
  final Function(String, bool) onSwitchChanged;

  const Switches({
    Key? key,
    required this.visitor,
    required this.orders,
    required this.chat,
    required this.whatsapp,
    required this.onSwitchChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildCustomSwitch('Visitor', visitor, 'visitor', Colors.deepPurple),
        _buildCustomSwitch('Orders', orders, 'orders', Colors.orange),
        _buildCustomSwitch('WhatsApp', whatsapp, 'whatsapp', Colors.yellow),
        _buildCustomSwitch('Chat', chat, 'chat', Colors.green),
      ],
    );
  }

  Widget _buildCustomSwitch(String title, bool value, String type, Color color) {
    return Column(
      children: [
        Text(title, style: TextStyle(color: color)),
        Switch(
          value: value,
          activeColor: color,
          onChanged: (newValue) {
            onSwitchChanged(type, newValue); //
          },
        ),
      ],
    );
  }
}

class ShopPerformanceModel {
  final String merchantName;
  final String merchantUid;
  final int visitor;
  final int phoneNumber;
  final int chat;
  final int whatsapp;
  final DateTime date;

  ShopPerformanceModel({
    required this.merchantName,
    required this.merchantUid,
    required this.visitor,
    required this.phoneNumber,
    required this.chat,
    required this.whatsapp,
    required this.date,
  });
}
