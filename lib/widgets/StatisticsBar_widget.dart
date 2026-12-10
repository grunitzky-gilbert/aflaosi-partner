import "package:flutter/material.dart";

import "StatisticsCard_widget.dart";
class StatisticsBar extends StatelessWidget {
  final int v_value;
  final int o_value;
  final int w_value;
  StatisticsBar({required this.v_value,required this.o_value,required this.w_value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        StatisticsCard(label: 'TOTAL ORDERS', count: v_value, color: Colors.deepPurple),
        StatisticsCard(label: 'TOTAL QUANTITY SOLD', count: o_value, color: Colors.orange),
        StatisticsCard(label: 'TOTAL COMMISSION MADE', count: w_value, color: Colors.green),
      ],
    );
  }
}