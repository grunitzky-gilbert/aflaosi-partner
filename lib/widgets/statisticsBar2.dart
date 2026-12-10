import "package:flutter/material.dart";
import "package:partners/widgets/StatisticsCard_widget.dart";

class StatisticsBarvv extends StatelessWidget {
  final int v_value;
  final int o_value;
  final int w_value;
  final int c_value;
  const StatisticsBarvv(
      {super.key,
      required this.v_value,
      required this.o_value,
      required this.c_value,
      required this.w_value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        StatisticsCard(
            label: 'Visitors', count: v_value, color: Colors.deepPurple),
        StatisticsCard(label: 'Phone', count: o_value, color: Colors.orange),
        StatisticsCard(label: 'WhatsApp', count: w_value, color: Colors.yellow),
        StatisticsCard(label: 'Chat', count: c_value, color: Colors.green),
      ],
    );
  }
}
