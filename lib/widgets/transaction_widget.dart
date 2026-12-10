import 'package:flutter/material.dart';
import '../theme/colors.dart';

class transactionWidget extends StatelessWidget {
  const transactionWidget({super.key, required this.transactions});
  final Map<String, dynamic> transactions;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12 / 2),
        child: Expanded(
          child: Container(
            margin: EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
            decoration: BoxDecoration(
              color: AppColor.secondary,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: AppColor.shadowColor.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 1,
                  offset: Offset(1, 1), // changes position of shadow
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(width: 20),
                Column(
                  mainAxisSize: MainAxisSize.max,
                  children: [const SizedBox(height: 2), _buildNameAndAmount()],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNameAndAmount() {
    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            children: [
              Text(
                transactions['product_sold'],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(width: 5),
              Text(
                "GHS${transactions['commission']}",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: 5),
              Text(
                "${transactions['status']}",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: 5),
              Text(
                "${transactions['time']}",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
